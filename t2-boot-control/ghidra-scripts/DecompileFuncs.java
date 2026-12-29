// Ghidra script: decompile a list of addresses (given via -postScript args or default list).
import ghidra.app.decompiler.DecompInterface;
import ghidra.app.decompiler.DecompileResults;
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.FunctionManager;

public class DecompileFuncs extends GhidraScript {
    private static final String[] DEFAULTS = {
        "fffffff00664f41c", "fffffff006652700", "fffffff00664dbe8",
        "fffffff006792d48", "fffffff0066530cc"
    };

    @Override
    public void run() throws Exception {
        String[] args = getScriptArgs();
        String[] addrs = (args != null && args.length > 0) ? args : DEFAULTS;

        DecompInterface di = new DecompInterface();
        di.toggleCCode(true);
        di.toggleSyntaxTree(true);
        di.openProgram(currentProgram);

        FunctionManager fm = currentProgram.getFunctionManager();
        for (String a : addrs) {
            Address addr = toAddr(a);
            Function f = fm.getFunctionAt(addr);
            if (f == null) { println("NOFUNC " + a); continue; }
            println("===== FUNC " + f.getName() + " @ " + f.getEntryPoint() + " =====");
            DecompileResults res = di.decompileFunction(f, 120, monitor);
            if (res == null || !res.decompileCompleted()) {
                println("DECOMP_FAILED " + a + " " + (res == null ? "" : res.getErrorMessage()));
                continue;
            }
            println(res.getDecompiledFunction().getC());
            println("===== END " + a + " =====");
        }
        di.dispose();
        println("DONE DecompileFuncs");
    }
}
