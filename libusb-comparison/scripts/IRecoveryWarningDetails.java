// @category Audit
// Explain selected diagnostic-function warnings without exporting executable flows.
import ghidra.app.script.GhidraScript;
import ghidra.app.decompiler.*;
import ghidra.program.model.listing.*;
import ghidra.program.model.address.*;
import ghidra.program.model.pcode.*;
import ghidra.program.model.symbol.*;
import java.nio.file.*;
import java.util.*;
import java.util.regex.*;
import com.google.gson.*;

public class IRecoveryWarningDetails extends GhidraScript {
 public void run() throws Exception {
  String id=currentProgram.getName();JsonObject meta=JsonParser.parseString(Files.readString(Paths.get(getScriptArgs()[0]))).getAsJsonObject().getAsJsonObject(id);
  JsonArray selection=JsonParser.parseString(Files.readString(Paths.get(getScriptArgs()[1]))).getAsJsonObject().getAsJsonArray(id);Set<Integer> wanted=new HashSet<>();for(JsonElement e:selection)wanted.add(e.getAsInt());
  Set<String> standard=Set.of("stack_chk_fail","assert_rtn","abort","exit","free","malloc","calloc","memcpy","memcmp","strcmp","strlen","fprintf","printf","CFRelease","IORegistryEntryCreateCFProperty");
  DecompInterface dec=new DecompInterface();dec.openProgram(currentProgram);List<Map<String,Object>> rows=new ArrayList<>();int index=0;
  for(JsonElement e:meta.getAsJsonArray("functions")) {
   JsonObject x=e.getAsJsonObject();int fi=index++;if(!wanted.contains(fi))continue;
   Function f=getFunctionAt(toAddr(x.get("start").getAsLong()));if(f==null)continue;
   DecompileResults d=dec.decompileFunction(f,30,monitor);Map<String,Object> row=new LinkedHashMap<>();row.put("function_index",fi);row.put("entry",f.getEntryPoint().toString());row.put("metadata_end_exclusive",Long.toHexString(x.get("end_exclusive").getAsLong()));row.put("function_end",f.getBody().getMaxAddress().toString());row.put("completed",d.decompileCompleted());
   List<String> tail=new ArrayList<>();Set<String> calls=new TreeSet<>();
   for(Instruction in:currentProgram.getListing().getInstructions(f.getBody(),true)){
    tail.add(in.getMnemonicString());if(tail.size()>8)tail.remove(0);
    if(in.getFlowType().isCall())for(Address a:in.getFlows()){Symbol s=getSymbolAt(a);if(s!=null){String n=s.getName().replaceFirst("^_+","");if(standard.contains(n))calls.add(n);}}
   }
   row.put("last_instruction_mnemonics",tail);row.put("recognized_standard_calls",calls);
   if(d.getDecompiledFunction()!=null){String c=d.getDecompiledFunction().getC();List<String> warnings=new ArrayList<>();Matcher m=Pattern.compile("(?s)/\\*.*?\\*/").matcher(c);while(m.find())if(m.group().contains("WARNING"))warnings.add(m.group());row.put("warning_comments",warnings);row.put("bad_instruction_marker",c.contains("halt_baddata")||c.contains("Bad instruction"));}
   List<Map<String,Object>> globals=new ArrayList<>();
   if(d.getHighFunction()!=null){Iterator<HighSymbol> it=d.getHighFunction().getGlobalSymbolMap().getSymbols();while(it.hasNext()){
    HighSymbol s=it.next();VariableStorage storage=s.getStorage();if(storage==null||!storage.isMemoryStorage())continue;Address a=storage.getMinAddress();if(a==null||!currentProgram.getMemory().contains(a))continue;
    Map<String,Object> g=new LinkedHashMap<>();g.put("name",s.getName());g.put("address",a.toString());g.put("inferred_type",s.getDataType().getName());g.put("inferred_bytes",s.getDataType().getLength());g.put("storage_bytes",storage.size());g.put("block",currentProgram.getMemory().getBlock(a).getName());
    Data old=getDataContaining(a);g.put("defined_type",old==null?"undefined":old.getDataType().getName());g.put("defined_bytes",old==null?0:old.getLength());globals.add(g);
   }}row.put("global_symbols",globals);rows.add(row);
  }
  dec.dispose();Path dir=Paths.get(getScriptArgs()[2]);Files.createDirectories(dir);Files.writeString(dir.resolve(id+"-warnings.json"),new GsonBuilder().setPrettyPrinting().create().toJson(rows)+"\n");println("IRECOVERY_WARNING_DETAILS "+id+" count="+rows.size());
 }
}
