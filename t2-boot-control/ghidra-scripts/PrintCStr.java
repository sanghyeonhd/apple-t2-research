// Print C strings at given addresses: -postScript PrintCStr.java <addr> [<addr> ...]
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.mem.Memory;

public class PrintCStr extends GhidraScript {
    @Override
    public void run() throws Exception {
        Memory mem = currentProgram.getMemory();
        for (String a : getScriptArgs()) {
            Address addr = toAddr(a);
            StringBuilder sb = new StringBuilder();
            try {
                for (int i = 0; i < 300; i++) {
                    byte b = mem.getByte(addr.add(i));
                    if (b == 0) break;
                    sb.append((char) b);
                }
            } catch (Exception e) { sb.append("<err " + e + ">"); }
            println(a + " = [" + sb.toString().replace("\n", "\\n") + "]");
        }
        println("DONE PrintCStr");
    }
}
