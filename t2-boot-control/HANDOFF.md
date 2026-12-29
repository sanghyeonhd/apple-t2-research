# HANDOFF — T2 MacBookPro16,1 boot/activation (2026-12-25 20:4x KST)

## Device
- MacBookPro16,1 / iBridge2,14 / J152fAP, serial C02CF0NRMD6W, ECID 0x0001293234028026,
  UDID 00008012-0001293234028026.
- bridgeOS **11.0.1 (24P6010)** (was 11.0 24P6005 at the 12/24 11:48 TDM success).
- container 701814B7-1D3A-4A8C-8C04-E57CA64F1F7C, uuidString 0E62BF69-… (success was F902879B-…).
- data_ark: 10 keys — Activated, BrickState false, hactivationEnabled, … (same key set as success).
- SSH: DFU 0x1227 → gaster ramdisk → 0x8600 → `expect /tmp/t2ssh.exp` (T2CMD env).
  /tmp gets cleaned sometimes → recreate t2ssh.exp + iproxy 2222 44 if needed.

## Current live state (last actions)
- last: `launchctl setenv MA_TESTENV hello` was set then reboot → after next DFU boot `getenv` empty ⇒ setenv NOT persistent.
- boot-args (Mac NVRAM, nvram -m): `-v amfi_get_out_of_my_way=1`
- /private/var/t2/ret1.dylib = ret1_110 (50728) — PERMANENT path (persists across reboots).
- mobileactivationd enable/disable state uncertain after last reboots (check `launchctl print-disabled system`).
- After the last DFU gaster boot, we did: boot-args + ret1 upload; then...? (check)
- nvram -m: AppleSecureBootPolicy=02, StartupManagerPolicy=00 (reverted to success-era defaults),
  efi-boot-device DELETED. BootPickerChoice variable was set to a device path earlier but then
  possibly cleared on subsequent state (verify before use).
- External disk (disk4 when on host): 1TB Elements; partitions: EFI (disk4s2, type EFI, OpenCore 1.0.8
  installed + config edited), Install macOS Sequoia (disk4s5), Catalina (disk4s3), APFS etc.
  /Volumes/macOS Base System (RO) and /Volumes/macOS Base System 1 (writable copy
  t2-boot-control/bs_work/BaseSystem_rw.dmg, disk9s1) mounted on host.
  /Volumes/SunsetBridge24P6010.UniversalBridgeOS = bridgeOS rootfs (from dmg 141-53221-010.dmg).

## What we know now — activation failure chain (confirmed)
```
Recovery Assistant "Mac 활성화"
 → MobileActivationMacOS.framework  _createActivationRequestMacOS (0x7ff81ce8bb3b)
    → selector **createActivationInfo:error:** (decoded via chained fixup: target
       0x7ff81ff8295b → string "createActivationInfo:error:") → nil → error 0x13c
    → _copyGestaltKeyMacOS (0x142) → _createXMLRequest (0x147) → NSURLComponents (0x14d)
    → success: returns NSURLRequest (caller sends to Apple)
 → MAECreateActivationRequestMacOSWithError (0x7ff81ce8d432) → "Failed to create activation request." (cstring @0x7ff81ce92c72)
 → macOS mobileactivationd (x86_64) createActivationInfo → _create_ucrt_info (0x100031b2a)
    → BridgeXPC via _bridge_call_and_response → service **com.apple.mobileactivationd.bridge**
 → bridgeOS mobileactivationd (arm64) createActivationInfoMacOS → block_92 (0x100026e88)
    → arm64 _create_ucrt_info (0x1000062cc): aks_ref_key_create → libaks_system_key_attest(UIK)
      → copy_uik_certificate_info → copy_device_id_info → copy_device_info → XML → SHA256
      → aks_ref_key_sign → {ActivationInfoXML,RKCertification,RKSignature}
```

