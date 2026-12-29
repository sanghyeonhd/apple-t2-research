// Print the disassembly of a function: -postScript DumpAsm.java <func addr>
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.FunctionManager;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.InstructionIterator;
import ghidra.program.model.listing.Listing;

public class DumpAsm extends GhidraScript {
    @Override
    public void run() throws Exception {
        String[] args = getScriptArgs();
        Address addr = toAddr(args[0]);
        FunctionManager fm = currentProgram.getFunctionManager();
        Function f = fm.getFunctionAt(addr);
        if (f == null) { println("no func at " + addr); return; }
        println("FUNC " + f.getName() + " " + f.getEntryPoint() + " .. " + f.getBody().getMaxAddress());
        Listing listing = currentProgram.getListing();
        InstructionIterator it = listing.getInstructions(f.getBody(), true);
        while (it.hasNext()) {
            Instruction ins = it.next();
            println(ins.getAddress() + "  " + ins.toString());
        }
        println("DONE DumpAsm");
    }
}
