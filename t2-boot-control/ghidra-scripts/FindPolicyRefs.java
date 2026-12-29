// Ghidra script: locate boot-policy strings in the kernelcache and print
// cross references + the containing function.
// Usage: analyzeHeadless ... -process <program> -noanalysis -postScript FindPolicyRefs.java
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.FunctionManager;
import ghidra.program.model.mem.Memory;
import ghidra.program.model.mem.MemoryBlock;
import ghidra.program.model.symbol.Reference;
import ghidra.program.model.symbol.ReferenceIterator;
import ghidra.program.model.symbol.ReferenceManager;
import java.nio.charset.StandardCharsets;
import java.util.HashSet;
import java.util.Set;

public class FindPolicyRefs extends GhidraScript {
    private static final String[] NEEDLES = {
        "StartupManagerPolicy", "StartupManagerManagedPolicy",
        "AppleSecureBootPolicy", "AppleSecureBootUefiPolicy",
        "AppleSecureBootWindowsPolicy", "AppleSecureBootManagedPolicy",
        "AppleSecureBootWindowsManagedPolicy",
        "efi-boot-args", "efi-boot-device", "BootOrder", "Boot0080"
    };

    @Override
    public void run() throws Exception {
        Memory mem = currentProgram.getMemory();
        ReferenceManager rm = currentProgram.getReferenceManager();
        FunctionManager fm = currentProgram.getFunctionManager();

        for (String needle : NEEDLES) {
            byte[] pat = needle.getBytes(StandardCharsets.US_ASCII);
            Address set = currentProgram.getMinAddress();
            int hits = 0;
            while (set != null) {
                Address found = mem.findBytes(set, pat, null, true, monitor);
                if (found == null) break;
                hits++;
                println("STRING " + needle + " @ " + found);
                Set<String> funcs = new HashSet<>();
                try {
                    ReferenceIterator it = rm.getReferencesTo(found);
                    int n = 0;
                    while (it.hasNext()) {
                        Reference r = it.next();
                        Address from = r.getFromAddress();
                        Function f = fm.getFunctionContaining(from);
                        String fn = (f != null) ? f.getName() + "@" + f.getEntryPoint() : "(no func)";
                        println("   XREF " + from + "  " + r.getReferenceType() + "  " + fn);
                        funcs.add(fn);
                        n++;
                    }
                    if (n == 0) println("   (no xrefs)");
                } catch (Exception e) {
                    println("   xref error: " + e);
                }
                set = found.add(1);
                if (hits > 40) break;
            }
            println("SUMMARY " + needle + " hits=" + hits);
        }
        println("DONE FindPolicyRefs");
    }
}
