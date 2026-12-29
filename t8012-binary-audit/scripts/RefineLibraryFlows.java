// @category Audit
// Analysis annotations only: standard non-returning assertions and explicit tail jumps.
import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.*;
import ghidra.program.model.symbol.*;
import ghidra.program.model.address.*;
import java.util.*;
import java.nio.file.*;
import com.google.gson.*;

public class RefineLibraryFlows extends GhidraScript {
 private String clean(String n){return n.replaceFirst("^_+","");}
 public void run() throws Exception {
  if(!Set.of("D13","MAIN","F02","U03","U05","U06","U07","F03").contains(currentProgram.getName()))return;
  JsonObject meta=JsonParser.parseString(Files.readString(Paths.get(getScriptArgs()[0]))).getAsJsonObject().getAsJsonObject(currentProgram.getName());
  Set<String> noReturnNames=Set.of("assert_rtn","assert_fail","abort","stack_chk_fail","exit");
  Set<Address> noReturnAddresses=new HashSet<>();List<Map<String,Object>> annotations=new ArrayList<>();
  for(Symbol s:currentProgram.getSymbolTable().getAllSymbols(true))if(noReturnNames.contains(clean(s.getName()))) {
   noReturnAddresses.add(s.getAddress());Function f=getFunctionAt(s.getAddress());
   if(f!=null)f.setNoReturn(true);
  }
  for(JsonElement e:meta.getAsJsonArray("symbols")) {
   JsonObject s=e.getAsJsonObject();String name=s.get("name").getAsString();Function f=getFunctionAt(toAddr(s.get("address").getAsLong()));
   if(f==null)continue;
   boolean sawNoReturnCall=false,sawReturn=false,sawConditional=false;
   for(Instruction in:currentProgram.getListing().getInstructions(f.getBody(),true)) {
    FlowType flow=in.getFlowType();if(flow.isTerminal()&&in.getMnemonicString().startsWith("RET"))sawReturn=true;
    if(flow.isConditional())sawConditional=true;
    Address[] destinations=in.getFlows();
    if(flow.isCall())for(Address target:destinations) {
     if(noReturnAddresses.contains(target))sawNoReturnCall=true;
     Symbol sym=getSymbolAt(target);if(sym!=null&&noReturnNames.contains(clean(sym.getName())))sawNoReturnCall=true;
     Function targetFunction=getFunctionAt(target);if(targetFunction!=null&&noReturnNames.contains(clean(targetFunction.getName())))sawNoReturnCall=true;
    }
    if(flow.isJump()&&!flow.isConditional()&&!flow.isComputed()&&destinations.length==1&&!f.getBody().contains(destinations[0])&&getFunctionAt(destinations[0])!=null) {
     in.setFlowOverride(FlowOverride.CALL_RETURN);
     Map<String,Object> a=new LinkedHashMap<>();a.put("function",name);a.put("annotation","direct_tail_jump_as_call_return");annotations.add(a);
    }
   }
   if(name.contains(".cold.")&&sawNoReturnCall&&!sawReturn&&!sawConditional) {
    f.setNoReturn(true);Map<String,Object>a=new LinkedHashMap<>();a.put("function",name);a.put("annotation","linear_assertion_error_helper_no_return");annotations.add(a);
   }
  }
  Path dir=Paths.get(getScriptArgs()[1]);Files.createDirectories(dir);
  Files.writeString(dir.resolve(currentProgram.getName()+"-flow-annotations.json"),new GsonBuilder().setPrettyPrinting().create().toJson(annotations)+"\n");
  println("LIBRARY_FLOW_ANNOTATIONS "+currentProgram.getName()+" count="+annotations.size()+" known_no_return_symbols="+noReturnAddresses.size());
 }
}
