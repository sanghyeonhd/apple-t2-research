"""Independent compiler experiment using only the official libusb source copy."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import shutil
import subprocess

ROOT = Path(__file__).resolve().parent
ORIGINAL = ROOT.parent / 'libusb-comparison/source/libusb-1.0.9'
SOURCE = ROOT / 'source/libusb-1.0.9'
SDK = Path('/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk')
COMPILERS = {'CLT': '/Library/Developer/CommandLineTools/usr/bin/clang',
             'XCODE': '/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/clang'}
OPTIONS = {'O0': ['-O0'], 'O1': ['-O1'], 'O2': ['-O2'], 'O3': ['-O3'],
           'Os': ['-Os'], 'Oz': ['-Oz'], 'O2_NOINLINE': ['-O2', '-fno-inline']}
UNITS = ('core.c', 'descriptor.c', 'os/threads_posix.c')
STUDIED = ('libusb_error_name', 'libusb_get_version', 'libusb_get_bus_number',
           'libusb_get_device_speed', 'libusb_has_capability', 'libusb_get_max_packet_size',
           'libusb_free_config_descriptor', 'usbi_parse_descriptor')
CONFIG = '''/* Fixed, explicit settings for this source-only compiler experiment. */
#define OS_DARWIN 1
#define THREADS_POSIX 1
#define ENABLE_LOGGING 1
#define HAVE_POLL_H 1
#define HAVE_GETTIMEOFDAY 1
#define HAVE_STRUCT_TIMESPEC 1
#define HAVE_SYS_TIME_H 1
#define HAVE_STDINT_H 1
#define HAVE_UNISTD_H 1
#define DEFAULT_VISIBILITY __attribute__((visibility("default")))
#define POLL_NFDS_TYPE nfds_t
#define PACKAGE_VERSION "1.0.9"
#define VERSION "1.0.9"
#define LIBUSB_DESCRIBE ""
'''


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def run(argv, record, stage, log=None):
    r = subprocess.run(list(map(str, argv)), capture_output=True, text=True)
    record.append({'stage': stage, 'argv': list(map(str, argv)), 'exit_code': r.returncode})
    if log:
        log.write_text(r.stderr)
    if r.returncode:
        raise RuntimeError(f'{stage} failed: {r.stderr[:3000]}')
    return r.stdout


def build(job):
    compiler_id, optimization = job
    label = compiler_id + '_' + optimization
    out = ROOT / 'build' / label
    out.mkdir(parents=True, exist_ok=True)
    compiler = COMPILERS[compiler_id]
    common = [compiler, '-target', 'x86_64-apple-macos10.13', '-isysroot', SDK,
              '-I' + str(ROOT / 'config'), '-I' + str(SOURCE / 'libusb'), '-fno-lto',
              '-fno-omit-frame-pointer', '-fno-stack-protector', '-fvisibility=hidden',
              '-g0', *OPTIONS[optimization]]
    commands = []
    objects = []
    for unit in UNITS:
        stem = Path(unit).stem
        src = SOURCE / 'libusb' / unit
        obj = out / (stem + '.o')
        run([*common, '-c', src, '-o', obj, '-Rpass=inline', '-Rpass-missed=inline',
             '-fsave-optimization-record=yaml', '-foptimization-record-passes=inline',
             '-foptimization-record-file=' + str(out / (stem + '.opt.yaml'))],
            commands, 'compile', out / (stem + '.remarks.txt'))
        run([*common, '-S', '-emit-llvm', src, '-o', out / (stem + '.ll')], commands, 'emit_ir', out / (stem + '.ir.log'))
        objects.append(obj)
    library = ROOT / 'inputs' / label
    run([compiler, '-target', 'x86_64-apple-macos10.13', '-isysroot', SDK, '-dynamiclib',
         '-Wl,-undefined,dynamic_lookup', '-o', library, *objects], commands, 'link_unexecuted_library', out / 'link.log')
    record = {'label': label, 'compiler': compiler_id, 'optimization': optimization,
              'commands': commands, 'library': str(library), 'sha256': sha(library), 'bytes': library.stat().st_size}
    (out / 'commands.json').write_text(json.dumps(record, indent=2) + '\n')
    print('built', label, flush=True)
    return record


def main():
    for sub in ('source', 'config', 'inputs', 'build', 'results', 'scripts', 'projects', 'logs'):
        (ROOT / sub).mkdir(parents=True, exist_ok=True)
    if not SOURCE.exists():
        shutil.copytree(ORIGINAL, SOURCE)
    files = [{'relative': str(p.relative_to(ORIGINAL)), 'sha256': sha(p)} for p in sorted(ORIGINAL.rglob('*')) if p.is_file()]
    assert all(sha(SOURCE / f['relative']) == f['sha256'] for f in files)
    (ROOT / 'source-manifest.json').write_text(json.dumps({'source': str(ORIGINAL), 'files': files}, indent=2) + '\n')
    (ROOT / 'config/config.h').write_text(CONFIG)
    versions = {name: subprocess.run([path, '--version'], capture_output=True, text=True, check=True).stdout for name, path in COMPILERS.items()}
    jobs = [(c, o) for c in COMPILERS for o in OPTIONS]
    with ThreadPoolExecutor(max_workers=2) as pool:
        builds = list(pool.map(build, jobs))
    record = {'compilers': versions, 'sdk': str(SDK.resolve()), 'target': 'x86_64-apple-macos10.13',
              'source_units': list(UNITS), 'studied_functions': list(STUDIED), 'builds': builds,
              'controls': ['Same SDK, target, source and configuration', 'No LTO', 'Frame pointers retained',
                           'Stack protector disabled in every configuration', 'No debug types supplied to Ghidra baseline',
                           'Libraries are for static inspection only; not installed, loaded or executed'],
              'unavailable_compiler': {'path': '/usr/local/opt/llvm/bin/clang', 'version_directory': '22.1.8',
                                       'reason': 'Missing libz3.4.16.dylib; no system dependency changes made'}}
    (ROOT / 'build-manifest.json').write_text(json.dumps(record, indent=2) + '\n')
    print('COMPLETED', len(builds), 'source-only builds')


if __name__ == '__main__':
    main()
