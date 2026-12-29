// @category Audit
// Aggregate CFG fingerprints; no device commands, constants, or full call graph export.
import ghidra.app.script.GhidraScript;
import ghidra.app.cmd.disassemble.DisassembleCommand;
import ghidra.program.model.address.*;
import ghidra.program.model.listing.*;
import ghidra.program.model.block.*;
import ghidra.program.model.symbol.*;
import ghidra.program.model.pcode.*;
import java.util.*;
import java.nio.file.*;
import java.security.MessageDigest;
import com.google.gson.*;

public class IRecoveryStructure extends GhidraScript {
 private String hash(String s)throws Exception{return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(s.getBytes()));}
 private String category(String m) {
  m=m.toUpperCase();if(m.startsWith("MOV")||m.startsWith("LEA")||m.startsWith("CMOV"))return "move";
  if(m.equals("TEST")||m.startsWith("CMP"))return "compare";
  if(m.startsWith("RET"))return "return";if(m.startsWith("CALL"))return "call";
  if(m.equals("JMP"))return "jump";if(m.startsWith("J"))return "conditional";
  if(m.startsWith("PUSH")||m.startsWith("POP")||m.equals("LEAVE"))return "stack";
  if(m.startsWith("NOP"))return "padding";return m.toLowerCase();
 }
 public void run() throws Exception {
  String id=currentProgram.getName();
  if(!Set.of("D15","F03","U05").contains(id))return;
  JsonObject meta=JsonParser.parseString(Files.readString(Paths.get(getScriptArgs()[0]))).getAsJsonObject().getAsJsonObject(id);
  Map<Long,String> allowedNames=new HashMap<>();for(JsonElement e:meta.getAsJsonArray("symbols")){JsonObject s=e.getAsJsonObject();allowedNames.put(s.get("address").getAsLong(),s.get("name").getAsString());}
  FunctionManager fm=currentProgram.getFunctionManager();List<Function> selected=new ArrayList<>();Map<Long,Integer> indices=new HashMap<>();int index=0;
  for(JsonElement e:meta.getAsJsonArray("functions")){JsonObject x=e.getAsJsonObject();Address a=toAddr(x.get("start").getAsLong());if(fm.getFunctionAt(a)!=null)fm.removeFunction(a);}
  for(JsonElement e:meta.getAsJsonArray("functions")){
   JsonObject x=e.getAsJsonObject();Address a=toAddr(x.get("start").getAsLong()),b=toAddr(x.get("end_exclusive").getAsLong()-1);String name=allowedNames.get(a.getOffset());
   Function f=fm.createFunction(name==null?null:"_"+name,a,new AddressSet(a,b),SourceType.ANALYSIS);
   indices.put(a.getOffset(),index++);if(id.equals("D15")||name!=null)selected.add(f);
  }
  for(Function f:selected)new DisassembleCommand(f.getEntryPoint(),f.getBody(),true).applyTo(currentProgram,monitor);
  BasicBlockModel model=new BasicBlockModel(currentProgram);List<Map<String,Object>> rows=new ArrayList<>();
  Set<String> publicApis=Set.of("strcmp","strncmp","strcasecmp","strncasecmp","strlen","malloc","calloc","free","memcpy","memmove","memset","strdup","snprintf","fprintf","printf","puts","fputs","IORegistryEntryCreateCFProperty","CFStringGetCString","CFRelease");
  for(Function f:selected){
   Map<String,Object> row=new LinkedHashMap<>();row.put("function_index",indices.get(f.getEntryPoint().getOffset()));row.put("entry",f.getEntryPoint().getOffset());row.put("reference_name",allowedNames.get(f.getEntryPoint().getOffset()));
   Map<String,Integer> pcode=new TreeMap<>(),classes=new TreeMap<>();List<String> sequence=new ArrayList<>();Set<String> calls=new TreeSet<>();
   int count=0,bytes=0,conditional=0,jumps=0,computed=0,callCount=0,returns=0;long last=-1;boolean gaps=false;
   for(Instruction in:currentProgram.getListing().getInstructions(f.getBody(),true)){
    count++;bytes+=in.getLength();if(last!=-1&&in.getAddress().getOffset()!=last)gaps=true;last=in.getMaxAddress().getOffset()+1;
    String c=category(in.getMnemonicString());if(!c.equals("padding")){classes.merge(c,1,Integer::sum);sequence.add(c);}
    for(PcodeOp op:in.getPcode())pcode.merge(op.getMnemonic(),1,Integer::sum);
    FlowType flow=in.getFlowType();if(flow.isConditional())conditional++;if(flow.isJump())jumps++;if(flow.isComputed())computed++;if(flow.isCall())callCount++;if(c.equals("return"))returns++;
    if(flow.isCall())for(Address a:in.getFlows()){
     Symbol symbol=getSymbolAt(a);if(symbol!=null){String n=symbol.getName().replaceFirst("^_+","");if(publicApis.contains(n))calls.add(n);}
    }
   }
   List<CodeBlock> blocks=new ArrayList<>();CodeBlockIterator bi=model.getCodeBlocksContaining(f.getBody(),monitor);
   while(bi.hasNext()){CodeBlock b=bi.next();if(f.getBody().contains(b.getFirstStartAddress()))blocks.add(b);}
   Map<Address,Integer> blockIndex=new HashMap<>();for(int i=0;i<blocks.size();i++)blockIndex.put(blocks.get(i).getFirstStartAddress(),i);
   List<Set<Integer>> out=new ArrayList<>(),incoming=new ArrayList<>();for(int i=0;i<blocks.size();i++){out.add(new HashSet<>());incoming.add(new HashSet<>());}
   for(int i=0;i<blocks.size();i++){
    CodeBlockReferenceIterator ri=blocks.get(i).getDestinations(monitor);
    while(ri.hasNext()){CodeBlockReference ref=ri.next();if(ref.getFlowType().isCall())continue;CodeBlock dest=ref.getDestinationBlock();if(dest==null)continue;Integer j=blockIndex.get(dest.getFirstStartAddress());if(j!=null){out.get(i).add(j);incoming.get(j).add(i);}}
   }
   int edges=out.stream().mapToInt(Set::size).sum();List<String> colors=new ArrayList<>();
   for(int i=0;i<blocks.size();i++)colors.add(incoming.get(i).size()+":"+out.get(i).size());
   for(int iteration=0;iteration<4;iteration++){
    List<String> next=new ArrayList<>();for(int i=0;i<blocks.size();i++){List<String> inputs=new ArrayList<>(),outputs=new ArrayList<>();for(int j:incoming.get(i))inputs.add(colors.get(j));for(int j:out.get(i))outputs.add(colors.get(j));Collections.sort(inputs);Collections.sort(outputs);next.add(hash(colors.get(i)+"|"+inputs+"|"+outputs));}colors=next;
   }
   Collections.sort(colors);row.put("cfg_shape_sha256",hash(colors.toString()));row.put("blocks",blocks.size());row.put("internal_edges",edges);
   row.put("instruction_count",count);row.put("decoded_bytes",bytes);row.put("noncontiguous_decode",gaps);row.put("conditional_transfers",conditional);row.put("jump_transfers",jumps);row.put("computed_transfers",computed);row.put("call_count",callCount);row.put("return_count",returns);
   row.put("operation_classes",classes);row.put("operation_sequence",sequence);row.put("raw_pcode_histogram",pcode);row.put("recognized_standard_calls",calls);rows.add(row);
  }
  Map<String,Object> result=new LinkedHashMap<>();result.put("program",id);result.put("functions",rows);result.put("limits",List.of("CFG fingerprints are aggregate evidence, not semantic equivalence","Computed jumps may have incomplete edges without decompiler-assisted recovery","Only standard-library call names are exported","No request parameters, device command strings, or firmware/security flows exported"));
  Path dir=Paths.get(getScriptArgs()[1]);Files.createDirectories(dir);Files.writeString(dir.resolve(id+"-structure.json"),new GsonBuilder().setPrettyPrinting().create().toJson(result)+"\n");println("IRECOVERY_STRUCTURE "+id+" functions="+rows.size());
 }
}
