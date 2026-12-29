// @category Audit
// Export only predefined privacy indicators, never values or full strings.
import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.*;
import ghidra.program.model.symbol.*;
import ghidra.program.model.data.StringDataInstance;
import java.util.*;
import java.nio.file.*;
import com.google.gson.GsonBuilder;

public class PrivacyMarkers extends GhidraScript {
 public void run() throws Exception {
  Set<String> properties = new LinkedHashSet<>(Arrays.asList(
   "IOPlatformSerialNumber", "IOPlatformUUID", "USB Serial Number",
   "SerialNumber", "DeviceName", "ProductType", "ProductVersion",
   "HardwareModel", "HostName", "ComputerName"));
  Set<String> selectors = new LinkedHashSet<>(Arrays.asList(
   "URLWithString:", "requestWithURL:", "initWithURL:", "setURL:",
   "setHTTPBody:", "setHTTPMethod:", "setValue:forHTTPHeaderField:",
   "dataTaskWithRequest:completionHandler:", "dataTaskWithURL:completionHandler:",
   "sendSynchronousRequest:returningResponse:error:",
   "sendAsynchronousRequest:queue:completionHandler:",
   "setAllowsAnyHTTPSCertificate:forHost:", "setAllowsInvalidSSLCertificate:",
   "allowsInvalidSSLCertificate", "validatesSecureCertificate",
   "setValidatesSecureCertificate:", "setValidatesDomainName:",
   "setAllowInvalidCertificates:", "allowInvalidCertificates",
   "credentialForTrust:", "URLSession:didReceiveChallenge:completionHandler:",
   "stringWithContentsOfFile:encoding:error:", "dataWithContentsOfFile:",
   "contentsAtPath:", "writeToFile:atomically:", "objectForKey:"));
  Map<String,List<String>> sensitive = new LinkedHashMap<>();
  sensitive.put("browser_credential_database", Arrays.asList("Login Data","logins.json","key4.db"));
  sensitive.put("browser_cookie_database", Arrays.asList("Cookies.binarycookies","Network/Cookies"));
  sensitive.put("host_keychain_directory", Arrays.asList("Library/Keychains", "login.keychain"));
  sensitive.put("host_ssh_directory", Arrays.asList("/.ssh/"));
  sensitive.put("contacts_database", Arrays.asList("AddressBook-v22.abcddb"));
  sensitive.put("tcc_database", Arrays.asList("com.apple.TCC/TCC.db"));
  Map<String,Integer> propCounts=new TreeMap<>(),selectorCounts=new TreeMap<>(),sensitiveCounts=new TreeMap<>();
  Map<String,Integer> directRefs=new TreeMap<>();
  DataIterator it=currentProgram.getListing().getDefinedData(true);
  while(it.hasNext()) {
   Data d=it.next(); if(!d.hasStringValue())continue;
   StringDataInstance si=StringDataInstance.getStringDataInstance(d);
   if(si==null)continue;
   String s=si.getStringValue(); if(s==null)continue;
   if(properties.contains(s)) {
    propCounts.merge(s,1,Integer::sum);
    int count=0;
    for(Reference r:getReferencesTo(d.getAddress()))
     if(getFunctionContaining(r.getFromAddress())!=null)count++;
    directRefs.merge(s,count,Integer::sum);
   }
   if(selectors.contains(s))selectorCounts.merge(s,1,Integer::sum);
   for(Map.Entry<String,List<String>> e:sensitive.entrySet()) {
    for(String marker:e.getValue())if(s.contains(marker)) {
     sensitiveCounts.merge(e.getKey(),1,Integer::sum);break;
    }
   }
  }
  Map<String,Object> out=new LinkedHashMap<>();
  out.put("program",currentProgram.getName());
  out.put("predefined_property_literals",propCounts);
  out.put("property_direct_function_refs",directRefs);
  out.put("standard_objc_selectors",selectorCounts);
  out.put("sensitive_file_marker_categories",sensitiveCounts);
  out.put("limitations",Arrays.asList("Fixed indicator list only", "No values read from host or connected device", "String presence is not evidence of a property read or external transmission", "Objective-C indirection and dynamically constructed strings may be missed"));
  Path dir=Paths.get(getScriptArgs()[0]);Files.createDirectories(dir);
  Files.writeString(dir.resolve(currentProgram.getName()+"-markers.json"),new GsonBuilder().setPrettyPrinting().create().toJson(out)+"\n");
  println("PRIVACY_MARKERS "+currentProgram.getName());
 }
}
