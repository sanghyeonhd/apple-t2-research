// @category Audit
// Defensive review of named public NMSSH connection and file-I/O methods.
// No full C export, authentication methods, remote commands, or device logic.
import ghidra.app.script.GhidraScript;
import ghidra.app.decompiler.*;
import ghidra.program.model.listing.*;
import ghidra.program.model.symbol.*;
import ghidra.program.model.address.*;
import ghidra.program.model.data.StringDataInstance;
import java.util.*;
import java.util.regex.*;
import java.nio.file.*;
import com.google.gson.GsonBuilder;

public class NMSSHPrivacyDetail extends GhidraScript {
 private final List<String> methods=Arrays.asList(
  "URLForHost:","initWithHost:port:andUsername:","initWithHost:andUsername:",
  "connectWithTimeout:","hostIPAddresses","knownHostStatusWithFile:","knownHostStatusInFiles:",
  "userKnownHostsFileName","systemKnownHostsFileName",
  "contentsAtPath:toStream:progress:","readContentsAtPath:toStream:progress:",
  "writeFileAtPath:toFileAtPath:progress:","writeStream:toSFTPHandle:progress:",
  "logger","log:level:flag:");
 private final Set<String> apis=new LinkedHashSet<>(Arrays.asList(
  "CFHostCreateWithName","CFHostStartInfoResolution","CFHostGetAddressing",
  "socket","connect","send","recv","read","write","open","fopen",
  "getaddrinfo","gethostbyname","getenv","getpwuid","getuid",
  "libssh2_session_handshake","libssh2_session_hostkey","libssh2_hostkey_hash",
  "libssh2_knownhost_readfile","libssh2_knownhost_checkp","libssh2_knownhost_check",
  "libssh2_sftp_read","libssh2_sftp_write","libssh2_sftp_open_ex",
  "NSLog","NSLogv","printf","fprintf","syslog"));
 private final Set<String> selectors=new LinkedHashSet<>(Arrays.asList(
  "host","port","username","setHost:","setPort:","setUsername:",
  "URLWithString:","URLForHost:","UTF8String","dataUsingEncoding:",
  "fileURLWithPath:","inputStreamWithFileAtPath:","outputStreamToFileAtPath:append:",
  "dataWithContentsOfFile:","stringWithContentsOfFile:encoding:error:",
  "bytes","length","read:maxLength:","write:maxLength:",
  "session:shouldConnectToHostWithFingerprint:","respondsToSelector:",
  "knownHostStatusWithFile:","knownHostStatusInFiles:","userKnownHostsFileName",
  "delegate","enabled","isEnabled","logBlock","logLevel","lastError",
  "setEnabled:","setLogBlock:","setLogLevel:","loggerQueue"));
 private String stripped(String s){return s.replaceFirst("^_+","");}
 private void addSelector(Data data,Set<String> output){
  if(data==null||!data.hasStringValue())return;
  StringDataInstance si=StringDataInstance.getStringDataInstance(data);
  if(si!=null&&selectors.contains(si.getStringValue()))output.add(si.getStringValue());
 }
 public void run() throws Exception {
  if(!currentProgram.getName().equals("F02"))throw new IllegalArgumentException("F02 only");
  List<Function> selected=new ArrayList<>();
  FunctionIterator it=currentProgram.getFunctionManager().getFunctions(true);
  while(it.hasNext()){
   Function f=it.next();String name=f.getName(true);
   boolean classMatch=name.contains("NMSSHSession")||name.contains("NMSFTP")||name.contains("NMSSHLogger");
   if(!classMatch||f.isThunk()||f.isExternal())continue;
   boolean chosen=false;
   for(String m:methods)if(name.endsWith(m)||name.endsWith(m+"]")){selected.add(f);chosen=true;break;}
   if(!chosen && name.contains("NMSSHLogger") && name.contains("logger]_block_invoke"))selected.add(f);
  }
  DecompInterface dec=new DecompInterface();DecompileOptions opts=new DecompileOptions();
  opts.grabFromProgram(currentProgram);dec.setOptions(opts);dec.toggleCCode(true);dec.toggleSyntaxTree(true);
  boolean opened=dec.openProgram(currentProgram);
  List<Map<String,Object>> rows=new ArrayList<>();
  for(Function f:selected){
   Map<String,Object> row=new LinkedHashMap<>();row.put("public_method",f.getName(true));
   DecompileResults d=dec.decompileFunction(f,20,monitor);
   row.put("completed",d.decompileCompleted());
   if(d.decompileCompleted()&&d.getDecompiledFunction()!=null){
    String c=d.getDecompiledFunction().getC();
    Map<String,Integer> calls=new TreeMap<>();
    for(String api:apis){Matcher m=Pattern.compile("\\b_?"+Pattern.quote(api)+"\\s*\\(").matcher(c);int count=0;while(m.find())count++;if(count>0)calls.put(api,count);}
    row.put("standard_api_calls",calls);
    Set<String> sel=new TreeSet<>();
    InstructionIterator ins=currentProgram.getListing().getInstructions(f.getBody(),true);
    while(ins.hasNext())for(Reference r:ins.next().getReferencesFrom()){
     Address a=r.getToAddress();addSelector(getDataAt(a),sel);
     Data data=getDataAt(a);
     if(data!=null&&data.isPointer()&&data.getValue() instanceof Address)addSelector(getDataAt((Address)data.getValue()),sel);
    }
    row.put("referenced_standard_selectors",sel);
    row.put("c_character_count",c.length());
   }else row.put("failure",d.isTimedOut()?"timeout":"not_completed");
   rows.add(row);
  }
  dec.dispose();
  Map<String,Object> out=new LinkedHashMap<>();out.put("program","F02");out.put("decompiler_opened",opened);
  out.put("reviewed_methods",rows);out.put("scope","Public NMSSH connection, peer-trust and file-I/O API inspection only; no full C export or authentication/activation flow reconstruction");
  Path dir=Paths.get(getScriptArgs()[0]);Files.createDirectories(dir);
  Files.writeString(dir.resolve("NMSSH_METHODS.json"),new GsonBuilder().setPrettyPrinting().create().toJson(out)+"\n");
  println("NMSSH_PRIVACY_METHODS "+rows.size());
 }
}
