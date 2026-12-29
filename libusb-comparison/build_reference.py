"""Compile official generic library units for static comparison; never load/run them."""
from pathlib import Path
import hashlib
import json
import subprocess

ROOT = Path(__file__).resolve().parent
SOURCE = ROOT / 'source/libusb-1.0.9'
BUILD = ROOT / 'build'
CONFIG = '''/* Audit configuration for offline x86_64 reference objects. */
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


def main():
    BUILD.mkdir(exist_ok=True)
    (BUILD / 'config.h').write_text(CONFIG)
    records = []
    compiler = subprocess.run(['/usr/bin/clang', '--version'], check=True, capture_output=True, text=True).stdout
    for opt in ('O0', 'O1', 'O2', 'Os'):
        folder = BUILD / opt
        folder.mkdir(exist_ok=True)
        objects = []
        for unit in ('core.c', 'descriptor.c', 'os/threads_posix.c'):
            obj = folder / (Path(unit).stem + '.o')
            cmd = ['/usr/bin/clang', '-arch', 'x86_64', '-mmacosx-version-min=10.9', '-' + opt,
                   '-fno-omit-frame-pointer', '-fvisibility=hidden', '-fno-stack-protector',
                   '-I' + str(BUILD), '-I' + str(SOURCE / 'libusb'), '-c', str(SOURCE / 'libusb' / unit), '-o', str(obj)]
            result = subprocess.run(cmd, capture_output=True, text=True)
            records.append({'stage': 'compile', 'optimization': opt, 'unit': unit, 'argv': cmd, 'exit_code': result.returncode,
                            'diagnostics': result.stderr, 'source_sha256': hashlib.sha256((SOURCE / 'libusb' / unit).read_bytes()).hexdigest()})
            if result.returncode:
                (ROOT / 'build-record.json').write_text(json.dumps({'compiler': compiler, 'commands': records}, indent=2) + '\n')
                print(result.stderr)
                raise SystemExit(result.returncode)
            objects.append(obj)
        library = folder / ('REF_' + opt)
        cmd = ['/usr/bin/clang', '-arch', 'x86_64', '-mmacosx-version-min=10.9', '-dynamiclib',
               '-Wl,-undefined,dynamic_lookup', '-o', str(library), *map(str, objects)]
        result = subprocess.run(cmd, capture_output=True, text=True)
        records.append({'stage': 'link_unexecuted_reference', 'optimization': opt, 'argv': cmd, 'exit_code': result.returncode, 'diagnostics': result.stderr})
        if result.returncode:
            print(result.stderr)
            raise SystemExit(result.returncode)
        print(opt, 'compiled reference', library.name, library.stat().st_size)
    (ROOT / 'build-record.json').write_text(json.dumps({'compiler': compiler, 'commands': records,
        'limits': ['Current compiler, not historical toolchain', 'Generic source units only; unresolved OS backend functions remain external',
                   'Reference libraries are not installed, loaded or executed', 'Stack protection disabled in reference build; not a reconstruction of target compiler flags']}, indent=2) + '\n')


if __name__ == '__main__':
    main()
