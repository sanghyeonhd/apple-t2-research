// @category Audit
// Byte fingerprints only for metadata-whitelisted general library routines.
import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.*;
import ghidra.program.model.lang.*;
import ghidra.program.model.address.*;
import ghidra.program.model.symbol.*;
import java.util.*;
import java.nio.file.*;
import java.security.MessageDigest;
import com.google.gson.*;

public class LibraryCodeSignatures extends GhidraScript {
 private String sha(byte[] b) throws Exception {return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(b));}
 public void run() throws Exception {
  Set<String> allowedPrograms=Set.of("D13","MAIN","F02","U03","U05","U06","U07","F03");
  if(!allowedPrograms.contains(currentProgram.getName()))return;
  JsonObject meta=JsonParser.parseString(Files.readString(Paths.get(getScriptArgs()[0]))).getAsJsonObject().getAsJsonObject(currentProgram.getName());
  List<Map<String,Object>> rows=new ArrayList<>();
  for(JsonElement e:meta.getAsJsonArray("symbols")) {
   JsonObject x=e.getAsJsonObject();Address start=toAddr(x.get("address").getAsLong());Function f=getFunctionAt(start);
   if(f==null||f.isExternal()||f.isThunk())continue;
   InstructionIterator it=currentProgram.getListing().getInstructions(f.getBody(),true);
   List<Byte> code=new ArrayList<>(),mask=new ArrayList<>();List<String> mn=new ArrayList<>();
   Address next=start;boolean contiguous=true;int maskedOperands=0;
   while(it.hasNext()) {
    Instruction ins=it.next();if(!ins.getAddress().equals(next)){contiguous=false;break;}
    byte[] b=ins.getBytes(),m=new byte[b.length];Arrays.fill(m,(byte)255);
    for(int i=0;i<ins.getNumOperands();i++) {
     boolean addressOperand=false;Address a=ins.getAddress(i);
     if(a!=null&&!f.getBody().contains(a))addressOperand=true;
     String repr=ins.getDefaultOperandRepresentation(i).toLowerCase();
     if(repr.contains("rip"))addressOperand=true;
     for(Reference ref:ins.getReferencesFrom())if(ref.getOperandIndex()==i&&!f.getBody().contains(ref.getToAddress()))addressOperand=true;
     if(addressOperand) {
      Mask om=ins.getPrototype().getOperandValueMask(i);
      if(om!=null){byte[] bits=om.getBytes();for(int j=0;j<Math.min(m.length,bits.length);j++)m[j]&=(byte)~bits[j];maskedOperands++;}
     }
    }
    for(int i=0;i<b.length;i++){code.add(b[i]);mask.add(m[i]);}
    mn.add(ins.getMnemonicString());next=ins.getMaxAddress().next();
   }
   byte[] bytes=new byte[code.size()],masks=new byte[code.size()],masked=new byte[code.size()];int fixedBits=0;
   for(int i=0;i<bytes.length;i++){bytes[i]=code.get(i);masks[i]=mask.get(i);masked[i]=(byte)(bytes[i]&masks[i]);fixedBits+=Integer.bitCount(masks[i]&255);}
   Map<String,Object> row=new LinkedHashMap<>();row.put("name",x.get("name").getAsString());row.put("entry",start.getOffset());
   row.put("contiguous_instructions",contiguous);row.put("instruction_count",mn.size());row.put("byte_length",bytes.length);row.put("fixed_bits",fixedBits);row.put("masked_operand_count",maskedOperands);
   row.put("raw_sha256",sha(bytes));row.put("masked_sha256",sha(masked));row.put("code_hex",HexFormat.of().formatHex(bytes));row.put("mask_hex",HexFormat.of().formatHex(masks));
   row.put("mnemonic_sha256",sha(String.join(" ",mn).getBytes()));rows.add(row);
  }
  Path dir=Paths.get(getScriptArgs()[1]);Files.createDirectories(dir);
  Files.writeString(dir.resolve(currentProgram.getName()+"-signatures.json"),new GsonBuilder().setPrettyPrinting().create().toJson(rows)+"\n");
  println("LIBRARY_SIGNATURES "+currentProgram.getName()+" functions="+rows.size());
 }
}
