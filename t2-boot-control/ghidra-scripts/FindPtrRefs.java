import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.mem.Memory;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.FunctionManager;

public class FindPtrRefs extends GhidraScript {
    public void run() throws Exception {
        Memory mem = currentProgram.getMemory();
        FunctionManager fm = currentProgram.getFunctionManager();
        for (String a : getScriptArgs()) {
            long val = Long.parseUnsignedLong(a, 16);
            byte[] pat = new byte[8];
            for (int i = 0; i < 8; i++) pat[i] = (byte) ((val >>> (8 * i)) & 0xff);
            Address set = currentProgram.getMinAddress();
            int hits = 0;
            while (set != null) {
                Address found = mem.findBytes(set, pat, null, true, monitor);
                if (found == null) break;
                hits++;
                Function f = fm.getFunctionContaining(found);
                println("PTR " + a + " @ " + found + " func " + (f == null ? "?" : f.getName() + "@" + f.getEntryPoint()));
                set = found.add(1);
            }
            println("TOTAL " + hits + " for " + a);
        }
    }
}
