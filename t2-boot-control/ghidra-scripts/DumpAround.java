import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.*;

public class DumpAround extends GhidraScript {
    public void run() throws Exception {
        String[] a = getScriptArgs();
        Address addr = toAddr(a[0]);
        int n = a.length > 1 ? Integer.parseInt(a[1]) : 60;
        Listing listing = currentProgram.getListing();
        Instruction ins = listing.getInstructionContaining(addr);
        if (ins == null) ins = listing.getInstructionAt(addr);
        if (ins == null) { println("no instruction at " + addr); return; }
        // back up a bit
        for (int i=0;i<8;i++) { Instruction p=ins.getPrevious(); if(p!=null) ins=p; }
        for (int i=0;i<n && ins!=null;i++) { println(ins.getAddress()+"  "+ins.toString()); ins=ins.getNext(); }
    }
}
