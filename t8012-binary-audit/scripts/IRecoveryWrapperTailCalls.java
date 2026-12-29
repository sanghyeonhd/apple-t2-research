// @category Audit
// Preserve three preselected generic wrapper boundaries; do not follow their targets.
import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.*;
import ghidra.program.model.symbol.*;
import java.nio.file.*;
import java.util.*;
import com.google.gson.*;

public class IRecoveryWrapperTailCalls extends GhidraScript {
 private boolean reg(Instruction in,int operand,String name){return in.getRegister(operand)!=null&&in.getRegister(operand).getName().equalsIgnoreCase(name);}
 public void run()throws Exception{
  if(!currentProgram.getName().equals("D15"))return;
  JsonArray functions=JsonParser.parseString(Files.readString(Paths.get(getScriptArgs()[0]))).getAsJsonObject().getAsJsonObject("D15").getAsJsonArray("functions");
  List<Map<String,Object>> rows=new ArrayList<>();
  for(int index:List.of(51,52,53)){
   JsonObject meta=functions.get(index).getAsJsonObject();Function f=getFunctionAt(toAddr(meta.get("start").getAsLong()));
   List<Instruction> code=new ArrayList<>();for(Instruction in:currentProgram.getListing().getInstructions(f.getBody(),true))code.add(in);
   boolean frame=code.size()>2&&code.get(0).getMnemonicString().equals("PUSH")&&reg(code.get(0),0,"RBP")&&code.get(1).getMnemonicString().equals("MOV")&&reg(code.get(1),0,"RBP")&&reg(code.get(1),1,"RSP");
   int changes=0;List<String> evidence=new ArrayList<>();
   for(int i=1;i<code.size();i++){
    Instruction in=code.get(i),previous=code.get(i-1);FlowType flow=in.getFlowType();
    if(frame&&flow.isJump()&&flow.isComputed()&&!flow.isConditional()&&in.getNumOperands()==1&&in.getRegister(0)!=null&&previous.getMnemonicString().equals("POP")&&reg(previous,0,"RBP")&&previous.getMaxAddress().next().equals(in.getAddress())){
     in.setFlowOverride(FlowOverride.CALL_RETURN);changes++;evidence.add("frame setup PUSH RBP / MOV RBP,RSP; frame restored POP RBP immediately before register JMP");
    }
   }
   Map<String,Object> row=new LinkedHashMap<>();row.put("function_index",index);row.put("metadata_bytes",meta.get("end_exclusive").getAsLong()-meta.get("start").getAsLong());row.put("computed_tail_annotations",changes);row.put("evidence",evidence);row.put("target_body_followed",false);rows.add(row);
  }
  Files.writeString(Paths.get(getScriptArgs()[1]),new GsonBuilder().setPrettyPrinting().create().toJson(rows)+"\n");println("IRECOVERY_WRAPPER_TAIL_CALLS "+rows.size());
 }
}
