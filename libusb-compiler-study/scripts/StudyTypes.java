// @category SourceCompilerStudy
// Analyze only the freshly built official-source study libraries.
import ghidra.app.script.GhidraScript;
import ghidra.app.decompiler.*;
import ghidra.program.model.listing.*;
import ghidra.program.model.symbol.*;
import ghidra.program.model.pcode.*;
import ghidra.program.model.data.*;
import java.nio.file.*;
import java.util.*;
import com.google.gson.*;

public class StudyTypes extends GhidraScript {
 private String clean(String name){return name.replaceFirst("^_+","");}
 private Map<String,Object> capture(Function f,DecompInterface dec,Path folder)throws Exception{
  DecompileResults d=dec.decompileFunction(f,40,monitor);Map<String,Object> row=new LinkedHashMap<>();row.put("function",clean(f.getName()));row.put("completed",d.decompileCompleted());
  if(d.getDecompiledFunction()!=null){String c=d.getDecompiledFunction().getC();String without=c.replaceAll("(?s)/\\*.*?\\*/","").trim();int open=without.indexOf('{');row.put("inferred_signature",open>=0?without.substring(0,open).replaceAll("\\s+"," ").trim():"");List<String>warnings=new ArrayList<>();java.util.regex.Matcher matcher=java.util.regex.Pattern.compile("(?s)/\\*.*?\\*/").matcher(c);while(matcher.find())if(matcher.group().contains("WARNING"))warnings.add(matcher.group());row.put("warnings",warnings);Files.writeString(folder.resolve(clean(f.getName())+".c"),c+"\n");}
  if(d.getHighFunction()!=null){HighFunction high=d.getHighFunction();row.put("decompiled_basic_blocks",high.getBasicBlocks().size());List<Map<String,Object>> types=new ArrayList<>();Iterator<HighSymbol> it=high.getLocalSymbolMap().getSymbols();while(it.hasNext()){HighSymbol s=it.next();Map<String,Object> t=new LinkedHashMap<>();t.put("name",s.getName());t.put("type",s.getDataType().getDisplayName());t.put("bytes",s.getDataType().getLength());types.add(t);}row.put("local_types",types);}
  return row;
 }
 private void prototype(Function f,DataType result,DataType... args)throws Exception{
  f.setCallingConvention(currentProgram.getCompilerSpec().getDefaultCallingConvention().getName());f.setVarArgs(false);f.setReturnType(result,SourceType.USER_DEFINED);List<Parameter> params=new ArrayList<>();for(int i=0;i<args.length;i++)params.add(new ParameterImpl("source_arg_"+i,args[i],currentProgram));f.replaceParameters(Function.FunctionUpdateType.DYNAMIC_STORAGE_ALL_PARAMS,true,SourceType.USER_DEFINED,params.toArray(new Parameter[0]));
 }
 public void run()throws Exception{
  String id=currentProgram.getName();JsonObject manifest=JsonParser.parseString(Files.readString(Paths.get(getScriptArgs()[0]))).getAsJsonObject();Set<String> labels=new HashSet<>();for(JsonElement e:manifest.getAsJsonArray("builds"))labels.add(e.getAsJsonObject().get("label").getAsString());if(!labels.contains(id))throw new IllegalArgumentException("Not a source-study build");
  Set<String> wanted=new HashSet<>();for(JsonElement e:manifest.getAsJsonArray("studied_functions"))wanted.add(e.getAsString());Map<String,Function> functions=new TreeMap<>();for(Function f:currentProgram.getFunctionManager().getFunctions(true))if(!f.isExternal()&&wanted.contains(clean(f.getName())))functions.put(clean(f.getName()),f);
  Path root=Paths.get(getScriptArgs()[1]),folder=root.resolve(id).resolve("baseline");Files.createDirectories(folder);DecompInterface dec;List<Map<String,Object>> baseline=new ArrayList<>();Path saved=root.resolve(id+"-types.json");
  // Preserve the recorded unannotated baseline when repeating the separate type-input control.
  if(Files.exists(saved)){JsonObject old=JsonParser.parseString(Files.readString(saved)).getAsJsonObject();if(old.getAsJsonArray("baseline").size()==wanted.size())baseline=new Gson().fromJson(old.getAsJsonArray("baseline"),List.class);}
  if(baseline.isEmpty()){dec=new DecompInterface();dec.openProgram(currentProgram);for(Function f:functions.values())baseline.add(capture(f,dec,folder));dec.dispose();}
  Map<String,Object> output=new LinkedHashMap<>();output.put("build",id);output.put("baseline",baseline);output.put("expected_functions",wanted.size());
  if(id.equals("CLT_O2")){
   DataTypeManager dtm=currentProgram.getDataTypeManager();int pointerSize=currentProgram.getDefaultPointerSize();DataType integer=IntegerDataType.dataType,u32=UnsignedIntegerDataType.dataType,u8=UnsignedCharDataType.dataType,ptr=new PointerDataType(VoidDataType.dataType,pointerSize,dtm),chars=new PointerDataType(CharDataType.dataType,pointerSize,dtm);
   DataType device=new PointerDataType(new StructureDataType("libusb_device",0),pointerSize,dtm),config=new PointerDataType(new StructureDataType("libusb_config_descriptor",0),pointerSize,dtm);
   StructureDataType version=new StructureDataType("libusb_version",0);for(String n:List.of("major","minor","micro","nano"))version.add(UnsignedShortDataType.dataType,n,null);version.add(chars,"rc",null);version.add(chars,"describe",null);DataType versionType=dtm.addDataType(version,DataTypeConflictHandler.REPLACE_HANDLER);
   prototype(functions.get("libusb_error_name"),chars,integer);prototype(functions.get("libusb_get_version"),new PointerDataType(versionType,pointerSize,dtm));prototype(functions.get("libusb_get_bus_number"),u8,device);prototype(functions.get("libusb_get_device_speed"),integer,device);prototype(functions.get("libusb_has_capability"),integer,u32);prototype(functions.get("libusb_get_max_packet_size"),integer,device,u8);prototype(functions.get("libusb_free_config_descriptor"),VoidDataType.dataType,config);prototype(functions.get("usbi_parse_descriptor"),integer,new PointerDataType(u8,pointerSize,dtm),chars,ptr,integer);
   folder=root.resolve(id).resolve("source_prototypes_supplied");Files.createDirectories(folder);dec=new DecompInterface();dec.openProgram(currentProgram);List<Map<String,Object>> typed=new ArrayList<>();for(Function f:functions.values())typed.add(capture(f,dec,folder));dec.dispose();output.put("source_prototypes_supplied",typed);output.put("type_control_note","Function prototypes and the public libusb_version layout were supplied from official source. This is external type information, not inference recovery; opaque device/configuration layouts remain unspecified.");
  }
  Files.writeString(root.resolve(id+"-types.json"),new GsonBuilder().setPrettyPrinting().create().toJson(output)+"\n");println("SOURCE_STUDY_TYPES "+id+" functions="+baseline.size());
 }
}
