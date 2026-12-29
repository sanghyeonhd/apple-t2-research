// @category Audit
import ghidra.app.script.GhidraScript;
import ghidra.app.decompiler.*;
import ghidra.program.model.listing.*;
import java.util.*;
import java.util.regex.*;
import java.nio.file.*;
import com.google.gson.GsonBuilder;

public class LibraryWarningDetails extends GhidraScript {
 public void run() throws Exception {
  Set<String> names=Set.of("SHA1_Transform","SHA256_Transform","plist_copy","plist_free","plist_new_array","plist_new_bool","plist_new_data","plist_new_date","plist_new_dict","plist_new_real","plist_new_string","plist_new_uid","plist_new_uint");
  DecompInterface dec=new DecompInterface();dec.openProgram(currentProgram);
  List<Map<String,Object>> rows=new ArrayList<>();
  for(Function f:currentProgram.getFunctionManager().getFunctions(true)) {
   String name=f.getName().replaceFirst("^_+","");if(!names.contains(name))continue;
   Map<String,Object> row=new LinkedHashMap<>();row.put("name",name);
   row.put("entry",f.getEntryPoint().toString());row.put("end",f.getBody().getMaxAddress().toString());row.put("range_count",f.getBody().getNumAddressRanges());
   DecompileResults d=dec.decompileFunction(f,30,monitor);row.put("completed",d.decompileCompleted());
   if(d.getDecompiledFunction()!=null) {
    String c=d.getDecompiledFunction().getC();List<String> warnings=new ArrayList<>();
    Matcher m=Pattern.compile("(?s)/\\*.*?\\*/").matcher(c);while(m.find())if(m.group().contains("WARNING"))warnings.add(m.group());
    row.put("warning_comments",warnings);
   }
   rows.add(row);
  }
  dec.dispose();Path p=Paths.get(getScriptArgs()[0]);Files.createDirectories(p.getParent());
  Files.writeString(p,new GsonBuilder().setPrettyPrinting().create().toJson(rows)+"\n");
  println("WARNING_DETAIL functions="+rows.size());
 }
}
