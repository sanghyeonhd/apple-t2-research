// @category Audit
// Resolve one potential network-indicator false positive in a public version getter.
import ghidra.app.script.GhidraScript;
import ghidra.app.decompiler.*;
import ghidra.program.model.listing.*;
import java.util.*;
import java.nio.file.*;
import com.google.gson.GsonBuilder;
public class LibraryVersionLiteralCheck extends GhidraScript {
 public void run() throws Exception {
  if(!currentProgram.getName().equals("MAIN"))throw new IllegalArgumentException("MAIN only");
  Map<String,Object> out=new LinkedHashMap<>();
  out.put("program","MAIN");out.put("literal","1.2.0.4");
  FunctionIterator it=currentProgram.getFunctionManager().getFunctions(true);
  while(it.hasNext()){
   Function f=it.next();
   if(!f.getName().replaceFirst("^_+", "").equals("zlibVersion"))continue;
   DecompInterface dec=new DecompInterface();dec.openProgram(currentProgram);
   DecompileResults result=dec.decompileFunction(f,15,monitor);
   out.put("public_library_function","zlibVersion");out.put("completed",result.decompileCompleted());
   if(result.decompileCompleted()&&result.getDecompiledFunction()!=null){
    String c=result.getDecompiledFunction().getC();
    out.put("decompiled_function_contains_literal",c.contains("1.2.0.4"));
    out.put("decompiled_character_count",c.length());
    out.put("direct_called_function_count",f.getCalledFunctions(monitor).size());
   }
   dec.dispose();break;
  }
  Path dir=Paths.get(getScriptArgs()[0]);Files.createDirectories(dir);
  Files.writeString(dir.resolve("VERSION_LITERAL_CHECK.json"),new GsonBuilder().setPrettyPrinting().create().toJson(out)+"\n");
  println("LIBRARY_VERSION_LITERAL_CHECK completed");
 }
}
