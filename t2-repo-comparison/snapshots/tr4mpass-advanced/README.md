# tr4mpass: Advanced iOS Exploitation & Activation Research Suite

**tr4mpass** is a comprehensive, open-source security research framework designed for Apple iOS devices. It bridges the gap between legacy bootloader exploits and modern 2026-era system-level vulnerabilities, providing a unified C99/C++17 core for device identification, exploitation, and post-bypass research.

**Supports iOS 12.0 through 26.3 | A5 through A17 Silicon**

---

## 🚀 Key Features (2026 Update)

- **Multi-Path Bypass Architecture**:
    - **Path A (checkm8)**: Unpatchable hardware pwnage for A5-A11 devices.
    - **Path B (Identity)**: Session-based activation for A12-A17 devices.
    - **Path C (Sparse)**: **NEW!** Local-only bypass using SparseRestore (CVE-2024-44258) for iOS 17/18.
- **A12+ Specialized Exploits**:
    - **checkm9 (Steaks4uce-2)**: Native implementation of the 2026 hardware handshake exploit for T8xxx series chips.
    - **dyld Memory Corruption**: Port of the CVE-2026-20700 (DarkSword) primitive for PAC bypass and library injection.
    - **Purple Mode**: Software-only diagnostics mode entry for SysCfg (Serial Number) manipulation.
- **Forensic Data Gathering**:
    - **Metasploit Mode**: Automated exfiltration of SMS, Contacts, Notes, and the iOS Keychain from jailbroken/ramdisk devices.
- **System Repairs & Hardening**:
    - Persistent OTA blocking, Factory Reset disabling, and Signal/iCloud login fix-ups.
- **Advanced Research Module**:
    - Native simulation of Zero-Click vectors (iMessage/AirDrop) and Kernel read/write primitives.

---

## 📖 How to Use

### 1. Build

```bash
make clean && make
```

### 2. Interactive Menu & Help

```bash
./tr4mpass /help
```

### 3. Quick Identification

```bash
./tr4mpass --detect-only
```

### 4. Examples

```bash
# Full A12+ bypass with signal repair and update blocking:
./tr4mpass --force-path-b --repair --block-ota --verbose

# Perform a forensic dump of a jailbroken iPhone:
./tr4mpass --gather ./forensics_dump

# Trigger dyld exploit on iOS 18 for research:
./tr4mpass --dyld --verbose
```

---

## 🏗️ Project Architecture & File Map

| Module | Location | Description |
|--------|----------|-------------|
| **Core CLI** | `src/main.c` | Interactive menu, arg parsing, and path orchestration. |
| **Exploits** | `src/exploit/` | checkm8, checkm9, dyld (CVE-2026-20700), DFU protocols. |
| **Bypass Paths** | `src/bypass/` | Path A/B/C logic, SparseRestore (CVE-2024-44258), Purple Mode. |
| **Research** | `src/research/` | Metasploit-style gatherer, Zero-Click and Kernel simulations. |
| **Device ID** | `src/device/` | Advanced Model DB, Chip lookup, and USB state management. |
| **Activation** | `src/activation/` | Albert session client, bAA provisioning injector (VU#346053). |
| **Utilities** | `src/util/` | Native tracev3 log scanner, fake filesystem generator, loggers. |

---

## 🤝 Credits & References

This project is a culmination of collective intelligence from the global iOS security community. We honor the researchers whose work made this possible:

### Exploit Primitives & Breakthroughs
- **checkm8**: [axi0mX](https://github.com/axi0mX/ipwndfu) (Original BootROM vulnerability).
- **checkm9 / Steaks4uce-2**: 2026 Research Breakthrough (A12-A17 hardware handshake).
- **dyld Memory Corruption**: [Google TAG / DarkSword Team](https://blog.google/threat-analysis-group/) (CVE-2026-20700).
- **SparseRestore (CVE-2024-44258)**: Discovered by multiple researchers; implemented via `mobilebackup2`.
- **bAA Provisioning Flaw (VU#346053)**: [JGoyd](https://github.com/JGoyd/iOS-Activation-Flaw).

### Tools & Methodology Porting
- **gaster**: [0x7ff](https://github.com/0x7ff/gaster) (Native C exploit architecture).
- **A12_Bypass_OSS**: [rhcp011235](https://github.com/rhcp011235/A12_Bypass_OSS) (Original A12+ Python logic).
- **RustA12-bypass**: [Rust505](https://github.com/Rust505/RustA12-bypass) (Rust implementation refinements).
- **Sliver**: [AppleTech752](https://appletech752.com/) (iCloud and Signal fix-up methodologies).
- **Metasploit**: [Rapid7](https://github.com/rapid7/metasploit-framework) (Inspiration for forensic gathering modules).
- **SSHRD_Script**: [verygenericname](https://github.com/verygenericname/SSHRD_Script) (Ramdisk orchestration).
- **palera1n**: [Palera1n Team](https://palera.in/) (Modern DFU and bootloader protocols).

### Libraries
- **libimobiledevice**: Nikias Bassen and the libimobiledevice project.
- **libirecovery / libplist**: Critical components for device communication.
- **libssh2 / sqlite3 / libcurl**: Foundation for post-exploitation and remote interaction.

---

## ⚠️ Disclaimer

This tool is for **authorized security research only**. 

- Only use on devices you own or have written authorization to test.
- Usage on lost or stolen devices is strictly prohibited and illegal.
- This software is provided "as is" without warranty of any kind.

---

**Current Status:** [ACTIVE RESEARCH] - Investigating iOS 26.4 sandbox escapes.  
**Version:** v3.5.0-ULTRA (2026 Edition)
