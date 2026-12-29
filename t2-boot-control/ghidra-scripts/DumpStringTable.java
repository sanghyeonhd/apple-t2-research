// Dump a pointer table of C strings: -postScript DumpStringTable.java fffffff006f1da90 18
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.mem.Memory;

public class DumpStringTable extends GhidraScript {
    @Override
    public void run() throws Exception {
        String[] a = getScriptArgs();
        Address base = toAddr(a[0]);
        int n = Integer.parseInt(a[1]);
        Memory mem = currentProgram.getMemory();
        for (int i = 0; i < n; i++) {
            long p = mem.getLong(base.add(i * 8L));
            Address s = toAddr(p);
            StringBuilder sb = new StringBuilder();
            for (int j = 0; j < 200; j++) {
                byte b = mem.getByte(s.add(j));
                if (b == 0) break;
                sb.append((char) b);
            }
            println(i + " " + Long.toHexString(p) + "  " + sb.toString());
        }
        println("DONE DumpStringTable");
    }
}
