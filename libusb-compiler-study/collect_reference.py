"""Collect source declarations and assembly from this official-source experiment only."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import re
import subprocess

from build_study import ROOT, SOURCE, SDK, COMPILERS, STUDIED

COMMIT = 'ab9cd5a7be637f7b793987971a706b1d11c27ded'
REFERENCE_FILES = ('COPYING', 'libusb/core.c', 'libusb/descriptor.c', 'libusb/libusb.h',
                   'libusb/libusbi.h', 'libusb/os/threads_posix.c',
                   'libusb/os/threads_posix.h', 'libusb/version.h')


def json_records(text):
    decoder = json.JSONDecoder()
    while text.strip():
        text = text.lstrip()
        row, offset = decoder.raw_decode(text)
        yield row
        text = text[offset:]


def source_declaration(name):
    unit = 'descriptor.c' if name in ('usbi_parse_descriptor', 'libusb_free_config_descriptor') else 'core.c'
    argv = [COMPILERS['CLT'], '-target', 'x86_64-apple-macos10.13', '-isysroot', str(SDK),
            '-I' + str(ROOT / 'config'), '-I' + str(SOURCE / 'libusb'), '-fsyntax-only',
            '-Xclang', '-ast-dump=json', '-Xclang', '-ast-dump-filter=' + name,
            str(SOURCE / 'libusb' / unit)]
    result = subprocess.run(argv, text=True, capture_output=True, check=True)
    definitions = [r for r in json_records(result.stdout)
                   if r.get('kind') == 'FunctionDecl' and r.get('name') == name
                   and any(i.get('kind') == 'CompoundStmt' for i in r.get('inner', []))]
    assert len(definitions) == 1, name
    node = definitions[0]
    params = [{'name': p.get('name'), 'type': p['type']['qualType'],
               'canonical_type': p['type'].get('desugaredQualType')}
              for p in node.get('inner', []) if p.get('kind') == 'ParmVarDecl']
    return {'function': name, 'source_unit': unit, 'source_line': node['loc']['line'],
            'signature_type': node['type']['qualType'], 'parameters': params}


def verify_reference(relative):
    url = f'https://raw.githubusercontent.com/libusb/libusb/{COMMIT}/{relative}'
    result = subprocess.run(['/usr/bin/curl', '--fail', '--silent', '--show-error',
                             '--location', '--max-time', '30', url], capture_output=True, check=True)
    remote = hashlib.sha256(result.stdout).hexdigest()
    local = hashlib.sha256((SOURCE / relative).read_bytes()).hexdigest()
    assert remote == local, relative
    return {'file': relative, 'url': url, 'official_sha256': remote,
            'local_sha256': local, 'equal': remote == local}


def main():
    with ThreadPoolExecutor(max_workers=4) as pool:
        verified = list(pool.map(verify_reference, REFERENCE_FILES))
        declarations = list(pool.map(source_declaration, STUDIED))
    (ROOT / 'results/source-types.json').write_text(json.dumps(declarations, indent=2) + '\n')
    (ROOT / 'results/source-verification.json').write_text(json.dumps({
        'commit': COMMIT, 'transport': 'system curl with TLS verification enabled',
        'files': verified}, indent=2) + '\n')
    manifest = json.loads((ROOT / 'build-manifest.json').read_text())
    assembly = []
    for build in manifest['builds']:
        label = build['label']
        result = subprocess.run(['/usr/bin/otool', '-tv', str(ROOT / 'build' / label / 'descriptor.o')],
                                text=True, capture_output=True, check=True)
        match = re.search(r'^_usbi_parse_descriptor:\n(.*?)(?=^_[^\n]+:\n|\Z)',
                          result.stdout, re.M | re.S)
        assert match, label
        text = match.group(0)
        path = ROOT / 'results' / label / 'usbi_parse_descriptor.asm.txt'
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)
        assembly.append({'build': label, 'assembly_file': str(path.relative_to(ROOT)),
                         'register_mentions': [line for line in text.splitlines()
                            if re.search(r'%[er]cx\b|%cx\b|%cl\b|%ch\b', line)]})
    (ROOT / 'results/parser-register-use.json').write_text(json.dumps({
        'note': 'Register mentions alone do not establish live parameter use. Inspect flag consumers and register reassignments.',
        'builds': assembly}, indent=2) + '\n')
    print(f'Verified {len(verified)} official files; extracted {len(declarations)} declarations and {len(assembly)} assembly excerpts.')


if __name__ == '__main__':
    main()
