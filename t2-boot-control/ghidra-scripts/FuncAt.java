import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.FunctionManager;

public class FuncAt extends GhidraScript {
    public void run() throws Exception {
        FunctionManager fm = currentProgram.getFunctionManager();
        for (String a : getScriptArgs()) {
            Address addr = toAddr(a);
            Function f = fm.getFunctionContaining(addr);
            if (f == null) println("NOFUNC " + a);
            else println("FUNC " + a + " in " + f.getName() + " @" + f.getEntryPoint() + " size=" + f.getBody().getNumAddresses());
        }
    }
}
