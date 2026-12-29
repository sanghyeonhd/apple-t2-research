# T2 boot-control analysis — MacBookPro16,1 / iBridge2,14 / J152fAP

2026-12-25 (KST). Static analysis of the T2 boot chain to find out **how to make the
firmware boot a chosen target (OpenCore on the external EFI partition)**.

## Device under test

| item | value |
|---|---|
| model | MacBookPro16,1 (16-inch, 2019), A2141 |
| bridgeOS | 11.0.1 — 24P6010 |
| board | iBridge2,14 / J152fAP — ApBoardID 0x3a, ApChipID 0x8012 (t8012) |
| serial | C02CF0NRMD6W |
| ECID | 0x0001293234028026 |
| UDID | 00008012-0001293234028026 |
| MLB | C0201140145NK2210 (EFI var `MLB`, `HW_MLB`) |
| system-id | ff60bd6756df8057b6b7cecc2f38dfdb |
| ROM | 48492a25d9f9 |
| state | DFU 0x1227 (kept connected for the analysis session) |
| MAC | 24.16.6010.0.0 |

## Why this repository exists

The machine previously booted macOS and could use Option (Startup Manager) and
Target Disk Mode.  After an `idevicerestore` erase the internal macOS volume is
gone and the machine goes to the **globe / Internet Recovery** (SlingShot) every
time.  We established that:

* `AppleSecureBootPolicy` / `StartupManagerPolicy` were reset to their defaults
  (02 / 00) by the erase — re-setting them to 00 / 03 (and `enter-tdm-mode`,
  `efi-boot-device`) was NOT enough to make Option / TDM / efi-boot-device work.
* `efi-boot-device` (the "bless model" Apple NVRAM variable) is NOT honoured:
  firmware starts the globe instead.
* After the erase, the UEFI boot entries (`Boot0080`, `BootOrder`) are gone.
* `boot-args=-v` (Mac NVRAM) does NOT show verbose output on the globe path (the
  globe is firmware SlingShot, not boot.efi / a XNU kernel).

Static analysis below is to find the code that reads these variables and the
real way to steer the boot (OpenCore on external EFI partition: GPT type EFI,
`\EFI\BOOT\BOOTx64.efi`, OpenCore 1.0.8, own config — see §external disk).

## Artifacts extracted (from iBridge 11.0.1 24P6010 IPSW)

| path | what |
|---|---|
| `/Users/deniallee/Desktop/apple-t2-research/macefi/J152F.RELEASE.payload` | `Firmware/MacEFI/J152F.RELEASE.im4p` → IM4P payload, 8,388,608 B, "Intel serial flash for PCH ROM" — the x86 UEFI flash image |
| `/Users/deniallee/Desktop/apple-t2-research/macefi/iBoot.j152f.dec` | `Firmware/all_flash/iBoot.j152f.RELEASE.im4p` → LZFSE decompressed, 1,518,712 B |
| `/Users/deniallee/Desktop/apple-t2-research/macefi/kernelcache.release.ibridge2p.dec` | KernelCache for iBridge2,14 (BuildManifest BuildIdentity ApBoardID 0x3A) — decompressed 40,058,908 B |
| `/Users/deniallee/Desktop/apple-t2-research/macefi/kernelcache.release.ibridge2d.dec` | the other kernelcache (not our board), 38,338,588 B |
| `notes/efivars-20261225.txt` | ioreg `"Variables"` dump (88,744 B) — all EFI variables at 18:35 KST |
| `notes/NVRAM_NEW.snapshot-20261225.bin` | `/private/var/db/NVRAM_NEW.snapshot` (15,514 B) — Secure-boot key material, NOT the nvram -m store |

### String hits (strings -a on decompressed payload)

* `kernelcache.release.ibridge2p.dec` (the iBridge2,14 one): **StartupManagerPolicy**,
  StartupManagerManagedPolicy, AppleSecureBootPolicy, AppleSecureBootUefiPolicy,
  AppleSecureBootWindowsPolicy, AppleSecureBootManagedPolicy, AppleSecureBootWindowsManagedPolicy,
  **efi-boot-args** (3 occurrences, one message "%s - efi-boot-args ..." and
  "%s - AppleSecureBoot 'dmsb' tag found in MacEFI.img4")
