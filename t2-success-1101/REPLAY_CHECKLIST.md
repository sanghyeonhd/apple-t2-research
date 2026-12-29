# REPLAY CHECKLIST — 2026-12-27 성공을 그대로 따라하기

각 단계의 "통과 기준"을 만족 못 하면 다음 단계로 가지 말 것. 명령 상세는 `RUNBOOK.md`.

## 0. 초기화(Mac 지우기) + DFU
- [ ] 인터넷 복구 → 복구 지원(Recovery Assistant) → **Mac 지우기** → 자동 재시동(지구본)
- [ ] 결과: bridgeOS 11.0.1 유지, macOS 볼륨 없음, data_ark 새 컨테이너 47584581… (Unactivated/BrickState true),
      activation_records 없음, mobileactivationd enabled, /cores/a 51136
- [ ] `system_profiler SPUSBDataType | grep -c 0x1227` → **1**
- [ ] 호스트: `iproxy 2222 44 &`, `/tmp/t2ssh.exp` 준비 (있으면 재사용)

## 1. gaster → ramdisk → SSH
- [ ] (다른 기기) 자가진단: SystemVersion 11.0.1/24P6010 + 패치 전 바이트 0x77d4=ff4301d1f85f01a9 · 0x4e80=ff8305d1fc6f10a9 · 0x43934=e1020000
- [ ] `cd checkm9 && GASTER_TIMEOUT=900 .venv/bin/python -u ../gaster-build/run_gaster.py ../bin/palera1n-macos-x86_64 -r ../t2-analysis/ramdisk/ramdisk_patched.dmg -f -v` → RC 0
- [ ] USB 0x1227 → **0x8600**; remotectl: iBridge2,14 J152fAP 11.0.1 (24P6010)
- [ ] SSH 접속 OK (root@127.0.0.1 -p 2222, alpine)

## 2. 상태 확인 (지우기 직후 기대값)
- [ ] SystemVersion 11.0.1 / 24P6010
- [ ] data_ark: ActivationState=**Unactivated**, BrickState=**true** (container 47584581-… 이 기기)
- [ ] activation_records **없음**
- [ ] `launchctl print-disabled system | grep -i activation` → 출력 없음 (= enabled)
- [ ] `/cores/a` = 51136

## 3. 1차 — ret1 → Activated → 비프음
- [ ] `ret1_110.dylib` → `/cores/a` (50728B), `ldid -S /cores/a` → **LDID=0**
- [ ] `ucrt.pem` (1613B) → `<C>/Library/activation_records/ucrt.pem`
- [ ] `launchctl kickstart -k system/com.apple.mobileactivationd`
- [ ] log: `ret1 patched ok=5 fail=0`, `Successfully validated production UCRT.`, `Activation State: Activated`
- [ ] data_ark: **Activated / BrickState false**
- [ ] `launchctl disable system/com.apple.mobileactivationd` → disabled
- [ ] `sync; reboot` → **활성화 비프음** ✔

## 4. 영구화 — disk patch + snapshot
- [ ] (재진입) DFU 0x1227 → gaster → SSH
- [ ] `mount -u -w /`
- [ ] `dd` (경로 **`/cores/binpack/bin/dd`**) — 5곳:
  - [ ] `Fpad_2085.bin` → seek **273928** (0x42e08)
  - [ ] `Apad_736.bin` → seek **276048** (0x43650)
  - [ ] `len_4b.bin` → seek **276788** (0x43934)
  - [ ] `ret1_8b.bin` → seek **30676** (0x77d4)
  - [ ] `ret1_8b.bin` → seek **20096** (0x4e80)
  - (모두 `bs=1 conv=notrunc`)
- [ ] xxd: `20008052c0035fd6` (0x77d4, 0x4e80), `60020000` (0x43934)
- [ ] snapctl 업로드 → `/cores/binpack/usr/bin/ldid -Ssnapctl_ents.plist snapctl`
- [ ] `snapctl list` 로 그 기기의 **원래스냅샷 이름** 확보 (이 기기: com.apple.os.update-EFC6…)
- [ ] `snapctl create com.apple.os.update-PERSIST3` → rc=0
- [ ] `snapctl rename <원래이름> old-EFC6-B2` ; `snapctl rename com.apple.os.update-PERSIST3 <원래이름>`
- [ ] `snapctl list` → old-EFC6-BAK / old-EFC6-B2 / <원래이름>(패치본)
- [ ] `sync; reboot`
- [ ] DFU→gaster→SSH 후 xxd 재확인: **패치 유지** (20008052c0035fd6 …)

## 5. enabled → 최종
- [ ] `launchctl enable system/com.apple.mobileactivationd`
- [ ] `sync; reboot`
- [ ] DFU→gaster→SSH 확인:
  - [ ] data_ark **Activated** / BrickState false
  - [ ] print-disabled → **enabled**
  - [ ] log: `Successfully validated production UCRT.` → `Activation State: Activated`
- [ ] **TDM 단축키 진입 성공** ✔ → (TDM 안 될 땐: 활성화 상태인지부터 확인)


---
> **어디서 막히면**: RUNBOOK.md **§13 "실패 시에도 올바른 길로 — 판단/복구 트리"** 를 볼 것.
> (원칙: DFU→gaster→SSH 는다시 들어갈 수 있음. NVRAM·버전 조작으로 가지 말 것.)
> 검사 기록: AUDIT_REPORT.md

---

## 7. (2차) TDM 성공 후 대상디스크 복원 → Option/시동디스크 부팅 성공 체크리스트

- [ ] 복원 후 상태: data_ark Activated · mobileactivationd enabled · 패치 스냅샷 유지
- [ ] `nvram -x efi-boot-device` 로 **현재 Preboot IOMedia UUID** 와 **Path UUID** 읽기
- [ ] GUID 정책: `5eeb160f-…:StartupManagerPolicy=%03` · `…ManagedPolicy=%00` · `94b73556-…:AppleSecureBootPolicy=%01`
- [ ] `nvram -m BootOrder=8000`
- [ ] `python3 make_boot0080.py --preboot-uuid <UUID> --path-uuid <UUID>` → `nvram -m Boot0080=%01…` (284B)
- [ ] `ioreg` 에 Boot0080 284B(·300B) 존재 확인
- [ ] bridgeOS `nvram -p` 의 boot-args = amfi 3종 (macOS `nvram -p` 엔 안 보임)
- [ ] reboot → **비프음** → 시동디스크 → macOS 로그인
- [ ] 성공 후: Option(⌥) 시동 관리자 OK · `bless --info /` 경로 일치 · Snapshot Sealed: Yes · Activation Lock Disabled
