import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.FunctionManager;
import ghidra.program.model.mem.Memory;
import ghidra.program.model.symbol.Reference;
import ghidra.program.model.symbol.ReferenceIterator;
import ghidra.program.model.symbol.ReferenceManager;
import java.nio.charset.StandardCharsets;

public class FindUTF16Refs extends GhidraScript {
    public void run() throws Exception {
        String[] args = getScriptArgs();
        Memory mem = currentProgram.getMemory();
        ReferenceManager rm = currentProgram.getReferenceManager();
        FunctionManager fm = currentProgram.getFunctionManager();
        for (String needle : args) {
            byte[] ascii = needle.getBytes(StandardCharsets.US_ASCII);
            byte[] pat = new byte[ascii.length * 2];
            for (int i = 0; i < ascii.length; i++) { pat[i*2] = ascii[i]; pat[i*2+1] = 0; }
            Address set = currentProgram.getMinAddress();
            int hits = 0;
            while (set != null) {
                Address found = mem.findBytes(set, pat, null, true, monitor);
                if (found == null) break;
                hits++;
                println("WSTRING [" + needle + "] @ " + found);
                ReferenceIterator it = rm.getReferencesTo(found);
                int n = 0;
                while (it.hasNext()) {
                    Reference r = it.next();
                    Address from = r.getFromAddress();
                    Function f = fm.getFunctionContaining(from);
                    println("   XREF " + from + "  " + r.getReferenceType() + "  " + (f!=null?f.getName()+"@"+f.getEntryPoint():"(no func)"));
                    n++;
                }
                if (n == 0) println("   (no xrefs)");
                set = found.add(1);
                if (hits > 20) break;
            }
            println("SUMMARY [" + needle + "] hits=" + hits);
        }
        println("DONE FindUTF16Refs");
    }
}