* `iBoot.j152f.dec`: no StartupManager/AppleSecureBoot strings
* `J152F.RELEASE.payload` (MacEFI): no SecureBoot/StartupManager strings (UEFI image)
* bridgeOS rootfs (mounted `/Volumes/SunsetBridge24P6010.UniversalBridgeOS` from 141-53221-010.dmg):
  only `/usr/libexec/CSCRemoteSupportd` mentions the *names*
  (`MacStartupManagerPolicy`, `MacAppleSecureBootPolicy` — a remote-query field list, read-only).
* The policy enforcement code is therefore in the **bridgeOS kernelcache (ibridge2p)**.

## EFI variables at 18:35 KST (ioreg "Variables", 70 vars) — after erase

Notable values:

```
StartupManagerPolicy          00        (default after erase — we re-set 03 later)
StartupManagerManagedPolicy   00
AppleSecureBootPolicy         02        (Full — default after erase — re-set to 00 later)
AppleSecureBootUefiPolicy     02
AppleSecureBootManagedPolicy  00
AppleSecureBootWindowsPolicy  00
target-mode                   "1"
BootState                     01
ApSecurityMode                01
EffectiveSecurityMode         01
Boot0080 / BootOrder          (absent — erased)
the whole nvram -m store      (efi-boot-device / boot-args NOT in this list)
```

The `ioreg -l -w0 | grep Variables` dict is the UEFI variable set (70 vars) and
*does* include the policy GUID vars but **not** `nvram -m` additions such as
`efi-boot-device` or `boot-args` (those are the Apple "Mac NVRAM store").

### EFI Variables we set (nvram -m, 18:26–18:5x KST)

```
efi-boot-device  = <array> … IOMatch UUID 2A2B47FD-2DBD-44D3-AC65-BA0A529CC7E2
                   … Path \EFI\BOOT\BOOTx64.efi</array>   (partition UUID variant)
efi-boot-next    (deleted)
AppleSecureBootPolicy   %00   (18:47)
StartupManagerPolicy     %03   (18:47)
boot-args                -v   (18:5x — did not show verbose output)
```

## External disk (OpenCore EFI)

disk2 (USB WD Elements 1 TB) — after operations on host 18:12–18:22:

* `disk2s2` was GPT type Microsoft Basic Data (after `diskutil eraseVolume MS-DOS`)
  → repaired to **EFI System Partition** (type GUID C12A7328-…, CRC32 / header CRC
  rewritten by `fix_efi_type.py`) — `fsck_msdos` exit 0, mounted at `/Volumes/EFI2`.
* Contents: OpenCore 1.0.8 → `EFI/BOOT/BOOTx64.efi`, `EFI/OC/OpenCore.efi`, `EFI/OC/config.plist`
  with edits: ScanPolicy 0, HfsPlus driver path `OpenHfsPlus.efi`, Vault Optional,
  SecureBootModel Disabled, DmgLoading Any, Kernel→Add disabled (Kexts folder empty),
  PlatformInfo Automatic false / SystemProductName MacBookPro16,1 / SystemSerialNumber C02CF0NRMD6W.
* Volume UUID 2282A5A0-3F87-3474-B5B0-BC889FA1D204 · Partition UUID 2A2B47FD-2DBD-44D3-AC65-BA0A529CC7E2.
* (host EFI volume originally was corrupt: total space 0 B — reformatted FAT16.)

## Status of the Ghidra analysis

`ghidra/T2Boot` project — import of `kernelcache.release.ibridge2p.dec`
(AARCH64:LE:64:AppleSilicon) started 18:44 KST (see `logs/ghidra-import.log`). Running.

Next: find code addresses that reference the strings above, decompile the functions
(esp. StartupManagerPolicy / AppleSecureBootPolicy / efi-boot-args handling), and
figure out what variable/flag firmware will actually obey for boot selection.

## 2026-12-25 19:50 KST — user report

Internet Recovery finished; on the next boot **verbose logs appeared and it went to the
Mac activation screen** (previously: Apple logo → globe immediately). Cause to confirm
(boot-args=-v was set in Mac NVRAM; policies 00/03 set). DFU not connected at that time.
