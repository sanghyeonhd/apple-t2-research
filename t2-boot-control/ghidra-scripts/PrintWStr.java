import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.mem.Memory;

public class PrintWStr extends GhidraScript {
    public void run() throws Exception {
        Memory mem = currentProgram.getMemory();
        for (String a : getScriptArgs()) {
            Address addr = toAddr(a);
            StringBuilder sb = new StringBuilder();
            try {
                for (int i = 0; i < 300; i++) {
                    byte b0 = mem.getByte(addr.add(i*2));
                    byte b1 = mem.getByte(addr.add(i*2+1));
                    if (b0 == 0 && b1 == 0) break;
                    sb.append((char)((b1 & 0xff) << 8 | (b0 & 0xff)));
                }
            } catch (Exception e) { sb.append("<err>"); }
            println("WSTR " + a + " = [" + sb.toString().replace("\n","\\n") + "]");
        }
    }
}
