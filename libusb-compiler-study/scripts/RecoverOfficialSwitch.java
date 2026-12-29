// @category SourceCompilerStudy
// Restricted to the two SHA-256-verified, locally compiled libusb O0 study fixtures.
import ghidra.app.script.GhidraScript;
import ghidra.app.decompiler.*;
import ghidra.program.model.address.*;
import ghidra.program.model.listing.*;
import ghidra.program.model.symbol.*;
import ghidra.program.model.data.*;
import ghidra.program.model.pcode.*;
import java.nio.file.*;
import java.security.MessageDigest;
import java.util.*;
import com.google.gson.*;

public class RecoverOfficialSwitch extends GhidraScript {
    private Path output;
    private final Gson gson = new GsonBuilder().setPrettyPrinting().create();

    private Map<String,Object> capture(Function f, String stage, int limit) throws Exception {
        DecompileOptions options = new DecompileOptions();
        if (limit > 0) options.setMaxJumpTableEntries(limit);
        DecompInterface dec = new DecompInterface();
        dec.setOptions(options);
        dec.openProgram(currentProgram);
        DecompileResults result = dec.decompileFunction(f, 40, monitor);
        Map<String,Object> row = new LinkedHashMap<>();
        row.put("stage", stage);
        row.put("function", f.getName());
        row.put("completed", result.decompileCompleted());
        row.put("max_jump_table_entries", options.getMaxJumpTableEntries());
        row.put("listing_function_body", f.getBody().toString());
        if (!result.decompileCompleted()) row.put("error", result.getErrorMessage());
        if (result.getDecompiledFunction() != null) {
            String c = result.getDecompiledFunction().getC();
            Path folder = output.resolve(stage);
            Files.createDirectories(folder);
            Files.writeString(folder.resolve(f.getName().replaceFirst("^_+", "") + ".c"), c + "\n");
            String clean = c.replaceAll("(?s)/\\*.*?\\*/", "").trim();
            row.put("signature", clean.substring(0, clean.indexOf('{')).replaceAll("\\s+", " ").trim());
            List<String> warnings = new ArrayList<>();
            var matcher = java.util.regex.Pattern.compile("(?s)/\\*.*?\\*/").matcher(c);
            while (matcher.find()) if (matcher.group().contains("WARNING")) warnings.add(matcher.group());
            row.put("warnings", warnings);
            row.put("switch_present", c.contains("switch(" ) || c.contains("switch ("));
        }
        HighFunction high = result.getHighFunction();
        if (high != null) {
            List<Map<String,Object>> blocks = new ArrayList<>();
            int edges = 0;
            for (PcodeBlockBasic block : high.getBasicBlocks()) {
                List<Integer> targets = new ArrayList<>();
                for (int i=0; i<block.getOutSize(); i++) targets.add(block.getOut(i).getIndex());
                edges += targets.size();
                blocks.add(Map.of("index", block.getIndex(), "start", block.getStart().toString(),
                                  "stop", block.getStop().toString(), "successors", targets));
            }
            row.put("basic_blocks", blocks.size()); row.put("edges", edges); row.put("cfg", blocks);
            List<Map<String,Object>> tables = new ArrayList<>();
            for (JumpTable table : high.getJumpTables()) {
                List<String> cases = new ArrayList<>();
                for (Address address : table.getCases()) cases.add(address.toString());
                tables.add(Map.of("branch", table.getSwitchAddress().toString(), "destinations", cases,
                                  "labels", Arrays.asList(table.getLabelValues())));
            }
            row.put("jump_tables", tables);
            List<Map<String,Object>> types = new ArrayList<>();
            Iterator<HighSymbol> iterator = high.getLocalSymbolMap().getSymbols();
            while (iterator.hasNext()) {
                HighSymbol s = iterator.next();
                types.add(Map.of("name", s.getName(), "type", s.getDataType().getDisplayName(),
                                 "bytes", s.getDataType().getLength()));
            }
            row.put("local_types", types);
        }
        dec.dispose();
        println(stage + " " + f.getName() + " blocks=" + row.get("basic_blocks") + " warnings=" + row.get("warnings"));
        return row;
    }

