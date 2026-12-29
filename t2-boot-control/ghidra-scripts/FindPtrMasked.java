import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.mem.Memory;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.FunctionManager;

public class FindPtrMasked extends GhidraScript {
    public void run() throws Exception {
        Memory mem = currentProgram.getMemory();
        FunctionManager fm = currentProgram.getFunctionManager();
        long tgt = Long.parseUnsignedLong(getScriptArgs()[0], 16);
        long mask = 0xFFFFFFFFFL;
        Address a = currentProgram.getMinAddress();
        int n = 0;
        while (a != null) {
            try {
                long v = mem.getLong(a);
                if ((v & mask) == (tgt & mask)) {
                    Function f = fm.getFunctionContaining(a);
                    println("HIT " + a + " v=" + Long.toHexString(v) + " func " + (f == null ? "?" : f.getName() + "@" + f.getEntryPoint()));
                    n++;
                }
            } catch (Exception e) {}
            a = a.add(8);
            if (a == null) break;
        }
        println("TOTALMASKED " + n);
    }
}
