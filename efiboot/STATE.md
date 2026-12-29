# 강제부팅(efi-boot-device) 이식 — 상태 스냅샷

최종 갱신: 2026-12-22 00:52 KST

## 목표
타깃 MacBookPro16,1 (T2, iBridge2,14) 이 외장 `Install macOS Catalina` 볼륨을
**키 입력 없이(Option 없이)** 부팅하게 하기 위해, 타깃 Mac NVRAM 에
`efi-boot-device` / `efi-boot-device-data` 를 이식한다.

## 핵심 확인된 사실
- 외장 `Install macOS Catalina` (HFS+) 는 **정상 blessed** (boot.efi 있음) — 호스트에서 확인.
- 호스트에서 `nvram -m` 으로 Mac NVRAM 읽기/쓰기 가능 (StartupManagerPolicy %00→%03, AppleSecureBootPolicy %02→%01 성공·영속 확인).
  - StartupManagerPolicy = %03 = 외부 시동 허용 (적용 완료)
  - AppleSecureBootPolicy = %01 = 중간 보안 (적용 완료)
- 타깃은 지금 PongoOS 셸(0x4141) 상태. SSH 는 DFU → `palera1n -f` 로 재진입 필요.
- 외장 연결 문제: WD Elements HDD + USB 허브/어댑터 경유 시 T2 pre-boot 미인식 추정.
  사용자가 USB-C↔Micro-B 케이블 구매함.

## 외장 식별자 (호스트 disk4s3)
- Volume UUID:      `D23888B8-7571-3ADF-A80A-7F98487C2D9D`
- Partition GUID:   `40B1D858-D702-4D1D-AABB-2C9D05F0C8B4`
- Partition 번호:   3
- Partition 시작:   1708086752 (512B 블록)
- Partition 크기:   30987856 (512B 블록)
- DeviceTreePath(호스트): `IODeviceTree:/PCI0@0/XHC1@14` (XHCI Pci 0x14)

## 생성된 이식 파일 (이 디렉터리)
- `efi-boot-device.plist`      — efi-boot-device 변수 값 (IOMatch UUID + MediaFilePath)
- `efi-boot-device-data.bin`   — efi-boot-device-data 장치 경로 (200B, short-form: HD + FilePath + End)
- `efi-boot-device-data.pct`   — 위의 %xx 이스케이프 문자열 (nvram -m 용)

## 이식 절차 (다음 세션에서 실행)
1. 사용자가 외장을 타깃 USB-C 포트에 **직결**(허브 금지, Micro-B 케이블).
2. 타깃 DFU 진입.
3. `cd /Users/deniallee/Desktop/apple-t2-research/checkm9`
   `GASTER_TIMEOUT=900 .venv/bin/python -u ../gaster-build/run_gaster.py ../bin/palera1n-macos-x86_64 -f -v`
   (SSH 루트ful 부팅, iproxy 2222 44 필요)
4. SSH(root/alpine)에서 Mac NVRAM 쓰기:
   - plist 쓰기:
     `nvram -m efi-boot-device='<efi-boot-device.plist 내용>'`
   - device-data 쓰기(바이너리): 
     `nvram -m -b efi-boot-device-data /tmp/efi-boot-device-data.bin`
     (또는 `nvram -m efi-boot-device-data=<efi-boot-device-data.pct 내용>` — %xx 지원 확인 필요)
   - 검증: `nvram -m efi-boot-device`, `nvram -m efi-boot-device-data`
5. `reboot` (SSH) → 타깃이 외장 installer 로 부팅되는지 확인.

## 주의/리스크
- `efi-boot-device-data` 는 **short-form**(HD 노드 + FilePath) 으로 생성함. 펌웨어가
  short-form 매칭(UEFI)을 지원하면 USB 토폴로지와 무관하게 HD 시그니처로 찾을 수 있음.
  안 되면 full-form(PciRoot(0)/Pci(0x14,0)/USB(...)+HD) 변형 시도.
- 타깃 펌웨어가 여전히 USB 를 못 열거하면(허브/HDD 지연) 어떤 경로 값이어도 실패.
  → USB-C 플래시 드라이브에 installer 재생성(호스트 `/Applications/Install macOS Catalina.app` 7.7GB 있음) 이 가장 확실한 대안.

## 이전 세션 재개 포인트
- `/Users/deniallee/Desktop/apple-t2-research/efiboot/STATE.md` (본 파일)
- 호스트 재부팅 후: Desktop `deepseek-web.command` 로 DSH 세션 재오픈
