// @category Audit
// Classify constant return objects of small diagnostic candidates; no raw contents exported.
import ghidra.app.script.GhidraScript;
import ghidra.app.decompiler.*;
import ghidra.program.model.listing.*;
import ghidra.program.model.address.*;
import ghidra.program.model.pcode.*;
import java.util.*;
import java.nio.file.*;
import java.security.MessageDigest;
import com.google.gson.*;

public class IRecoveryReturnAnchors extends GhidraScript {
 private void collect(Varnode v,int depth,Set<Varnode> seen,Set<Long> addresses) {
  if(v==null||depth==0||seen.contains(v))return;seen.add(v);
  if(v.isConstant()){long x=v.getOffset();if(x!=0&&currentProgram.getMemory().contains(toAddr(x)))addresses.add(x);return;}
  PcodeOp op=v.getDef();if(op==null)return;if(op.getOpcode()==PcodeOp.CALL||op.getOpcode()==PcodeOp.CALLIND)return;
  for(int i=0;i<op.getNumInputs();i++)collect(op.getInput(i),depth-1,seen,addresses);
 }
 public void run()throws Exception {
  String id=currentProgram.getName();JsonObject meta=JsonParser.parseString(Files.readString(Paths.get(getScriptArgs()[0]))).getAsJsonObject().getAsJsonObject(id);
  Map<Long,String> names=new HashMap<>();for(JsonElement e:meta.getAsJsonArray("symbols")){JsonObject x=e.getAsJsonObject();names.put(x.get("address").getAsLong(),x.get("name").getAsString());}
  Set<Integer> targetIndices=Set.of(59,60,123,124);Set<String> referenceNames=Set.of("irecv_strerror","irecv_devices_get_all");
  DecompInterface dec=new DecompInterface();dec.openProgram(currentProgram);List<Map<String,Object>> rows=new ArrayList<>();int index=0;
  for(JsonElement e:meta.getAsJsonArray("functions")) {
   long entry=e.getAsJsonObject().get("start").getAsLong();int fi=index++;
   if(id.equals("D15")?!targetIndices.contains(fi):!referenceNames.contains(names.getOrDefault(entry,"")))continue;
   Function f=getFunctionAt(toAddr(entry));DecompileResults d=dec.decompileFunction(f,20,monitor);if(d.getHighFunction()==null)continue;
   Set<Long> addresses=new TreeSet<>();Iterator<PcodeOpAST> it=d.getHighFunction().getPcodeOps();
   while(it.hasNext()){PcodeOpAST op=it.next();if(op.getOpcode()==PcodeOp.RETURN)for(int i=1;i<op.getNumInputs();i++)collect(op.getInput(i),8,new HashSet<>(),addresses);}
   List<Map<String,Object>> objects=new ArrayList<>();
   for(long value:addresses) {
    Address a=toAddr(value);Map<String,Object> object=new LinkedHashMap<>();object.put("memory_block",currentProgram.getMemory().getBlock(a).getName());object.put("writable",currentProgram.getMemory().getBlock(a).isWrite());
    if(!currentProgram.getMemory().getBlock(a).isInitialized()){object.put("kind","uninitialized_data");objects.add(object);continue;}
    StringBuilder text=new StringBuilder();boolean ascii=true,terminated=false;
    for(int i=0;i<160;i++){if(!currentProgram.getMemory().contains(a.add(i))){ascii=false;break;}int b=currentProgram.getMemory().getByte(a.add(i))&255;if(b==0){terminated=true;break;}if(b<32||b>126){ascii=false;break;}text.append((char)b);}
    if(ascii&&terminated&&text.length()>0){object.put("kind","ascii_string");object.put("characters",text.length());object.put("string_sha256",HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(text.toString().getBytes())));}
    else object.put("kind","non_string_or_empty_data");objects.add(object);
   }
   Map<String,Object> row=new LinkedHashMap<>();row.put("function_index",fi);row.put("reference_name",names.get(entry));row.put("constant_return_objects",objects);rows.add(row);
  }
  dec.dispose();Path dir=Paths.get(getScriptArgs()[1]);Files.writeString(dir.resolve(id+"-return-anchors.json"),new GsonBuilder().setPrettyPrinting().create().toJson(rows)+"\n");println("IRECOVERY_RETURN_ANCHORS "+id+" functions="+rows.size());
 }
}
