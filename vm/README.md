# macOS Sequoia Recovery VM (QEMU/HVF) — 2026-12-25 22:2x

목표: 실기 T2 리부트 없이 macOS BaseSystem(복구) 환경을 로컬 VM 에서 띄워
KeyRecoveryAssistant / MobileActivationMacOS 흐름을 실험.

## 구성물
- `BaseSystem.raw` — t2-boot-control/bs_work/BaseSystem_rw.dmg (disk8) 를 `dd if=/dev/rdisk8` 로 복사 (1.34GB, APFS container + Preboot).
  - volume "macOS Base System" (macOS 15.8.5 24H350), "Preboot"
- `OpenCore.img` — 200MB MBR FAT32 (hdiutil create -fs MS-DOS), OpenCore 1.0.8 X64 EFI + 수정 config.
- `EFI_stage/EFI/OC/config.plist` — Sample.plist 를 기반으로:
    * Kernel > Add(18개, Lilu/VirtualSMC/WhateverGreen…) **전부 Enabled=false**
      (kext 없이 Sample 의 Lilu.kext 주입 → OC "Plist Kexts\Lilu.kext... missing → Halting" 오류)
    * Misc > Security: SecureBootModel=Disabled, ScanPolicy=0, Vault=Optional, DmgLoading=Any
    * Misc > Boot: Timeout=10, ShowPicker=true
    * UEFI > Drivers: HfsPlus.efi → **OpenHfsPlus.efi** (파일 있는 것)
    * NVRAM > 7C436110…: boot-args "-v keepsyms=1"
- `edk2-x86_64-code.fd` (3.6MB) from UTM.app/Contents/Resources/qemu, `vars.fd` = edk2-i386-vars.fd 를 331776B (4K 배수)로 패딩.

## QEMU
Homebrew qemu 는 Intel Tier3 소스 빌드 실패 (p11-kit test timeout) → UTM 5.0.9 dmg 에 번들된 QEMU 10.0.12 dylib 사용.
- `/tmp/UTM.dmg` attach → /Volumes/UTM
- `qemu-launch.c`: dlopen(qemu-x86_64-softmmu) → qemu_init/qemu_main_loop/qemu_cleanup
- **com.apple.security.hypervisor entitlement 필요** (codesign -s - --entitlements qemu.entitlements)
  없으면 HV_DENIED
- `export DYLD_FRAMEWORK_PATH=/Volumes/UTM/UTM.app/Contents/Frameworks` 필요 (pixman 등 rpath 없음)
- `run_vm.sh` (= qemu 인자): q35 accel hvf -cpu host 4G smp4, isa-applesmc(OSK), pflash OVMF,
  sata: OpenCore.img + BaseSystem.raw, e1000-82545em usernet, VGA 64MB, qemu-xhci+usb-kbd+usb-tablet,
  -display none -vnc 127.0.0.1:1, -monitor unix:/tmp/vmmon.sock, -L .../Resources/qemu

## 조작/관찰
- HMP: Send commands over /tmp/vmmon.sock. e.g. `screendump /tmp/x.ppm`, `sendkey tab`, `sendkey spc`, `sendkey ret`
  - `sendkey ret` 만으로는 버튼 활성 안됨; Tab 4번 후 `spc` 로 "Продолжить" → Disk Utility 진입 성공.
- screendump PPM → PIL crop/upscale, sips -Z 1400 → png.
- 화면 언어 러시아어 (BaseSystem 기본 locale = ru?). 

## 현재 상태 (22:30 KST)
- VM 부팅 성공: Recovery 메인 메뉴 (Time Machine / macOS Sequoia 재설치 / Safari / Disk Utility)
  → Tab×4 + spc → **Disk Utility** 화면 (macOS Base System 1.34GB, disk2s1) 확인.
- 아직 T2 가 없는 VM 이라 "Mac 활성화" 화면은 안 뜸 (deviceSupportsActivation=false).
  → 다음: MobileActivationMacOS 의 T2-related 함수를 스텁/패치해서 실기와 같은 상태를 주입하는 실험 필요.

## 22:55–23:05 — QMP 제어 + 프로브

- QMP 소켓 `/tmp/vmqmp.sock` 추가 (run_vm.sh). `qmp.py` — screenshot/click/key/type_text.
  - QMP key event: data.key 는 `{"type":"qcode","data":"a"}` 객체여야 함.
- **Terminal 여는 안정적 시퀀스** (recovery 메인 메뉴에서):
  `qmp click 310 12` (Утилиты label) → `sendkey ctrl-f2` → `sendkey down` (Apple menu)
  → `sendkey right`×4 → Утилиты menu → `down` → `down`(Терминал) → `ret`.
  (click 후 ctrl-f2+down 이 핵심; 그냥 ctrl-f2 만으로는 안 됨)
- SHARE disk: share.img 64MB FAT (disk1s1 in VM, id 'SHARE'); guest mounts `diskutil mount disk1s1` → /Volumes/SHARE.
  - host attaches share.img while VM running → read-only(이유: QEMU가 파일을 잡고 있음) → VM stop 후 attach 해서 써야 함.
  - guest가 쓴 후 host는 share.img 사본을 attach 해서 읽을 수 있음.
- `-s` single-user 시도: singleuser shell 은 들어가지만 (Enter 후 `-sh-3.2#`)
  `mount -uw /` 후에야 /dev/disk* 생성, `mount_msdos`는 "msdos filesystem is not available" (kext 미로드).
  → 부적합; boot-args 에서 -s 제거하고 GUI 로 복귀함 (현재: recovery 메인 메뉴 + Terminal 열려있음).

### probe 결과 (probe.c → /tmp/probe, SHARE/probe)
```
loaded MobileActivationMacOS
state=(null)   err=Error Domain=com.apple.MobileActivation.ErrorDomain Code=-1
   "Failed to retrieve activation state." underlying Code=-3 "Not supported on this device."
lockstate=(null) err ... "Not supported on this device."
isSupported=256   (bool true)
```
→ VM 에는 T2 가 없어 macOS mobileactivationd 의 hasBridgeOS=false → Not supported.
   다음: hasBridgeOS / bridge 응답을 fake 로 바꿔 실기 상태를 재현한다.
