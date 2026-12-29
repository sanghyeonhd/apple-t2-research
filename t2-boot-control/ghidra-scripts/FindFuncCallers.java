// Print callers/referrers of given function addresses.
// Usage: -postScript FindFuncCallers.java fffffff0066510b8 ...
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.FunctionManager;
import ghidra.program.model.symbol.Reference;
import ghidra.program.model.symbol.ReferenceIterator;
import ghidra.program.model.symbol.ReferenceManager;

public class FindFuncCallers extends GhidraScript {
    @Override
    public void run() throws Exception {
        String[] args = getScriptArgs();
        if (args == null || args.length == 0) { println("no args"); return; }
        ReferenceManager rm = currentProgram.getReferenceManager();
        FunctionManager fm = currentProgram.getFunctionManager();

        for (String a : args) {
            Address addr = toAddr(a);
            Function f = fm.getFunctionAt(addr);
            println("=== CALLERS OF " + a + " " + (f != null ? f.getName() : "(nofunc)"));
            ReferenceIterator it = rm.getReferencesTo(addr);
            int n = 0;
            while (it.hasNext()) {
                Reference r = it.next();
                Address from = r.getFromAddress();
                Function cf = fm.getFunctionContaining(from);
                println("   " + r.getReferenceType() + " from " + from + "  " +
                        (cf != null ? cf.getName() + "@" + cf.getEntryPoint() : "(nofunc)"));
                n++;
            }
            println("   total " + n);
        }
        println("DONE FindFuncCallers");
    }
}
