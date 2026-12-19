"""Build a self-contained macOS app and ZIP using the active Python environment."""
from importlib.metadata import distribution
from pathlib import Path
import platform
import shutil
import subprocess
import sys
import sysconfig

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "build"
DIST = ROOT / "dist"


def run(*args):
    subprocess.run(args, cwd=ROOT, check=True)


def licenses():
    folder = BUILD / "licenses"
    folder.mkdir(exist_ok=True)
    shutil.copyfile(Path(sysconfig.get_path("stdlib")) / "LICENSE.txt", folder / "Python.txt")
    for name in ("PyInstaller", "cryptography", "PyNaCl", "pyobjc-core", "pyobjc-framework-Cocoa",
                 "pyobjc-framework-WebKit", "cffi", "pycparser"):
        package = distribution(name)
        for path in package.files:
            if path.name.lower().startswith(("license", "copying")):
                shutil.copyfile(path.locate(), folder / f"{name}-{path.name}")
        if name == "pyobjc-core":
            (folder / "pyobjc-core.txt").write_text(package.metadata.get("License") or
                "See pyobjc-framework-Cocoa-LICENSE.txt", encoding="utf-8")
    return folder


def build():
    if sys.platform != "darwin":
        raise SystemExit("Run on macOS")
    icons = BUILD / "Checkm9.iconset"
    icons.mkdir(exist_ok=True, parents=True)
    DIST.mkdir(exist_ok=True)
    run("/usr/bin/swift", "macos/icon.swift", "macos/ui/mark.svg", icons)
    icon = BUILD / "Checkm9.icns"
    run("/usr/bin/iconutil", "-c", "icns", icons, "-o", icon)
    stage = BUILD / "stage"
    run(sys.executable, "-m", "PyInstaller", "--noconfirm", "--windowed", "--onedir",
        "--name", "Checkm9", "--osx-bundle-identifier", "local.checkm9.diagnostics",
        "--workpath", BUILD / "work", "--specpath", BUILD, "--distpath", stage,
        "--paths", ROOT, "--icon", icon, "--log-level", "WARN",
        "--add-data", f"{ROOT / 'macos/ui'}:ui",
        "--add-data", f"{ROOT / 'examples/synthetic-recovery.ndjson'}:examples",
        "--add-data", f"{licenses()}:licenses", ROOT / "macos/Checkm9.py")
    app = stage / "Checkm9.app"
    plist = app / "Contents/Info.plist"
    run("/usr/bin/plutil", "-replace", "CFBundleShortVersionString", "-string", "0.1.0", plist)
    run("/usr/bin/plutil", "-replace", "CFBundleVersion", "-string", "1", plist)
    run("/usr/bin/codesign", "--force", "--deep", "--sign", "-", app)
    run("/usr/bin/codesign", "--verify", "--deep", "--strict", app)
    target = DIST / app.name
    if target.exists():
        shutil.rmtree(target)
    app.rename(target)
    archive = DIST / ("Checkm9-macOS-" + platform.machine() + ".zip")
    run("/usr/bin/ditto", "-c", "-k", "--sequesterRsrc", "--keepParent", target, archive)
    print(target, archive, sep="\n")


if __name__ == "__main__":
    build()
