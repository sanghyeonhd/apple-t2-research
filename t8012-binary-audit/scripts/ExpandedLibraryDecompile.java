// @category Audit
// Validate larger matching plist routines and the helpers behind former warnings.
import ghidra.app.script.GhidraScript;
import ghidra.app.decompiler.*;
import ghidra.program.model.listing.*;
import java.nio.file.*;
import java.security.MessageDigest;
import java.util.*;
import java.util.regex.*;
import com.google.gson.GsonBuilder;

public class ExpandedLibraryDecompile extends GhidraScript {
 private String normalized(String c) {
  c=c.replaceAll("(?s)/\\*.*?\\*/","");int start=c.indexOf('{');if(start>=0)c=c.substring(start);
  c=c.replaceAll("\\b(?:DAT|PTR|UNK|LAB|FUN|SUB)_[0-9a-fA-F]+\\b","ADDRESS_REF").replaceAll("\\b_+([A-Za-z][A-Za-z0-9_]*)","$1");
  Matcher m=Pattern.compile("\\b(?:[a-zA-Z]*Var[0-9]+|[a-zA-Z]*Stack_[0-9a-fA-F]+|local_[0-9a-fA-F]+|param_[0-9]+)\\b").matcher(c);Map<String,String> names=new LinkedHashMap<>();StringBuffer sb=new StringBuffer();
  while(m.find())m.appendReplacement(sb,names.computeIfAbsent(m.group(),k->"var"+names.size()));m.appendTail(sb);return sb.toString().replaceAll("\\s+","");
 }
 public void run() throws Exception {
  Set<String> names=Set.of("plist_from_bin","plist_data_hash","plist_free_node","plist_array_post_insert","plist_access_pathv","node_list_insert","node_list_remove","plist_copy_node","node_create","plist_new_date","plist_from_xml");
  DecompInterface dec=new DecompInterface();dec.openProgram(currentProgram);List<Map<String,Object>> rows=new ArrayList<>();
  for(Function f:currentProgram.getFunctionManager().getFunctions(true)) {
   String name=f.getName().replaceFirst("^_+","");if(!names.contains(name))continue;
   DecompileResults d=dec.decompileFunction(f,45,monitor);Map<String,Object> row=new LinkedHashMap<>();row.put("name",name);row.put("completed",d.decompileCompleted());
   if(d.getDecompiledFunction()!=null) {
    String c=d.getDecompiledFunction().getC();List<String> warnings=new ArrayList<>();Matcher m=Pattern.compile("(?s)/\\*.*?\\*/").matcher(c);
    while(m.find())if(m.group().contains("WARNING"))warnings.add(m.group());
    row.put("warning_comments",warnings);row.put("bad_instruction_marker",c.contains("halt_baddata")||c.contains("Bad instruction"));row.put("normalized_body_sha256",HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(normalized(c).getBytes())));
   }
   rows.add(row);
  }
  dec.dispose();Path dir=Paths.get(getScriptArgs()[0]);Files.createDirectories(dir);Files.writeString(dir.resolve(currentProgram.getName()+"-expanded.json"),new GsonBuilder().setPrettyPrinting().create().toJson(rows)+"\n");
  println("EXPANDED_LIBRARY_DECOMPILE "+currentProgram.getName()+" count="+rows.size());
 }
}
