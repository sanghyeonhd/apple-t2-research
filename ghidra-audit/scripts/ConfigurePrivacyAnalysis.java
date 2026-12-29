// @category Audit
import ghidra.app.script.GhidraScript;
import java.util.*;
public class ConfigurePrivacyAnalysis extends GhidraScript {
 public void run() throws Exception {
  Map<String,String> opts=getCurrentAnalysisOptionsAndValues(currentProgram);
  for(String name:opts.keySet()) {
   if(name.equals("Decompiler Switch Analysis") || name.equals("Decompiler Parameter ID") || name.equals("Aggressive Instruction Finder")) {
    setAnalysisOption(currentProgram,name,"false");
    println("AUDIT_ANALYSIS_OPTION "+name+"=false");
   }
  }
 }
}
