// @category Audit
// Correct imported thunks and evidence-backed data widths in a copied analysis project.
import ghidra.app.script.GhidraScript;
import ghidra.app.cmd.disassemble.DisassembleCommand;
import ghidra.program.model.address.*;
import ghidra.program.model.listing.*;
import ghidra.program.model.symbol.*;
import ghidra.program.model.pcode.*;
import ghidra.program.model.data.*;
import java.util.*;
import java.nio.file.*;
import com.google.gson.*;

public class IRecoveryRepairAnnotations extends GhidraScript {
 private String clean(String n){return n.replaceFirst("^_+","");}
 public void run() throws Exception {
  String id=currentProgram.getName();JsonArray stubs=JsonParser.parseString(Files.readString(Paths.get(getScriptArgs()[0]))).getAsJsonObject().getAsJsonArray(id);
  Map<String,Function> external=new HashMap<>();
  for(Symbol s:currentProgram.getSymbolTable().getAllSymbols(true))if(s.isExternal()){
   Function f=getFunctionAt(s.getAddress());if(f!=null)external.put(clean(s.getName()),f);
  }
  List<Map<String,Object>> links=new ArrayList<>();Set<String> noReturn=Set.of("stack_chk_fail","assert_rtn","abort","exit");
  for(JsonElement e:stubs){
   JsonObject x=e.getAsJsonObject();String raw=x.get("symbol").getAsString(),name=clean(raw);Address a=toAddr(x.get("address").getAsLong());int length=x.get("bytes").getAsInt();
   Function ext=external.get(name);
   if(ext==null){ExternalLocation location=currentProgram.getExternalManager().addExtFunction("<EXTERNAL>",raw,null,SourceType.IMPORTED);ext=location.getFunction();external.put(name,ext);}
   new DisassembleCommand(a,new AddressSet(a,a.add(length-1)),false).applyTo(currentProgram,monitor);
   Function f=getFunctionAt(a);if(f==null)f=currentProgram.getFunctionManager().createFunction(null,a,new AddressSet(a,a.add(length-1)),SourceType.IMPORTED);
   f.setThunkedFunction(ext);
   if(noReturn.contains(name)){ext.setNoReturn(true);f.setNoReturn(true);}
   if(name.equals("objc_registerThreadWithCollector")){
    ext.setReturnType(VoidDataType.dataType,SourceType.IMPORTED);ext.setVarArgs(false);while(ext.getParameterCount()>0)ext.removeParameter(0);
   }
   Map<String,Object> row=new LinkedHashMap<>();row.put("import",name);row.put("stub_bytes",length);row.put("non_returning",noReturn.contains(name));links.add(row);
  }
  JsonArray warnings=JsonParser.parseString(Files.readString(Paths.get(getScriptArgs()[1]).resolve(id+"-warnings.json"))).getAsJsonArray();Set<Address> globals=new TreeSet<>();
  for(JsonElement e:warnings)for(JsonElement g:e.getAsJsonObject().getAsJsonArray("global_symbols"))globals.add(toAddr(Long.parseUnsignedLong(g.getAsJsonObject().get("address").getAsString(),16)));
  List<Map<String,Object>> dataChanges=new ArrayList<>();
  for(Address a:globals){
   if(!currentProgram.getMemory().contains(a)||currentProgram.getMemory().getBlock(a).isExecute())continue;
   Data old=getDataContaining(a);if(old!=null&&!old.getDataType().getName().startsWith("undefined"))continue;
   Set<Integer> sizes=new TreeSet<>();int evidenceCount=0;
   for(Reference ref:getReferencesTo(a)){
    Instruction in=getInstructionContaining(ref.getFromAddress());if(in==null)continue;boolean found=false;
    for(PcodeOp op:in.getPcode()){
     Varnode output=op.getOutput();if(output!=null&&output.getAddress().equals(a)){sizes.add(output.getSize());found=true;}
     for(int i=0;i<op.getNumInputs();i++){Varnode v=op.getInput(i);if(v.getAddress().equals(a)){sizes.add(v.getSize());found=true;}}
    }
    if(!found&&(ref.getReferenceType().isRead()||ref.getReferenceType().isWrite()))for(PcodeOp op:in.getPcode()){
     if(ref.getReferenceType().isRead()&&op.getOpcode()==PcodeOp.LOAD&&op.getOutput()!=null){sizes.add(op.getOutput().getSize());found=true;}
     if(ref.getReferenceType().isWrite()&&op.getOpcode()==PcodeOp.STORE){sizes.add(op.getInput(2).getSize());found=true;}
    }
    if(found)evidenceCount++;
   }
   Map<String,Object> row=new LinkedHashMap<>();row.put("address",a.toString());row.put("observed_access_bytes",sizes);row.put("supporting_instruction_references",evidenceCount);row.put("old_type",old==null?"undefined":old.getDataType().getName());
   if(sizes.size()==1&&Set.of(2,4,8).contains(sizes.iterator().next())){
    int width=sizes.iterator().next();boolean safe=true;
    for(int i=0;i<width;i++)if(!currentProgram.getMemory().contains(a.add(i))||getInstructionContaining(a.add(i))!=null)safe=false;
    if(safe){clearListing(a,a.add(width-1));DataType type=width==8?Undefined8DataType.dataType:width==4?Undefined4DataType.dataType:Undefined2DataType.dataType;createData(a,type);row.put("applied_type",type.getName());}
   }else row.put("status","insufficient_or_conflicting_width_evidence");
   dataChanges.add(row);
  }
  Map<String,Object> out=new LinkedHashMap<>();out.put("program",id);out.put("import_thunks",links);out.put("data_width_evidence",dataChanges);out.put("signature_source","Local Apple SDK objc-auto.h declares void objc_registerThreadWithCollector(void)");
  Path dir=Paths.get(getScriptArgs()[2]);Files.createDirectories(dir);Files.writeString(dir.resolve(id+"-annotations.json"),new GsonBuilder().setPrettyPrinting().create().toJson(out)+"\n");println("IRECOVERY_ANNOTATIONS "+id+" imports="+links.size()+" data_candidates="+dataChanges.size());
 }
}
