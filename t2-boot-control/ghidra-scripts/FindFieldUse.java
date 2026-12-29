// Scan all instructions for memory references with the given small displacements
// (candidates: policy struct field offsets 0x22f, 0x230, 0x261 ...).
// Usage: -postScript FindFieldUse.java 0x22f 0x230 0x261
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.FunctionManager;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.Listing;

public class FindFieldUse extends GhidraScript {
    @Override
    public void run() throws Exception {
        String[] args = getScriptArgs();
        String[] wanted = (args != null && args.length > 0) ? args : new String[] {"0x22f", "0x230", "0x261"};
        Listing listing = currentProgram.getListing();
        FunctionManager fm = currentProgram.getFunctionManager();

        int count = 0;
        long scanned = 0;
        ghidra.program.model.listing.InstructionIterator it = listing.getInstructions(currentProgram.getMinAddress(), true);
        while (it.hasNext()) {
            Instruction ins = it.next();
            scanned++;
            String s = ins.toString();
            for (String w : wanted) {
                if (s.contains(w)) {
                    Function f = fm.getFunctionContaining(ins.getAddress());
                    println("HIT " + w + " @ " + ins.getAddress() + " :: " + s + "  in " +
                            (f != null ? f.getName() + "@" + f.getEntryPoint() : "(nofunc)"));
                    count++;
                    break;
                }
            }
            if ((scanned % 1000000) == 0) {
                println("progress scanned=" + scanned + " hits=" + count);
            }
        }
        println("SCANNED " + scanned + " HITS " + count);
        println("DONE FindFieldUse");
    }
}
