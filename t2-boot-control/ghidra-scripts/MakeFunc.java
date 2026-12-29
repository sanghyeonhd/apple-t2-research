import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.FunctionManager;

public class MakeFunc extends GhidraScript {
    public void run() throws Exception {
        FunctionManager fm = currentProgram.getFunctionManager();
        for (String a : getScriptArgs()) {
            Address addr = toAddr(a);
            Function f = fm.getFunctionAt(addr);
            if (f == null) {
                try { disassemble(addr); } catch (Exception e) { println("disasm err " + e); }
                try { f = createFunction(addr, null); } catch (Exception e) { println("create err " + e); }
            }
            println("MAKEFUNC " + a + " -> " + (f == null ? "null" : f.getName() + "@" + f.getEntryPoint()));
        }
    }
}
