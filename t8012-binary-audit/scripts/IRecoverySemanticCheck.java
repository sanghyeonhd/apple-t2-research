// @category Audit
// Bounded candidate validation; no C listing or device-operation constants exported.
import ghidra.app.script.GhidraScript;
import ghidra.app.decompiler.*;
import ghidra.program.model.listing.*;
import ghidra.program.model.address.*;
import ghidra.program.model.pcode.*;
import ghidra.program.model.symbol.*;
import java.nio.file.*;
import java.util.*;
import java.security.MessageDigest;
import com.google.gson.*;

public class IRecoverySemanticCheck extends GhidraScript {
 private String rootShape(Varnode v,int depth,Set<Varnode> seen) {
  if(v==null)return "none";if(v.isConstant())return v.getOffset()==0?"zero":"constant";
  if(depth==0||seen.contains(v))return "value";seen.add(v);PcodeOp op=v.getDef();if(op==null)return "input";
  if(op.getOpcode()==PcodeOp.COPY||op.getOpcode()==PcodeOp.CAST)return rootShape(op.getInput(0),depth-1,seen);
  if(op.getOpcode()==PcodeOp.CALL||op.getOpcode()==PcodeOp.CALLIND)return "call_result";
  List<String> args=new ArrayList<>();for(int i=0;i<op.getNumInputs();i++)args.add(rootShape(op.getInput(i),depth-1,new HashSet<>(seen)));return op.getMnemonic()+args;
 }
 public void run()throws Exception {
  String id=currentProgram.getName();if(!Set.of("D15","F03","U05").contains(id))return;
  JsonObject meta=JsonParser.parseString(Files.readString(Paths.get(getScriptArgs()[0]))).getAsJsonObject().getAsJsonObject(id);
  JsonObject selection=JsonParser.parseString(Files.readString(Paths.get(getScriptArgs()[1]))).getAsJsonObject();Set<Integer> wanted=new HashSet<>();
  if(id.equals("D15"))for(JsonElement e:selection.getAsJsonArray("D15_function_indices"))wanted.add(e.getAsInt());
  Map<Long,String> names=new HashMap<>();for(JsonElement e:meta.getAsJsonArray("symbols")){JsonObject s=e.getAsJsonObject();names.put(s.get("address").getAsLong(),s.get("name").getAsString());}
  Set<String> standard=Set.of("strcmp","strncmp","strcasecmp","strncasecmp","strlen","malloc","calloc","free","memcpy","memmove","memset","strdup","snprintf","fprintf","printf","puts","fputs","CFRelease","IORegistryEntryCreateCFProperty");
  // Distinguish a direct tail call from inlining the following function's body.
  int preIndex=0,tailAnnotations=0;
  for(JsonElement e:meta.getAsJsonArray("functions")) {
   JsonObject x=e.getAsJsonObject();long address=x.get("start").getAsLong();int fi=preIndex++;
   if(id.equals("D15")?!wanted.contains(fi):!names.containsKey(address))continue;
   Function f=getFunctionAt(toAddr(address));if(f==null)continue;
   for(Instruction in:currentProgram.getListing().getInstructions(f.getBody(),true)) {
    FlowType flow=in.getFlowType();Address[] destinations=in.getFlows();
    if(flow.isJump()&&!flow.isConditional()&&!flow.isComputed()&&destinations.length==1&&!f.getBody().contains(destinations[0])&&getFunctionAt(destinations[0])!=null){in.setFlowOverride(FlowOverride.CALL_RETURN);tailAnnotations++;}
   }
  }
  DecompInterface dec=new DecompInterface();dec.openProgram(currentProgram);List<Map<String,Object>> rows=new ArrayList<>();int index=0;
  for(JsonElement e:meta.getAsJsonArray("functions")) {
   JsonObject x=e.getAsJsonObject();long address=x.get("start").getAsLong();int functionIndex=index++;
   if(id.equals("D15")?!wanted.contains(functionIndex):!names.containsKey(address))continue;
   Function f=getFunctionAt(toAddr(address));if(f==null)continue;
   DecompileResults d=dec.decompileFunction(f,25,monitor);Map<String,Object> row=new LinkedHashMap<>();row.put("function_index",functionIndex);row.put("reference_name",names.get(address));row.put("completed",d.decompileCompleted());
   if(d.getHighFunction()!=null&&d.getDecompiledFunction()!=null) {
    String c=d.getDecompiledFunction().getC();row.put("bad_instruction_or_unrecovered_switch",c.contains("halt_baddata")||c.contains("Could not recover jumptable")||c.contains("Bad instruction"));row.put("warning_present",c.contains("WARNING"));
    HighFunction high=d.getHighFunction();Map<String,Integer> ops=new TreeMap<>();List<String> returns=new ArrayList<>();Set<String> calls=new TreeSet<>();int globalWrites=0;
    Iterator<PcodeOpAST> it=high.getPcodeOps();while(it.hasNext()){
     PcodeOpAST op=it.next();ops.merge(op.getMnemonic(),1,Integer::sum);
     Varnode output=op.getOutput();if(op.getOpcode()==PcodeOp.COPY&&output!=null&&output.getAddress().isMemoryAddress())globalWrites++;
     if(op.getOpcode()==PcodeOp.RETURN)for(int i=1;i<op.getNumInputs();i++)returns.add(rootShape(op.getInput(i),5,new HashSet<>()));
     if(op.getOpcode()==PcodeOp.CALL&&op.getNumInputs()>0){Address a=op.getInput(0).getAddress();Symbol sym=getSymbolAt(a);if(sym!=null){String n=sym.getName().replaceFirst("^_+","");if(standard.contains(n))calls.add(n);}}
    }
    Collections.sort(returns);row.put("high_pcode_histogram",ops);row.put("return_shapes",returns);row.put("modeled_global_copy_outputs",globalWrites);row.put("recognized_standard_calls",calls);row.put("high_cfg_blocks",high.getBasicBlocks().size());
   }
   rows.add(row);
  }
  dec.dispose();Path dir=Paths.get(getScriptArgs()[2]);Files.writeString(dir.resolve(id+"-semantic.json"),new GsonBuilder().setPrettyPrinting().create().toJson(rows)+"\n");println("IRECOVERY_SEMANTIC "+id+" count="+rows.size()+" direct_tail_annotations="+tailAnnotations);
 }
}