    @Override public void run() throws Exception {
        JsonObject evidence = JsonParser.parseString(Files.readString(Paths.get(getScriptArgs()[0]))).getAsJsonObject();
        JsonObject build = null;
        for (JsonElement item : evidence.getAsJsonArray("builds"))
            if (item.getAsJsonObject().get("label").getAsString().equals(currentProgram.getName())) build = item.getAsJsonObject();
        if (build == null) throw new IllegalArgumentException("Not an allowed official-source study fixture");
        String actual = HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(
            Files.readAllBytes(Paths.get(currentProgram.getExecutablePath()))));
        if (!actual.equals(build.get("sha256").getAsString())) throw new IllegalArgumentException("Input hash mismatch");
        output = Paths.get(getScriptArgs()[1]).resolve(currentProgram.getName()); Files.createDirectories(output);
        Address entry=toAddr(build.get("entry").getAsLong()), end=toAddr(build.get("code_end").getAsLong());
        Address branch=toAddr(build.get("branch").getAsLong()), base=toAddr(build.get("table").getAsLong());
        Function f = getFunctionAt(entry);
        if (f == null || !f.getName().equals("_libusb_error_name")) throw new IllegalStateException("Unexpected function");
        Map<String,Object> out = new LinkedHashMap<>();
        out.put("build", currentProgram.getName()); out.put("input_sha256", actual);
        List<Map<String,Object>> stages = new ArrayList<>();
        stages.add(capture(f, "baseline", 0));
        stages.add(capture(f, "limit_4096_only", 4096));
        Files.writeString(output.resolve("recovery.json"), gson.toJson(Map.of("build",currentProgram.getName(),"stages",stages)));

        // Supply only byte-verified table geometry and destinations; no source prototype yet.
        clearListing(base, base.add(399));
        createData(base, new ArrayDataType(IntegerDataType.dataType,100,4));
        LinkedHashSet<Address> unique = new LinkedHashSet<>();
        for (JsonElement item : build.getAsJsonArray("entries")) {
            JsonObject row = item.getAsJsonObject();
            Address slot=toAddr(row.get("entry_address").getAsLong()), target=toAddr(row.get("target").getAsLong());
            if (getInt(slot) != row.get("relative_offset").getAsInt()) throw new IllegalStateException("Table byte mismatch");
            unique.add(target);
            currentProgram.getReferenceManager().addMemoryReference(slot,target,RefType.DATA,SourceType.USER_DEFINED,0);
        }
        for (Address target : unique) {
            disassemble(target);
            currentProgram.getReferenceManager().addMemoryReference(branch,target,RefType.COMPUTED_JUMP,SourceType.USER_DEFINED,0);
        }
        f.setBody(new AddressSet(entry,end));
        stages.add(capture(f, "table_body_and_flow_refs", 0));
        Files.writeString(output.resolve("recovery.json"), gson.toJson(Map.of("build",currentProgram.getName(),"stages",stages)));

        // Explicitly bounded destinations are an analyst annotation, not an automatic recovery claim.
        new JumpTable(branch, new ArrayList<Address>(unique), true, 0).writeOverride(f);
        stages.add(capture(f, "verified_switch_override", 0));
        List<Map<String,Object>> rechecked = new ArrayList<>();
        JsonObject manifest = JsonParser.parseString(Files.readString(Paths.get(getScriptArgs()[2]))).getAsJsonObject();
        Set<String> wanted = new HashSet<>();
        for (JsonElement item : manifest.getAsJsonArray("studied_functions")) wanted.add(item.getAsString());
        for (Function other : currentProgram.getFunctionManager().getFunctions(true))
            if (!other.isExternal() && wanted.contains(other.getName().replaceFirst("^_+", "")))
                rechecked.add(capture(other,"revalidated_without_source_types",0));

        // Separate control: only the actual source function prototype is supplied.
        f.setCallingConvention(currentProgram.getCompilerSpec().getDefaultCallingConvention().getName());
        f.setVarArgs(false);
        f.setReturnType(new PointerDataType(CharDataType.dataType,currentProgram.getDefaultPointerSize(),currentProgram.getDataTypeManager()),SourceType.USER_DEFINED);
        f.replaceParameters(Function.FunctionUpdateType.DYNAMIC_STORAGE_ALL_PARAMS,true,SourceType.USER_DEFINED,
            new ParameterImpl("error_code",IntegerDataType.dataType,currentProgram));
        stages.add(capture(f,"source_prototype_control",0));
        out.put("stages",stages); out.put("rechecked_functions",rechecked);
        out.put("notes",List.of("No input bytes changed. Only a fresh analysis database was annotated.",
            "Switch destinations came from verified int32 table entries, not source return-value patching.",
            "The source prototype control is supplied knowledge; const is not represented by this control."));
        Files.writeString(output.resolve("recovery.json"),gson.toJson(out)+"\n");
    }
}
