// Static comparison of explicitly named general-purpose library routines only.
// @category Audit
import ghidra.app.script.GhidraScript;
import ghidra.app.decompiler.*;
import ghidra.program.model.listing.*;
import ghidra.program.model.symbol.*;
import ghidra.program.model.address.*;
import ghidra.program.model.pcode.*;
import java.util.*;
import java.util.regex.*;
import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import com.google.gson.GsonBuilder;

public class GenericLibraryFingerprint extends GhidraScript {
 private String clean(String n) { return n.replaceFirst("^_+", ""); }
 private String hash(byte[] b) throws Exception {
  return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(b));
 }
 private String normalizedBody(String c) {
  c=c.replaceAll("(?s)/\\*.*?\\*/", "");
  int start=c.indexOf('{'); if(start>=0)c=c.substring(start);
  c=c.replaceAll("\\b(?:DAT|PTR|UNK|LAB|FUN|SUB)_[0-9a-fA-F]+\\b", "ADDRESS_REF");
  c=c.replaceAll("\\b_+([A-Za-z][A-Za-z0-9_]*)", "$1");
  Matcher m=Pattern.compile("\\b(?:[a-zA-Z]*Var[0-9]+|[a-zA-Z]*Stack_[0-9a-fA-F]+|local_[0-9a-fA-F]+|param_[0-9]+)\\b").matcher(c);
  Map<String,String> names=new LinkedHashMap<>(); StringBuffer sb=new StringBuffer();
  while(m.find()) {String n=names.computeIfAbsent(m.group(),k->"var"+names.size());m.appendReplacement(sb,n);}
  m.appendTail(sb);return sb.toString().replaceAll("\\s+", "");
 }
 @Override public void run() throws Exception {
  Set<String> programs=Set.of("D13","F02","MAIN","U03","U06","U07","F03","U05");
  if(!programs.contains(currentProgram.getName())) {println("GENERIC_SKIP "+currentProgram.getName());return;}
  Set<String> allowed=new TreeSet<>();
  for(String family:List.of("MD5","SHA1","SHA256"))
   for(String op:List.of("Init","Update","Final","Transform"))allowed.add(family+"_"+op);
  allowed.addAll(List.of("plist_copy","plist_free","plist_get_bool_val","plist_get_data_ptr","plist_get_data_val","plist_get_date_val","plist_get_key_val","plist_get_node_type","plist_get_parent","plist_get_real_val","plist_get_string_ptr","plist_get_string_val","plist_get_uid_val","plist_get_uint_val","plist_new_array","plist_new_bool","plist_new_data","plist_new_date","plist_new_dict","plist_new_real","plist_new_string","plist_new_uid","plist_new_uint","irecv_strerror","irecv_get_mode","irecv_get_device_info","irecv_devices_get_all","irecv_set_debug_level"));
  Map<String,Address> targets=new TreeMap<>();
  for(Symbol s:currentProgram.getSymbolTable().getAllSymbols(true)) {
   String n=clean(s.getName());
   if(allowed.contains(n)&&!s.isExternal()&&currentProgram.getMemory().contains(s.getAddress())&&currentProgram.getMemory().getBlock(s.getAddress()).isExecute())targets.putIfAbsent(n,s.getAddress());
  }
  List<Map<String,Object>> rows=new ArrayList<>();
  // Do not run whole-program analysis or follow callers/device-control flows.
  for(Map.Entry<String,Address> e:targets.entrySet()) {
   if(getInstructionAt(e.getValue())==null)disassemble(e.getValue());
   if(getFunctionAt(e.getValue())==null)createFunction(e.getValue(),"_"+e.getKey());
  }
  DecompInterface dec=new DecompInterface();
  DecompileOptions opts=new DecompileOptions(); opts.grabFromProgram(currentProgram);
  dec.setOptions(opts);dec.toggleCCode(true);dec.toggleSyntaxTree(true);dec.setSimplificationStyle("decompile");
  boolean opened=dec.openProgram(currentProgram);
  for(Map.Entry<String,Address> e:targets.entrySet()) {
   Function f=getFunctionAt(e.getValue()); Map<String,Object> row=new LinkedHashMap<>();
   row.put("name",e.getKey());row.put("function_created",f!=null);
   if(f==null||f.isThunk()||f.isExternal()) {row.put("eligible",false);rows.add(row);continue;}
   row.put("eligible",true);
   MessageDigest bytes=MessageDigest.getInstance("SHA-256");
   int instructionCount=0,byteCount=0;
   InstructionIterator ii=currentProgram.getListing().getInstructions(f.getBody(),true);
   List<String> mnemonics=new ArrayList<>();
   while(ii.hasNext()) {Instruction in=ii.next();byte[] b=in.getBytes();bytes.update(b);byteCount+=b.length;instructionCount++;mnemonics.add(in.getMnemonicString());}
   row.put("instruction_count",instructionCount);row.put("instruction_bytes",byteCount);
   row.put("instruction_bytes_sha256",HexFormat.of().formatHex(bytes.digest()));
   row.put("mnemonic_sequence_sha256",hash(String.join(" ",mnemonics).getBytes(StandardCharsets.UTF_8)));
   DecompileResults d=opened?dec.decompileFunction(f,20,monitor):null;
   boolean completed=d!=null&&d.decompileCompleted()&&d.getDecompiledFunction()!=null;
   row.put("decompiled",completed);
   if(completed) {
    String c=d.getDecompiledFunction().getC();String norm=normalizedBody(c);
    row.put("decompiler_message",d.getErrorMessage());
    List<String> warningMarkers=new ArrayList<>();
    for(String marker:List.of("WARNING", "halt_baddata", "Bad instruction", "Unable to resolve"))if(c.contains(marker))warningMarkers.add(marker);
    row.put("warning_markers",warningMarkers);
    row.put("decompiled_c_sha256",hash(c.getBytes(StandardCharsets.UTF_8)));
    row.put("normalized_body_sha256",hash(norm.getBytes(StandardCharsets.UTF_8)));
    row.put("normalized_body_characters",norm.length());
    HighFunction hf=d.getHighFunction();Map<String,Integer> opCounts=new TreeMap<>();
    if(hf!=null) {Iterator<PcodeOpAST> it=hf.getPcodeOps();while(it.hasNext())opCounts.merge(it.next().getMnemonic(),1,Integer::sum);}
    row.put("pcode_operation_counts",opCounts);
   }else row.put("decompile_failure",d==null?"open_failed":d.isTimedOut()?"timeout":"not_completed");
   rows.add(row);
  }
  dec.dispose();Map<String,Object> out=new LinkedHashMap<>();
  out.put("program",currentProgram.getName());out.put("language",currentProgram.getLanguageID().toString());out.put("functions",rows);
  out.put("scope","Explicit standard hash/plist/diagnostic utility functions only. No full C export, no device-control or authentication flow reconstruction.");
  out.put("limitations",List.of("Name matches do not establish code identity","Normalized C and opcode fingerprints are corroborative only, not semantic equivalence proofs","Tiny functions and common compiler output have weak provenance value","Missing labels or analysis differences can hide shared code","Exact instruction bytes are limited to Ghidra function boundaries"));
  Path output=Paths.get(getScriptArgs()[0]);Files.createDirectories(output);
  Files.writeString(output.resolve(currentProgram.getName()+".json"),new GsonBuilder().setPrettyPrinting().create().toJson(out)+"\n");
  println("GENERIC_RESULT "+currentProgram.getName()+" selected="+rows.size()+" decompiled="+rows.stream().filter(x->Boolean.TRUE.equals(x.get("decompiled"))).count());
 }
}
