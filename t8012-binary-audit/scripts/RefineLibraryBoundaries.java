// @category Audit
// Restore function boundaries from Mach-O LC_FUNCTION_STARTS metadata.
// Only named general-purpose library functions are disassembled.
import ghidra.app.script.GhidraScript;
import ghidra.app.cmd.disassemble.DisassembleCommand;
import ghidra.program.model.listing.*;
import ghidra.program.model.address.*;
import ghidra.program.model.symbol.*;
import com.google.gson.*;
import java.nio.file.*;
import java.util.*;

public class RefineLibraryBoundaries extends GhidraScript {
 public void run() throws Exception {
  if(!Set.of("D13","MAIN","F02","U03","U05","U06","U07","F03").contains(currentProgram.getName()))return;
  JsonObject meta=JsonParser.parseString(Files.readString(Paths.get(getScriptArgs()[0]))).getAsJsonObject().getAsJsonObject(currentProgram.getName());
  FunctionManager fm=currentProgram.getFunctionManager();
  Map<Long,String> names=new HashMap<>();
  for(JsonElement e:meta.getAsJsonArray("symbols")) {JsonObject s=e.getAsJsonObject();names.put(s.get("address").getAsLong(),s.get("name").getAsString());}
  int boundaries=0,disassembled=0;
  // These declarations do not disassemble or decompile the other functions.
  for(JsonElement e:meta.getAsJsonArray("functions")) {
   JsonObject x=e.getAsJsonObject();Address start=toAddr(x.get("start").getAsLong()),end=toAddr(x.get("end_exclusive").getAsLong()-1);
   Function f=fm.getFunctionAt(start);
   if(f!=null)fm.removeFunction(start);
  }
  for(JsonElement e:meta.getAsJsonArray("functions")) {
   JsonObject x=e.getAsJsonObject();Address start=toAddr(x.get("start").getAsLong()),end=toAddr(x.get("end_exclusive").getAsLong()-1);
   String name=names.get(start.getOffset());
   Function f=fm.createFunction(name==null?null:"_"+name,start,new AddressSet(start,end),SourceType.ANALYSIS);boundaries++;
  }
  for(Map.Entry<Long,String> e:names.entrySet()) {
   Function f=fm.getFunctionAt(toAddr(e.getKey()));if(f==null)continue;
   DisassembleCommand command=new DisassembleCommand(f.getEntryPoint(),f.getBody(),true);
   if(command.applyTo(currentProgram,monitor))disassembled++;
  }
  println("REFINED_BOUNDARIES declared="+boundaries+" generic_functions_disassembled="+disassembled);
 }
}
