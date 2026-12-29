# Official libusb 1.0.9 compiler study

This directory contains an independent experiment on copied official libusb source. It does not consume installed applications or earlier binary-analysis inputs. The generated libraries are static-analysis fixtures; they are not loaded, executed, installed, or used with a USB device.

Read the [Korean findings](/Users/deniallee/Desktop/apple-t2-research/LIBUSB_COMPILER_STUDY.md) and [validation summary](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/results/summary.json).

The two O0 switch failures have a separate [recovery report](/Users/deniallee/Desktop/apple-t2-research/LIBUSB_SWITCH_RECOVERY.md). Byte-verified destination overrides restore both CFGs; the decompiler retains an explicit manual-override notice. Baseline files remain unchanged. `results/function-observations-recovered.csv` distinguishes the 110 original automatic observations from the two manually repaired observations. See `switch-recovery/README.md` for the follow-up procedure.

The experiment uses two Apple Clang 17 builds, seven optimization settings, three translation units and eight representative functions. Compiler commands, fixed flags, SDK and input hashes are in `build-manifest.json`. The three source units are `core.c`, `descriptor.c`, and `os/threads_posix.c`. The backend is not linked into a working libusb distribution.

The original source is read from `../libusb-comparison/source/libusb-1.0.9`. Only this source directory is used from that location. `build_study.py` copies it to `source/libusb-1.0.9` and verifies the copy against the original. `collect_reference.py` additionally verifies eight source/license files against the pinned official GitHub commit using HTTPS with certificate verification.

To rebuild the source-only experiment on this machine:

```sh
cd /Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study
python3 build_study.py
python3 analyze_ir.py
python3 collect_reference.py
```

The following optional command performs a fresh Ghidra run in a new directory. It refuses to overwrite that directory. Choose another unused name for subsequent runs. This can take several minutes.

```sh
python3 run_decompiler.py --name repeat-01
```

Fresh results go under `runs/repeat-01/results/`; this leaves the captured study results intact. The first pass records unannotated baseline declarations, then supplies source prototypes only to CLT O2 for a separate control. It retains symbols for selecting functions, provides no libusb debug types to the baseline, and leaves Ghidra's default macOS type archive enabled. It does not claim blind inference from a fully stripped file.

To validate and aggregate the already captured results:

```sh
python3 assemble_results.py
```

The aggregator checks source and compiled-input hashes, command exit codes, all 112 baseline observations, and the eight source-prototype control observations. It exports `results/summary.json`, `build-summary.csv`, and `function-observations.csv`. The CSV marks two warned O0 switch reconstructions as unsuitable for decompiled-CFG comparison; the compiler-produced IR measurements remain available separately.

Raw compiler output is under `build/<compiler>_<option>/`: `*.ll` for optimized LLVM IR, `*.opt.yaml` for inline decisions, `*.o` for source objects, and logs/command records. Own generated libraries are under `inputs/`. Ghidra C output is under `results/<build>/baseline/`; the separate source-type control is under `results/CLT_O2/source_prototypes_supplied/`.

The main analysis project is `projects/LibusbCompilerStudy.gpr`. `logs/types.log` includes initial script-development errors. `logs/types-final.log` records the successful final extraction pass; unresolved semantic reconstruction warnings remain in the per-function JSON and C files. The control's earlier pointer-layout and calling-convention issues were fixed before final aggregation.

IR counts are not machine-instruction counts or runtime measurements. Object `__text` sizes exclude other sections. Inline totals count call-site events, not unique functions. Source-prototype controls are supplied knowledge, not evidence of recovered source types. All findings are restricted to this experiment's builds.
