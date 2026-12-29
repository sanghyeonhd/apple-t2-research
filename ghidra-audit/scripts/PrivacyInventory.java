// Static host-software privacy inventory. Never executes the imported program.
// @category Audit
import ghidra.app.script.GhidraScript;
import ghidra.app.decompiler.*;
import ghidra.program.model.listing.*;
import ghidra.program.model.symbol.*;
import ghidra.program.model.address.*;
import ghidra.program.model.pcode.*;
import ghidra.program.model.data.StringDataInstance;
import java.util.*;
import java.util.regex.*;
import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.net.URI;
import com.google.gson.GsonBuilder;

public class PrivacyInventory extends GhidraScript {
 private final Map<String,String> apis=new LinkedHashMap<>();
 private final Map<String,Set<Function>> candidates=new LinkedHashMap<>();
 private final Map<String,Set<String>> imports=new LinkedHashMap<>();
 private final Map<String,Integer> callersPerApi=new LinkedHashMap<>();
 private final Set<Function> selected=new LinkedHashSet<>();
 private final Pattern excluded=Pattern.compile("(?i)(activat|bypass|checkra|exploit|payload|ramdisk|bootrom|dfu|pwn|unlock|license|licence|serial|ecid|imei|restore|firmware|aes|rsa|decrypt|encrypt|sign|auth)");
 private void add(String group,String names){for(String n:names.split(" "))apis.put(n,group);}
 private String clean(String n){return n.replaceFirst("^_+","");}
 private void addCaller(String api,Address addr){
  for(Reference ref:getReferencesTo(addr)){
   Function f=getFunctionContaining(ref.getFromAddress());
   if(f!=null&&!f.isExternal()&&!f.isThunk()&&!excluded.matcher(f.getName()).find())
    candidates.computeIfAbsent(api,k->new LinkedHashSet<>()).add(f);
  }
 }
 private String knownName(Function f){
  if(f==null)return null;
  if(f.isThunk()){Function t=f.getThunkedFunction(true);if(t!=null)f=t;}
  String n=clean(f.getName());return apis.containsKey(n)?n:null;
 }
 @Override public void run() throws Exception {
  add("keychain","SecItemCopyMatching SecItemAdd SecItemUpdate SecItemDelete SecKeychainFindGenericPassword SecKeychainFindInternetPassword SecKeychainItemCopyContent");
  add("capture","CGWindowListCreateImage CGDisplayCreateImage CGEventTapCreate AXUIElementCreateApplication AXIsProcessTrustedWithOptions CGPreflightScreenCaptureAccess CGRequestScreenCaptureAccess");
  add("private_data","IORegistryEntryCreateCFProperty IORegistryEntrySearchCFProperty SCDynamicStoreCopyComputerName gethostname NSHomeDirectory");
  add("tls","SSL_set_verify SSL_CTX_set_verify SSL_get_verify_result SSL_set1_host SSL_CTX_set_default_verify_paths X509_verify_cert SecTrustEvaluate SecTrustEvaluateWithError");
  add("web","CFHTTPMessageCreateRequest CFReadStreamCreateForHTTPRequest CFHostCreateWithName curl_easy_init curl_easy_setopt curl_easy_perform curl_easy_cleanup curl_slist_append curl_multi_perform");
  add("sockets","socket connect send sendto recv recvfrom getaddrinfo gethostbyname bind listen accept");
  add("file","open fopen read write unlink chmod stat getenv");
  add("process","system popen posix_spawn execve");
  for(Symbol s:currentProgram.getSymbolTable().getAllSymbols(true)){
   String n=clean(s.getName());
   if(apis.containsKey(n)){
    imports.computeIfAbsent(apis.get(n),k->new TreeSet<>()).add(n);
    addCaller(n,s.getAddress());
   }
  }
  int functions=0,thunks=0;
  FunctionIterator all=currentProgram.getFunctionManager().getFunctions(true);
  while(all.hasNext()){
   Function f=all.next();functions++;
   if(f.isThunk()){thunks++;String n=knownName(f);if(n!=null)addCaller(n,f.getEntryPoint());}
  }
  for(String api:apis.keySet()){
   Set<Function> cs=candidates.getOrDefault(api,Collections.emptySet());
   callersPerApi.put(api,cs.size());
  }
  for(String group:Arrays.asList("keychain","capture","private_data","web","tls","sockets","file","process")){
   int accepted=0;
   for(String api:apis.keySet())if(apis.get(api).equals(group)){
    for(Function f:candidates.getOrDefault(api,Collections.emptySet()))
     if(selected.size()<36&&accepted<10&&selected.add(f))accepted++;
   }
  }
  DecompInterface dec=new DecompInterface();
  DecompileOptions opts=new DecompileOptions();
  opts.grabFromProgram(currentProgram);
  dec.setOptions(opts);dec.toggleCCode(true);dec.toggleSyntaxTree(true);
  dec.setSimplificationStyle("decompile");
  boolean opened=false;
  try { opened=dec.openProgram(currentProgram); } catch (Exception unavailable) { opened=false; }
  List<Map<String,Object>> reviewed=new ArrayList<>();
  int success=0;
  if(opened)for(Function f:selected){
   if(monitor.isCancelled())break;
   DecompileResults d=dec.decompileFunction(f,12,monitor);
   Map<String,Object> item=new LinkedHashMap<>();
   item.put("id",Integer.toUnsignedString(f.getEntryPoint().toString().hashCode(),16));
   item.put("library_named",f.getName().matches("(?i)_?(curl|Curl|BIO_|SSL_|X509_|EVP_|CRYPTO_|OPENSSL_|asn1_|ASN1_|PEM_|libssh|ssh|socket_|usbmux|plist).*"));
   item.put("completed",d.decompileCompleted());
   List<String> reasons=new ArrayList<>();
   for(Map.Entry<String,Set<Function>> e:candidates.entrySet())if(e.getValue().contains(f))reasons.add(e.getKey());
   item.put("selected_api_references",reasons);
   if(d.decompileCompleted()&&d.getDecompiledFunction()!=null){
    success++;
    String c=d.getDecompiledFunction().getC();
    Map<String,Integer> mention=new LinkedHashMap<>();
    for(String n:apis.keySet()){
     Matcher m=Pattern.compile("\\b_?"+Pattern.quote(n)+"\\s*\\(").matcher(c);
     int k=0;while(m.find())k++;
     if(k>0)mention.put(n,k);
    }
    item.put("decompiled_api_calls",mention);
    List<Map<String,Object>> constants=new ArrayList<>();
    HighFunction h=d.getHighFunction();
    if(h!=null){
     Iterator<PcodeOpAST> ops=h.getPcodeOps();
     while(ops.hasNext()){
      PcodeOpAST op=ops.next();
      if(op.getOpcode()!=PcodeOp.CALL||op.getNumInputs()<2)continue;
      Function called=getFunctionAt(op.getInput(0).getAddress());
      String n=knownName(called);
      if(n==null)continue;
      int arg=n.equals("socket")?1:(n.equals("SSL_set_verify")||n.equals("SSL_CTX_set_verify"))?2:-1;
      if(arg>0&&op.getNumInputs()>arg&&op.getInput(arg).isConstant()){
       Map<String,Object> cv=new LinkedHashMap<>();
       cv.put("api",n);cv.put("argument_number",arg);cv.put("literal",op.getInput(arg).getOffset());constants.add(cv);
      }
      if(n.equals("curl_easy_setopt")&&op.getNumInputs()>3&&op.getInput(2).isConstant()){
       long option=op.getInput(2).getOffset();
       if((option==64||option==81)&&op.getInput(3).isConstant()){
        Map<String,Object> cv=new LinkedHashMap<>();cv.put("api",n);cv.put("option_number",option);cv.put("literal",op.getInput(3).getOffset());constants.add(cv);
       }
      }
     }
    }
    item.put("selected_constant_arguments",constants);
   }else item.put("failure",d.isTimedOut()?"timeout":"not_completed");
   reviewed.add(item);
  }
  dec.dispose();
  Map<String,Map<String,Object>> hosts=new TreeMap<>();
  Map<String,Integer> selectors=new TreeMap<>();
  Set<String> watchedSelectors=new LinkedHashSet<>(Arrays.asList(
   "dataTaskWithRequest:completionHandler:","dataTaskWithURL:completionHandler:",
   "sendSynchronousRequest:returningResponse:error:","sendAsynchronousRequest:queue:completionHandler:",
   "setHTTPBody:","setHTTPMethod:","setValue:forHTTPHeaderField:",
   "setAllowsAnyHTTPSCertificate:forHost:","URLSession:didReceiveChallenge:completionHandler:",
   "credentialForTrust:","dataWithContentsOfFile:","stringWithContentsOfFile:encoding:error:",
   "attributesOfItemAtPath:error:","writeToFile:atomically:","valueForHTTPHeaderField:",
   "setAllowsInvalidSSLCertificate:","shouldTrustHost:"));
  DataIterator di=currentProgram.getListing().getDefinedData(true);
  int strings=0;
  while(di.hasNext()){
   Data data=di.next();if(monitor.isCancelled())break;
   if(!data.hasStringValue())continue;
   StringDataInstance str=StringDataInstance.getStringDataInstance(data);
   if(str==null)continue;
   String val=str.getStringValue();if(val==null)continue;strings++;
   if(watchedSelectors.contains(val))selectors.merge(val,1,Integer::sum);
   Matcher um=Pattern.compile("(?i)https?://[A-Za-z0-9._-]+(?::[0-9]+)?").matcher(val);
   while(um.find()){
    try{
     URI uri=new URI(um.group());String host=uri.getHost();
     if(host==null)continue;
     String key=uri.getScheme().toLowerCase()+"://"+host.toLowerCase();
     Map<String,Object> hi=hosts.computeIfAbsent(key,k->{Map<String,Object>x=new LinkedHashMap<>();x.put("scheme",uri.getScheme());x.put("host",host);x.put("occurrences",0);x.put("direct_code_refs",0);return x;});
     hi.put("occurrences",(int)hi.get("occurrences")+1);
     int code=0;for(Reference ref:getReferencesTo(data.getAddress()))if(getFunctionContaining(ref.getFromAddress())!=null)code++;
     hi.put("direct_code_refs",(int)hi.get("direct_code_refs")+code);
    }catch(Exception ignored){}
   }
  }
  Map<String,Object> out=new LinkedHashMap<>();
  out.put("program",currentProgram.getName());out.put("format",currentProgram.getExecutableFormat());
  out.put("language",currentProgram.getLanguageID().toString());out.put("functions",functions);out.put("thunks",thunks);
  out.put("matched_standard_apis",imports);out.put("eligible_callers_per_api",callersPerApi);
  out.put("decompiler_opened",opened);out.put("decompiled_success",success);out.put("reviewed_function_count",reviewed.size());out.put("reviewed_functions",reviewed);
  out.put("defined_strings",strings);out.put("standard_objc_selectors",selectors);out.put("url_host_literals",hosts.values());
  out.put("limitations",Arrays.asList("Target code not executed","No full C export","Authentication and device-security routines excluded by name filter","Indirect calls and runtime construction may be missed","Presence of source and sink does not establish actual data transfer","Library code may be unused"));
  Path dir=Paths.get(getScriptArgs()[0]);Files.createDirectories(dir);
  Files.writeString(dir.resolve(currentProgram.getName()+".json"),new GsonBuilder().setPrettyPrinting().create().toJson(out)+"\n",StandardCharsets.UTF_8);
  println("PRIVACY_RESULT "+currentProgram.getName()+" functions="+functions+" reviewed="+reviewed.size()+" decompiled="+success);
 }
}