## The core loop / why it fails
- **disabled** (our recipe's final state) → macOS XPC createActivationInfo fails (bridgeOS daemon off)
  → "Failed to create activation request."
- **enabled** → normal boot → bridgeOS mobileactivationd verifies UCRT → our ucrt (forged) fails:
  log `Invalid UIK/UCRT ... Failed to verify UCRT with UIK pub key` → data_ark → **Unactivated**
  → no screen → internet recovery (globe).
- Success era (12/24 11:48) worked because macOS 15.7.4 volume existed AND daemon disabled
  (data_ark Activated, no verification on normal boot when disabled) → booted to login (TDM/etc)
  — that was a **TDM/Option success, not activation pass**.
- The missing piece: **enabled + verification pass** cannot be achieved because our
  UCRT-validation bypass patch (ret1_110 dylib) only applies in the ramdisk boot (`/cores/a`).
- Persistence attempts failed: launchctl setenv not persistent; no snaputil/diskutil;
  sealed root snapshot `com.apple.os.update-DD55…` (only 1) readonly; launchd configs in
  /private/var/db/com.apple.xpc.launchd (config dir empty); EnvironmentVariables key only per job.

## Files (t2-boot-control repo, /Users/deniallee/Desktop/apple-t2-research/t2-boot-control/)
- README.md; notes/ (ghidra-policy-loader-findings.md, uefi-bdspicker-findings.md,
  im4p-t2-cases.md, activation-and-image4-plan.md, post-ghidra-checklist.md,
  efivars-20261225.txt, NVRAM_NEW.snapshot-…bin)
- ghidra/ = kernelcache T2Boot; ghidra-uefi/ = BDS_BootPicker.pe; ghidra-macos/ = macOS mobileactivationd;
  ghidra-mam/ = MobileActivationMacOS (extracted dsc_extract/MobileActivationMacOS)
- ghidra-scripts/: FindPolicyRefs, DecompileFuncs, FindAnyRefs, FindFuncCallers, FindFuncByName,
  DumpStringTable, DumpAsm, PrintCStr, DerefStr, FindFieldUse
- logs/: ghidra-* logs incl. decompilations.
- artifacts: kernelcache.release.ibridge2p.dec (iBridge2,14 one, 40MB), iBoot.j152f.dec, J152F.RELEASE.payload,
  uefi_out/ (1734 files), BDS_BootPicker.pe, macos_mobileactivationd.x86_64,
  bs_work/BaseSystem_rw.dmg (rw copy), dsc_extract/MobileActivationMacOS.

## Key findings (other)
- X86BootState enum (FUN_006652fe8 table @ fffffff006f1da90): 0 Invalid,1 Off,2 PEI,3 DXE,4 EarlyBDS,
  5 FvAppBootPicker,6 FvAppTDM,7 FvAppSlingShot,8 FvAppPasswordUI,9 LateBDS,10 RecoveryOS,11 Diags,
  12 MacOS,13 OtherOS,14 ExitBS,15 S3,16 S4. (globe=7, Option UI=5, TDM=6)
- policy loader FUN_fffffff00664f41c reads AppleSecureBootPolicy (field +0x22f) etc. via
  nvramGetVariableBridgeOS; boot-args overrides exist: macefi.secure_boot_policy,
  macefi.startup_manager_policy, macefi.secure_boot_managed_policy,
  macefi.secure_boot_windows_managed_policy, macefi.startup_manager_managed_policy,
  macefi.firmware_security_mitigations_policy. "dmsb" tag in MacEFI.img4 → forces policy 0.
- MacEFIManager multiboot state machine FUN_0066510b8 (called by SMC kSMCNotifyBootStatus → FUN_00665bf10):
  state 0xb: if AppleSecureBootPolicy ∈ {1,2} → OS booted, 0 → other branch.
- UEFI BDS BootPicker: BootPickerChoice / internet-recovery-mode vars; FUN_0000e841; setters
  FUN_0000b1f6 (device path); BootPickerChoice device path written via `nvram -b BootPickerChoice`
  (WITHOUT -m; goes to 7C436110-AB2A-4BBB-A880-FE41995C9F82:BootPickerChoice, Stats Present Yes)
  — did not force boot (still globe) → reverted/uncertain.
- EFI Variables dump: after erase Boot0080/BootOrder absent; policy defaults 02/00.
- 11.0 vs 11.0.1: 11.0 post-erase also never succeeded. No reason to downgrade.
- "Failed..." message: MobileActivationMacOS `_createActivationRequestMacOS` … see above.
- BaseSystem also has x86_64 /usr/libexec/mobileactivationd (same family as bridgeOS one).

## Next steps (not yet done)
1. Check state after last actions (enable/disable, data_ark).
2. Persistence ideas left:
   - APFS snapshot raw manipulation (snaputil unavailable; highest risk).
   - nvram/boot-args to boot live root instead of snapshot (variable unknown).
   - amfi_get_out_of_my_way=1 + persistently load dylib into mobileactivationd (launchd env not persistent
     — how to load? unresolved).
   - patch macOS-side MobileActivationMacOS/mobileactivationd in writable BaseSystem copy
     and boot from it (route unclear: Startup Manager/efi-boot-device failed).
3. Could also attempt `launchctl config` (usage prints nothing when called without args).

## Tools
- ipsw at /usr/local/bin/ipsw: `ipsw dyld a2s <dsc> <addr>`, `ipsw dyld extract <dsc> <name> -o dir`.
- python venv: /Users/deniallee/Desktop/apple-t2-research/checkm9/.venv/bin/python (+ pyimg4, uefi_firmware)
- ghidra: ~/Applications/ghidra_12.2_PUBLIC/support/analyzeHeadless
- DFU gaster: cd checkm9; GASTER_TIMEOUT=900 .venv/bin/python -u ../gaster-build/run_gaster.py
  ../bin/palera1n-macos-x86_64 -r ../t2-analysis/ramdisk/ramdisk_patched.dmg -f -v
- SSH: expect /tmp/t2ssh.exp with T2CMD env
- USBMux: iproxy 2222 44

## IMPORTANT — success-era reference
- success 12/24 11:48: ret1_110.dylib (50728) in /cores/a; ucrt 1613 in
  <container>/Library/activation_records/ucrt.pem; kickstart → Activated → `launchctl disable` → reboot.
- success state nvram 15: boot-args, auto-boot, rtc-offset, storage-prev-assert-stored,
  panicmedic-timestamps, bootdelay, target-mode, storage-prev-assert, upgrade-manifest-hash,
  battery-health, panicmedic-telemetry, obliteration, backlight-nits, boot-breadcrumbs, backlight-level.
  (now missing: the 5 diagnostic ones — storage-prev-assert*, upgrade-manifest-hash, boot-breadcrumbs,
  panicmedic-timestamps)

## 2026-12-25 20:5x — data_ark uchg experiment (REBOOT DONE, awaiting user screen report)
- `chflags uchg` on `<container>/Library/internal/data_ark.plist` (still Activated, 391B, mtime 11:19)
- `/cores/a` → `/cores/a.ret1.bak` (so daemon runs UNPATCHED)
- `launchctl enable system/com.apple.mobileactivationd`; `launchctl bootstrap system /System/Library/LaunchDaemons/com.apple.mobileactivationd.plist`
  (kickstart failed before bootstrap: "Could not find service ... in system")
- kickstart → pid 468: "Invalid UIK/UCRT ... Failed to verify UCRT with UIK pub key." → deleted activation_records
  → UIK bumped/committed → log "Activation State: Unactivated" — but data_ark.plist on disk stayed Activated/BrickState=false (uchg).
  (in-memory data_ark store = Unactivated; disk = Activated)
- `reboot` (normal boot) → USB product ID changed 0x8600 → **0x8233** (Apple T2 Controller), host got new NCM iface **en16**
  (fe80::5861:f5ff:fe68:f7ec), peer fe80::5861:f5ff:fe68:f713 — port 44/22 refused (no SSH in this boot).
- Next: user screen report; then DFU re-entry → gaster ramdisk → inspect state/log.
- backups: /tmp/t2_state_20261225_2052/ (may be cleaned; copies also in this git-less repo? no — re-fetch from there)
- recovery: `chflags nouchg data_ark.plist`; restore /cores/a.ret1.bak; re-place ucrt (1613) from /tmp backup.
