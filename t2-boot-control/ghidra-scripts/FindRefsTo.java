import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.symbol.*;
import ghidra.program.model.listing.*;

public class FindRefsTo extends GhidraScript {
    public void run() throws Exception {
        for (String a : getScriptArgs()) {
            Address addr = toAddr(a);
            println("REFS TO " + addr);
            ReferenceIterator it = currentProgram.getReferenceManager().getReferencesTo(addr);
            int n = 0;
            while (it.hasNext()) {
                Reference r = it.next();
                Address from = r.getFromAddress();
                Function f = currentProgram.getFunctionManager().getFunctionContaining(from);
                println("  from " + from + " type " + r.getReferenceType() + " func " + (f == null ? "?" : f.getName() + "@" + f.getEntryPoint()));
                n++;
            }
            println("  total " + n);
        }
    }
}
