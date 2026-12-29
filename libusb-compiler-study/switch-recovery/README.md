# Official-source switch recovery follow-up

Only the `CLT_O0` and `XCODE_O0` libraries from this study are allowed. `switch-evidence.json` contains their hashes, the verified table layout and the source case mapping. No installed application, earlier recovery tool or device is used.

The byte-reading preparation and final validation are repeatable without altering the captured analysis project:

```sh
cd /Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study
python3 prepare_switch_recovery.py
python3 validate_switch_recovery.py
python3 assemble_results.py
```

`prepare_switch_recovery.py` verifies the inputs against `build-manifest.json`, copies them into this directory, checks the exact guard and table-address instructions, reads all 100 signed relative offsets, and compares the destination strings with the official source. It refuses unexpected byte layouts. It never loads the library.

The recorded Ghidra run used the command below. For a fresh reproduction, use NEW project and result directories in the corresponding arguments; do not process the annotated project as if it were an untouched baseline. Create those directories before running. The validator uses the captured `results/` directory by default.

```sh
JAVA_HOME=/Users/deniallee/Library/Java/JavaVirtualMachines/openjdk-25/Contents/Home \
/Users/deniallee/Applications/ghidra_12.2_PUBLIC/support/analyzeHeadless \
  /Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/switch-recovery/project \
  SwitchRecovery \
  -import /Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/switch-recovery/inputs \
  -recursive -analysisTimeoutPerFile 90 \
  -scriptPath /Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/scripts \
  -postScript RecoverOfficialSwitch.java \
    /Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/switch-recovery/switch-evidence.json \
    /Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/switch-recovery/results \
    /Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/build-manifest.json
```

`RecoverOfficialSwitch.java` captures the baseline, tests a larger entry limit, annotates the table/flow/body, supplies byte-verified unique destinations as an explicit switch override, rechecks eight representative functions, and finally captures a separate source-prototype control. Each stage has independent C output and JSON metadata. The input SHA-256 is enforced before analysis annotations.

The override restores the actual switch but retains Ghidra's `Switch is manually overridden` notice. This is intended provenance, not a failed reconstruction. The notice remains in all output C and JSON. The original baseline failures are also preserved.

`validate_switch_recovery.py` checks all 200 table entries across the two builds, 14 source cases per build, the displayed C, all recovered index/destination pairs, normalized CFG node/edge sets against compiler IR, and 16 rechecked declarations. It writes `validation.json`, `table-source-check.csv`, `type-revalidation.csv`, and the separate `../results/function-observations-recovered.csv`. The validation does not assert that every source qualifier is recoverable, or that warning-free decompilation proves runtime equivalence.

Installed Ghidra reference used to interpret the original message: `Ghidra/Features/Decompiler/src/decompile/cpp/jumptable.cc`, `JumpTable::recoverAddresses`, emits `Too many branches` when model recovery returns no model. `architecture.cc` sets the default maximum table size to 1024. Increasing the limit to 4096 did not repair either fixture.
