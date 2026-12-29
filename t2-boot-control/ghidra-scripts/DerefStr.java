// Follow one pointer level and try to read (a) C string, (b) CFString-like flags+cstr ptr.
import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.mem.Memory;

public class DerefStr extends GhidraScript {
    @Override
    public void run() throws Exception {
        Memory mem = currentProgram.getMemory();
        for (String a : getScriptArgs()) {
            Address addr = toAddr(a);
            long p = mem.getLong(addr);
            println(a + " -> 0x" + Long.toHexString(p));
            Address pa = toAddr(p);
            if (pa == null) continue;
            // dump first 8 qwords
            StringBuilder hx = new StringBuilder();
            for (int i = 0; i < 0x30; i++) hx.append(String.format("%02x", mem.getByte(pa.add(i)) & 0xff));
            println("   bytes: " + hx);
            try {
                StringBuilder sb = new StringBuilder();
                for (int i = 0; i < 200; i++) { byte b = mem.getByte(pa.add(i)); if (b == 0) break; sb.append((char) b); }
                println("   cstr: [" + sb + "]");
            } catch (Exception e) {}
            // CFString: isa at 0, flags at 8, cstring ptr at 0x10 (or 0x18)
            try {
                long flags = mem.getLong(pa.add(8));
                long cp = mem.getLong(pa.add(0x10));
                println("   flags=" + Long.toHexString(flags) + " ptr16=0x" + Long.toHexString(cp));
                if (cp != 0) {
                    Address ca = toAddr(cp);
                    StringBuilder sb2 = new StringBuilder();
                    for (int i = 0; i < 200; i++) { byte b = mem.getByte(ca.add(i)); if (b == 0) break; sb2.append((char) b); }
                    println("   cfstr: [" + sb2 + "]");
                }
            } catch (Exception e) {}
        }
        println("DONE DerefStr");
    }
}
