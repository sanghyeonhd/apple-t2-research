"""Run the same source-only Ghidra study in a fresh, isolated output directory."""
from pathlib import Path
import argparse
import os
import re
import subprocess

ROOT = Path(__file__).resolve().parent
GHIDRA = Path('/Users/deniallee/Applications/ghidra_12.2_PUBLIC/support/analyzeHeadless')
JAVA = Path('/Users/deniallee/Library/Java/JavaVirtualMachines/openjdk-25/Contents/Home')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--name', required=True, help='Unused output directory name, e.g. repeat-01')
    args = parser.parse_args()
    if not re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9_-]*', args.name):
        parser.error('Use only letters, digits, underscores and hyphens.')
    run = ROOT / 'runs' / args.name
    run.mkdir(parents=True, exist_ok=False)
    project, results = run / 'project', run / 'results'
    project.mkdir()
    results.mkdir()
    env = dict(os.environ, JAVA_HOME=str(JAVA))
    argv = [str(GHIDRA), str(project), 'LibusbCompilerStudy',
            '-import', str(ROOT / 'inputs'), '-recursive',
            '-analysisTimeoutPerFile', '90', '-scriptPath', str(ROOT / 'scripts'),
            '-postScript', 'StudyTypes.java', str(ROOT / 'build-manifest.json'), str(results)]
    print('Analyzing only the freshly compiled study inputs. Log:', run / 'ghidra.log', flush=True)
    with (run / 'ghidra.log').open('w') as log:
        subprocess.run(argv, env=env, stdout=log, stderr=subprocess.STDOUT, check=True)
    print('New results:', results)


if __name__ == '__main__':
    main()
