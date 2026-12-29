// @category Audit
// A DIVSD memory operand is an eight-byte IEEE-754 value, not executable code.
import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.*;
import ghidra.program.model.symbol.*;
import ghidra.program.model.address.*;
import ghidra.program.model.data.*;
import java.nio.*;
import java.nio.file.*;
import java.util.*;
import com.google.gson.GsonBuilder;

public class FixLibraryConstantTypes extends GhidraScript {
 public void run() throws Exception {
  List<Map<String,Object>> changes=new ArrayList<>();
  for(Symbol sym:currentProgram.getSymbolTable().getAllSymbols(true)) {
   if(!sym.getName().replaceFirst("^_+","").equals("plist_new_date"))continue;
   Function f=getFunctionAt(sym.getAddress());if(f==null)continue;
   for(Instruction in:currentProgram.getListing().getInstructions(f.getBody(),true)) {
    if(!in.getMnemonicString().equalsIgnoreCase("DIVSD"))continue;
    for(Reference ref:in.getReferencesFrom()) {
     Address a=ref.getToAddress();if(!ref.getReferenceType().isRead()||!currentProgram.getMemory().contains(a))continue;
     if(currentProgram.getMemory().getBlock(a).isWrite()||currentProgram.getMemory().getBlock(a).isExecute())continue;
     byte[] bytes=new byte[8];currentProgram.getMemory().getBytes(a,bytes);
     double value=ByteBuffer.wrap(bytes).order(ByteOrder.LITTLE_ENDIAN).getDouble();
     Map<String,Object> x=new LinkedHashMap<>();x.put("function","plist_new_date");x.put("evidence","DIVSD read-only eight-byte memory operand");x.put("value",value);
     Data old=getDataContaining(a);x.put("old_data_type",old==null?"undefined":old.getDataType().getName());
     clearListing(a,a.add(7));createData(a,DoubleDataType.dataType);x.put("new_data_type","double");changes.add(x);
    }
   }
  }
  Path p=Paths.get(getScriptArgs()[0]);Files.writeString(p,new GsonBuilder().setPrettyPrinting().create().toJson(changes)+"\n");println("LIBRARY_CONSTANT_TYPES changes="+changes.size());
 }
}
