// @category Audit
// Resolve only simple constant-address calculations to establish memory access widths.
// Never read a callback value, invoke code, or follow a callback's implementation.
import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.*;
import ghidra.program.model.address.*;
import ghidra.program.model.pcode.*;
import ghidra.program.model.data.*;
import java.util.*;
import java.nio.file.*;
import com.google.gson.*;

public class IRecoveryIndexedDataWidths extends GhidraScript {
 private String key(Varnode v){return v.getAddress().toString();}
 private Long value(Varnode v,Map<String,Long> state){if(v.isConstant())return Long.valueOf(v.getOffset());return state.get(key(v));}
 private long limit(long v,int size){return size>=8?v:v&((1L<<(size*8))-1);}
 public void run()throws Exception {
  String id=currentProgram.getName();JsonObject meta=JsonParser.parseString(Files.readString(Paths.get(getScriptArgs()[0]))).getAsJsonObject().getAsJsonObject(id);
  JsonArray before=JsonParser.parseString(Files.readString(Paths.get(getScriptArgs()[1]).resolve(id+"-warnings.json"))).getAsJsonArray();
  Set<Integer> indices=new HashSet<>();Set<Long> wanted=new HashSet<>();
  for(JsonElement e:before){JsonObject f=e.getAsJsonObject();indices.add(f.get("function_index").getAsInt());for(JsonElement g:f.getAsJsonArray("global_symbols")){
   long a=Long.parseUnsignedLong(g.getAsJsonObject().get("address").getAsString(),16);Address addr=toAddr(a);
   if(currentProgram.getMemory().contains(addr)&&!currentProgram.getMemory().getBlock(addr).isExecute()){Data d=getDataContaining(addr);if(d==null||d.getLength()==1)wanted.add(a);}
  }}
  Map<Long,Set<Integer>> sizes=new TreeMap<>();Map<Long,Integer> evidence=new TreeMap<>();int index=0;
  for(JsonElement e:meta.getAsJsonArray("functions")){
   long entry=e.getAsJsonObject().get("start").getAsLong();int fi=index++;if(!indices.contains(fi))continue;Function f=getFunctionAt(toAddr(entry));if(f==null)continue;
   Map<String,Long> registers=new HashMap<>();
   for(Instruction in:currentProgram.getListing().getInstructions(f.getBody(),true)){
    Map<String,Long> state=new HashMap<>(registers);
    for(PcodeOp op:in.getPcode()){
     int code=op.getOpcode();Varnode output=op.getOutput();Long result=null;
     if((code==PcodeOp.LOAD||code==PcodeOp.STORE)&&op.getNumInputs()>1){Long address=value(op.getInput(1),state);if(address!=null&&wanted.contains(address)){
      int width=code==PcodeOp.LOAD?output.getSize():op.getInput(2).getSize();sizes.computeIfAbsent(address,k->new TreeSet<>()).add(width);evidence.merge(address,1,Integer::sum);
     }}
     if(output!=null){
      Long a=op.getNumInputs()>0?value(op.getInput(0),state):null,b=op.getNumInputs()>1?value(op.getInput(1),state):null;
      if(a!=null){
       if(code==PcodeOp.COPY||code==PcodeOp.CAST||code==PcodeOp.INT_ZEXT)result=limit(a,op.getInput(0).getSize());
       else if(code==PcodeOp.INT_SEXT){int shift=64-op.getInput(0).getSize()*8;result=(a<<shift)>>shift;}
       else if(b!=null){if(code==PcodeOp.INT_ADD||code==PcodeOp.PTRSUB)result=a+b;else if(code==PcodeOp.INT_SUB)result=a-b;else if(code==PcodeOp.INT_MULT)result=a*b;else if(code==PcodeOp.INT_AND)result=a&b;else if(code==PcodeOp.INT_LEFT)result=a<<b;}
      }
      state.remove(key(output));if(result!=null)state.put(key(output),limit(result,output.getSize()));
      if(output.isRegister()){registers.remove(key(output));if(result!=null)registers.put(key(output),limit(result,output.getSize()));}
     }
    }
    if(in.getFlowType().isCall()||in.getFlowType().isJump()||in.getFlowType().isTerminal())registers.clear();
   }
  }
  List<Map<String,Object>> changes=new ArrayList<>();
  for(long a:wanted){Set<Integer> widths=sizes.getOrDefault(a,Collections.emptySet());Map<String,Object> x=new LinkedHashMap<>();x.put("address",Long.toHexString(a));x.put("observed_indexed_access_bytes",widths);x.put("supporting_accesses",evidence.getOrDefault(a,0));
   if(widths.size()==1&&Set.of(2,4,8).contains(widths.iterator().next())){int width=widths.iterator().next();Address addr=toAddr(a);boolean safe=true;for(int i=0;i<width;i++)if(!currentProgram.getMemory().contains(addr.add(i))||getInstructionContaining(addr.add(i))!=null)safe=false;
    if(safe){clearListing(addr,addr.add(width-1));DataType type=width==8?Undefined8DataType.dataType:width==4?Undefined4DataType.dataType:Undefined2DataType.dataType;createData(addr,type);x.put("applied_type",type.getName());}
   }else x.put("status","no_unambiguous_width");changes.add(x);
  }
  Path dir=Paths.get(getScriptArgs()[2]);Files.writeString(dir.resolve(id+"-indexed-widths.json"),new GsonBuilder().setPrettyPrinting().create().toJson(changes)+"\n");println("IRECOVERY_INDEXED_WIDTHS "+id+" candidates="+changes.size());
 }
}
