import ghidra.app.script.GhidraScript;
import ghidra.program.model.symbol.Symbol;
import ghidra.program.model.symbol.SymbolIterator;

public class FindSym extends GhidraScript {
    public void run() throws Exception {
        String pat = getScriptArgs().length > 0 ? getScriptArgs()[0] : "ACTIVATION_URL";
        SymbolIterator it = currentProgram.getSymbolTable().getAllSymbols(true);
        while (it.hasNext()) {
            Symbol s = it.next();
            if (s.getName().contains(pat)) println("SYM " + s.getName() + " @ " + s.getAddress());
        }
    }
}
