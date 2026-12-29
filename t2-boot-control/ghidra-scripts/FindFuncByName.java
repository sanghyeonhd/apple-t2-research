// Print functions whose name contains the given substring, with their entry addresses.
import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.FunctionIterator;
import ghidra.program.model.listing.FunctionManager;

public class FindFuncByName extends GhidraScript {
    @Override
    public void run() throws Exception {
        String[] args = getScriptArgs();
        String needle = (args != null && args.length > 0) ? args[0] : "block_invoke_326";
        FunctionManager fm = currentProgram.getFunctionManager();
        FunctionIterator it = fm.getFunctions(true);
        int n = 0;
        while (it.hasNext()) {
            Function f = it.next();
            if (f.getName().contains(needle)) {
                println("MATCH " + f.getEntryPoint() + " " + f.getName());
                n++;
            }
        }
        println("TOTAL " + n);
        println("DONE FindFuncByName");
    }
}
