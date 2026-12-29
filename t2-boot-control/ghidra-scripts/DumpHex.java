import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.mem.Memory;

public class DumpHex extends GhidraScript {
    public void run() throws Exception {
        Memory mem = currentProgram.getMemory();
        Address a = toAddr(getScriptArgs()[0]);
        int n = getScriptArgs().length>1? Integer.parseInt(getScriptArgs()[1]) : 64;
        StringBuilder sb = new StringBuilder();
        for (int i=0;i<n;i++) { try { sb.append(String.format("%02x ", mem.getByte(a.add(i)) & 0xff)); } catch(Exception e) { break; } }
        println("HEX " + a + ": " + sb);
    }
}
