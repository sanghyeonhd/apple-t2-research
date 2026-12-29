# 용어 사전 (이 폴더 문서에서 쓰는 말)

| 용어 | 뜻 |
|---|---|
| DFU 0x1227 | T2 DFU 모드 (USB PID 1227). 이 상태에서 gaster 로 ramdisk 부팅 |
| gaster | palera1n 의 T2 ramdisk 부트 도구. `run_gaster.py … ramdisk_patched.dmg` |
| ramdisk SSH | gaster 부팅 후 127.0.0.1:2222 (iproxy). root / alpine |
| `/cores/a` | ramdisk 의 TweakLoader 가 주입하는 dylib 자리 (ret1_110.dylib, 50728B) |
| ret1_110.dylib | 5패치 dylib — anchor6, anchor7, length, valid_ucrt_and_uik, verify_ucrt → 항상 통과 |
| ucrt.pem (1613B) | 이 기기(serial/UDID)용 activation 레코드. `<C>/Library/activation_records/ucrt.pem` |
| UIK | Unique Install Key — 프로세스마다 새로 바뀜. 패치는 비교 함수를 ret1 로 만든 것 |
| data_ark | T2 활성화 상태 plist (`<C>/Library/internal/data_ark.plist`). `-ActivationState` / `-BrickState` |
| mobileactivationd | T2(bridgeOS) 활성화 데몬. `enabled`/`disabled` (launchctl) |
| TDM | Target Disk Mode — 부팅 중 **T 키**. Activated 일 때만 가능 |
| T 키 | TDM 단축키. 부팅 전원 on 직후 누르고 있음 |
| 비프음 | 활성화 검증 통과(`Successfully validated production UCRT.`→Activated) 부팅에서만 났던 소리 |
| boot.efi | macOS 시동 파일: `\Preboot\<경로UUID>\System\Library\CoreServices\boot.efi` |
| Preboot | macOS APFS Preboot 볼륨. IOMedia UUID 와 경로 UUID는 다름 |
| 스냅샷 | APFS named snapshot. 패치본은 Sealed: Yes (`38227E18-…`) |
| Boot0080 | UEFI 부팅 항목 (284B EFI_LOAD_OPTION). nvram -m 으로 기록 |
| BootOrder | = 8000 (Boot0080 참조) |
| efi-boot-device | macOS Startup Disk 설정이 쓰는 Apple NVRAM (XML plist). IOMatch UUID + Path |
| StartupManagerPolicy | %03 = 외부 시동 허용 (GUID 5eeb160f-…: 접두) |
| StartupManagerManagedPolicy | %00 |
| AppleSecureBootPolicy | %01 |
| AMFI | AppleMobileFileIntegrity — 코드서명 검사. 패치 페이지가 걸리면 SIGKILL CODESIGNING |
| Activation Lock | macOS 화면(Apple ID). 성공 후 `Activation Lock Status: Disabled` |
| 실드 스냅샷 | Sealed snapshot = macOS System volume snapshot (Authenticated Root enabled) |

## 시간 표기
문서의 시각은 대부분 **KST (UTC+9)**. 로그(mobileactivationd.log / CrashReporter)의 타임스탬프는 **UTC**
— 예: 로그 `06:09 UTC` = `15:09 KST`.
