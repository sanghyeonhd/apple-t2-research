// @category Audit
// Selected general-purpose library functions only; no device operations are executed.
import ghidra.app.script.GhidraScript;
import ghidra.app.decompiler.*;
import ghidra.program.model.address.*;
import ghidra.program.model.listing.*;
import ghidra.program.model.symbol.*;
import ghidra.program.model.pcode.*;
import java.nio.file.*;
import java.util.*;
import com.google.gson.*;

public class LibusbDetailedEvidence extends GhidraScript {
 private String resolve(Address a){Function f=getFunctionAt(a);if(f==null&&a.getAddressSpace().isConstantSpace())f=getFunctionAt(toAddr(a.getOffset()));if(f==null)return null;if(f.isThunk()){Function t=f.getThunkedFunction(true);if(t!=null)f=t;}return f.getName().replaceFirst("^_+","");}
 public void run()throws Exception{
  String id=currentProgram.getName();if(!Set.of("D15","REF_O2","REF_Os").contains(id))return;
  JsonObject metadata=JsonParser.parseString(Files.readString(Paths.get(getScriptArgs()[0]))).getAsJsonObject().getAsJsonObject(id);
  Set<Integer> target=new HashSet<>();for(JsonElement e:JsonParser.parseString(Files.readString(Paths.get(getScriptArgs()[1]))).getAsJsonObject().getAsJsonArray("D15"))target.add(e.getAsInt());
  Set<String> names=Set.of("libusb_ref_device","libusb_free_device_list","libusb_get_bus_number","libusb_get_device_address","libusb_get_device_speed","libusb_get_max_packet_size","libusb_get_max_iso_packet_size","libusb_get_device","libusb_set_debug","libusb_has_capability","libusb_error_name","libusb_get_version","usbi_parse_descriptor","usbi_get_config_index_by_value","libusb_get_config_descriptor_by_value","libusb_free_config_descriptor","clear_interface","usbi_mutex_init_recursive");
  Map<Long,String> symbols=new HashMap<>();for(JsonElement e:metadata.getAsJsonArray("symbols")){JsonObject s=e.getAsJsonObject();symbols.put(s.get("address").getAsLong(),s.get("name").getAsString());}
  Map<Long,Integer> indices=new HashMap<>();int index=0;for(JsonElement e:metadata.getAsJsonArray("functions"))indices.put(e.getAsJsonObject().get("start").getAsLong(),index++);
  Path root=Paths.get(getScriptArgs()[2]);DecompInterface dec=new DecompInterface();dec.openProgram(currentProgram);List<Map<String,Object>> result=new ArrayList<>();index=0;
  for(JsonElement e:metadata.getAsJsonArray("functions")){
   JsonObject record=e.getAsJsonObject();long entry=record.get("start").getAsLong();int fi=index++;String name=symbols.get(entry);
   if(id.equals("D15")?!target.contains(fi):!names.contains(name==null?"":name))continue;
   Function f=getFunctionAt(toAddr(entry));if(f==null)continue;
   // A jump to another recorded function is a tail call, not part of this body.
   for(Instruction in:currentProgram.getListing().getInstructions(f.getBody(),true)){Address[] destinations=in.getFlows();FlowType flow=in.getFlowType();if(flow.isJump()&&!flow.isConditional()&&!flow.isComputed()&&destinations.length==1&&!f.getBody().contains(destinations[0])&&getFunctionAt(destinations[0])!=null)in.setFlowOverride(FlowOverride.CALL_RETURN);}
   dec.flushCache();DecompileResults d=dec.decompileFunction(f,35,monitor);Map<String,Object> out=new LinkedHashMap<>();out.put("function_index",fi);out.put("source_function",name);out.put("completed",d.decompileCompleted());
   List<Map<String,Object>> calls=new ArrayList<>();List<String> mnemonics=new ArrayList<>();
   for(Instruction in:currentProgram.getListing().getInstructions(f.getBody(),true)){
    mnemonics.add(in.getMnemonicString());if(in.getFlowType().isCall())for(Address a:in.getFlows()){
     Map<String,Object> call=new LinkedHashMap<>();String callee=resolve(a);if(callee!=null&&!callee.startsWith("FUN_"))call.put("name",callee);if(indices.containsKey(a.getOffset()))call.put("function_index",indices.get(a.getOffset()));if(!call.isEmpty())calls.add(call);
    }
   }
   out.put("direct_calls",calls);out.put("instruction_count",mnemonics.size());
   if(d.getDecompiledFunction()!=null){String c=d.getDecompiledFunction().getC();List<String>warnings=new ArrayList<>();java.util.regex.Matcher match=java.util.regex.Pattern.compile("(?s)/\\*.*?\\*/").matcher(c);while(match.find())if(match.group().contains("WARNING"))warnings.add(match.group());out.put("warnings",warnings);out.put("bad_flow_warning",c.contains("Could not recover jumptable")||c.contains("halt_baddata"));
    String filename=id+"_"+(name==null?"candidate_"+fi:name)+".c";Files.writeString(root.resolve("decompiled").resolve(filename),c+"\n");out.put("decompiled_file",filename);
   }
   result.add(out);
  }
  dec.dispose();Files.writeString(root.resolve("detail").resolve(id+".json"),new GsonBuilder().setPrettyPrinting().create().toJson(result)+"\n");println("LIBUSB_DETAIL "+id+" count="+result.size());
 }
}
