# EXECUTION SHEET — 같은 상황(맥 지우기 직후 + DFU)에서 바로 성공

**전제 상황**: Mac 지우기(초기화) 직후 · macOS 볼륨 없음 · bridgeOS **11.0.1 (24P6010)** · USB **0x1227 (DFU)** · 호스트 macOS
**이 시트**를 위→아래 순서대로 하면 된다. 배경 설명은 `RUNBOOK.md`, 검사표는 `REPLAY_CHECKLIST.md`, 막히면 `RUNBOOK.md §13`.
파일은 이 폴더의 `files/` 에 있다. 호스트 cwd = `/Users/deniallee/Desktop/apple-t2-research`

---

## -1. 초기화 — "Mac 지우기" (이 성공의 출발점)

> 지금이 "이미 Mac 지우기를 마친 직후"라면 이 절은 건너뛰고 §0 로 간다.
> 처음부터 한다면 이 절부터.

1. 대상 맥을 **인터넷 복구(지구본)** 로 부팅 → macOS 15 의 **복구 지원(Recovery Assistant)** 창이 뜬다.
2. 그 창에서 **"Mac 지우기"** 를 실행 → (확인) → 자동 재시동 → 다시 지구본(인터넷 복구).
   (macOS 15 복구 지원의 "Mac 지우기". ※ 디스크 유틸리티로 재포맷하는 것과 다름)
3. 그 결과 상태 (이번 성공에서 실측 — **이 값들이 되어야 §0 이후가 성립**):
   - SystemVersion: **11.0.1 (24P6010)** 그대로 (bridgeOS 는 유지)
   - **macOS 볼륨 없음**
   - data_ark **새 컨테이너** `47584581-603A-4C90-B4A9-12AD6CA7D44D`
     → `-ActivationState = Unactivated`, `-BrickState = true`,
        `-ProductVersion = 11.0.1`, `-BuildVersion = 24P6010`,
        `-uuidString = 28EEC7BD-EE31-47C8-9477-1B2F86BDCC61`
   - `<C>/Library/activation_records` **없음**
   - `mobileactivationd` → **enabled**
   - `/cores/a` = 51136B (ramdisk 내장)
4. 전원을 끄고 → **DFU(0x1227)** 로 진입 → §1 부터.

(참고: DFU Restore/idevicerestore 의 "erase" 를 쓴 것은 이 성공 레시피가 아니다. 이번은 macOS 복구의
 **"Mac 지우기"** 를 쓴 경우다. 다른 방식으로 초기화했다면 위 상태값과 먼저 대조할 것.)

---

## 0. 호스트 준비 (한 번)

```bash
cd /Users/deniallee/Desktop/apple-t2-research

# (a) 파일 무결성 확인
cd t2-success-1101/files && shasum -a 256 -c ../sha256.txt && cd ../..

# (b) iproxy / expect 스크립트
iproxy 2222 44 &
# /tmp/t2ssh.exp : RUNBOOK §2 의 내용 (spawn ssh -p 2222 root@127.0.0.1, pw alpine, $env(T2CMD) 실행)
# 없다면 RUNBOOK §2 를 복사해 만든다.

# (c) 1차 blitz 준비 (blitz exp 는 /tmp/blitz_cmds.txt 를 읽는다)
cp t2-success-1101/files/blitz_after_erase.exp /tmp/blitz.exp
cp t2-success-1101/files/blitz_cmds_after_erase.txt /tmp/blitz_cmds.txt
#  ⚠ 이 명령파일은 컨테이너 경로 47584581-… 가 하드코딩이다.
#     기기의 컨테이너가 다르면(§1의 2번에서 확인) sed 로 그 부분만 바꾼다.
```

---

## 1. DFU → gaster → ramdisk → SSH

```bash
system_profiler SPUSBDataType | grep -c 0x1227      # → 1 (DFU)
cd /Users/deniallee/Desktop/apple-t2-research/checkm9
GASTER_TIMEOUT=900 .venv/bin/python -u ../gaster-build/run_gaster.py \
  ../bin/palera1n-macos-x86_64 -r ../t2-analysis/ramdisk/ramdisk_patched.dmg -f -v
# → "Booting Kernel..." · RC 0 · USB 0x1227 → 0x8600
# → remotectl list 에 iBridge2,14 J152fAP 11.0.1 (24P6010)
```

SSH 로 들어가 컨테이너 확인 (한 ssh 세션에서, T2CMD 등으로):
```sh
cat /System/Library/CoreServices/SystemVersion.plist          # 11.0.1 / 24P6010 확인
for d in /private/var/containers/Data/System/*; do [ -f "$d/Library/internal/data_ark.plist" ] && echo $d; done
# → 여기서 나온 <C>.  이 기기는 47584581-603A-4C90-B4A9-12AD6CA7D44D
```

- 다르면: `sed 's/47584581-603A-4C90-B4A9-12AD6CA7D44D/<새UUID>/g' -i /tmp/blitz_cmds.txt`  (host)
- 초기 상태(기대): activation_records 없음 · mobileactivationd enabled · /cores/a 51136

---

## 2. 1차 — ret1 + ucrt → Activated → 비프음 (한 SSH 세션에서 일괄)

```bash
/usr/bin/expect -f /tmp/blitz.exp > /tmp/blitz_out.txt 2>&1
```
blitz 가 하는 일 (내용은 `/tmp/blitz_cmds.txt` 그대로):
1. `ret1_110.dylib` (50728B) → `/cores/a`, `/cores/binpack/usr/bin/ldid -S /cores/a` → **LDID=0**
2. `ucrt.pem` (1613B) → `<C>/Library/activation_records/ucrt.pem`
3. `launchctl kickstart -k system/com.apple.mobileactivationd` → **Activated**
4. `launchctl disable system/com.apple.mobileactivationd`
5. `sync; reboot`

확인:
- data_ark: `ActivationState=Activated`, `BrickState=false`
- 로그 `/private/var/mobile/Library/Logs/mobileactivationd/mobileactivationd.log.0`:
  `ret1 patched ok=5 fail=0` · `Successfully validated production UCRT.` · `Activation State: Activated`
- reboot 후 → **활성화 비프음** ✔

---

## 3. 다시 DFU → gaster → SSH 이고,영구화 — 디스크 패치 + 스냅샷

(호스트) **DFU 0x1227 로 다시 진입 → §1 의 gaster 를 다시 실행 → SSH**

디바이스 쉘에서:
```sh
mount -u -w /                                    # ← 없으면 dd 실패
DD=/cores/binpack/bin/dd                          # ★ /cores/binpack/usr/bin/dd 아님

$DD if=Fpad_2085.bin of=/usr/libexec/mobileactivationd bs=1 seek=273928 conv=notrunc
$DD if=Apad_736.bin  of=/usr/libexec/mobileactivationd bs=1 seek=276048 conv=notrunc
$DD if=len_4b.bin    of=/usr/libexec/mobileactivationd bs=1 seek=276788 conv=notrunc
$DD if=ret1_8b.bin   of=/usr/libexec/mobileactivationd bs=1 seek=30676  conv=notrunc
$DD if=ret1_8b.bin   of=/usr/libexec/mobileactivationd bs=1 seek=20096  conv=notrunc

xxd -p -s 30676 -l 8  /usr/libexec/mobileactivationd   # 20008052c0035fd6
xxd -p -s 20096 -l 8  /usr/libexec/mobileactivationd   # 20008052c0035fd6
xxd -p -s 276788 -l 4 /usr/libexec/mobileactivationd   # 60020000
```
(위 5개 파일도 디바이스에 올려야 한다 — 업로드는 **RUNBOOK §12** hex 청크 방식: hex → `xxd -r -p`.)

스냅샷(영구화):
```sh
# snapctl_arm64_ent(50632B) → /private/var/tmp/snapctl ; snapctl_ents.plist → /private/var/tmp/snapctl_ents.plist
cd /private/var/tmp
/cores/binpack/usr/bin/ldid -Ssnapctl_ents.plist snapctl        # 3 entitlements 부여
./snapctl list                         # → 이 기기의 원래스냅샷 이름 확인 (com.apple.os.update-<hash>)
./snapctl create com.apple.os.update-PERSIST3
./snapctl rename <원래스냅샷이름> old-EFC6-B2
./snapctl rename com.apple.os.update-PERSIST3 <원래스냅샷이름>
./snapctl list                         # old-EFC6-B2(백업) · <원래스냅샷이름>(패치본)
sync; reboot
```

---

## 4. 최종 — daemon enabled → reboot → 확인 → TDM

재부팅(0x8600) → **DFU → gaster → SSH** 후:
```sh
xxd -p -s 30676 -l 8 /usr/libexec/mobileactivationd    # 20008052c0035fd6 → 패치 유지 확인
launchctl enable system/com.apple.mobileactivationd
sync; reboot
```

DFU → gaster → SSH 로 확인:
- data_ark: **Activated** / BrickState false
- `launchctl print-disabled system` → **com.apple.mobileactivationd => enabled**
- 로그: `Successfully validated production UCRT.` → `Activation State: Activated`
- → **TDM 단축키(**부팅 중 T 키**)로 TDM 진입** ✔ (활성화 → 비프음 → TDM)

---

## 5. 판정 · 막히면

| 단계 | 통과 기준 |
|---|---|
| 1 | 0x1227→0x8600 · SSH · SystemVersion 11.0.1/24P6010 |
| 2 | LDID=0 · data_ark Activated · 로그 `ret1 patched ok=5` · **비프음** |
| 3 | xxd `20008052c0035fd6`/`60020000` · `snapctl create` rc=0 · rename 후 reboot → xxd 유지 |
| 4 | enabled + Activated + `Successfully validated…` · **TDM 성공** |

실패하면 **RUNBOOK.md §13 "실패 시에도 올바른 길로"** (증상→원인→복구 표) 를 볼 것.
- `dd` 는 `/cores/binpack/bin/dd`, hex 는 `xxd -r -p`, 스냅샷은 **이름 rename**.
- `/cores/a` 내장 51136B final_patch 는 실패(`Invalid UDID`) → 반드시 ret1_110(50728B).
- NVRAM·다운그레이드로 가지 말 것. DFU→gaster→SSH 는 언제든 다시 가능.


---

## 6. TDM 성공/대상디스크 복원 후 — Option(⌥)·시동디스크 부팅 복구

→ **`OPTION_BOOT_SUCCESS_RECIPE.md`** (17:43:51 성공 레시피). 요약: 현재 Preboot 로 맞춘 Boot0080(284B)+BootOrder=8000+efi-boot-device, 정책 3값(03/00/01), boot-args amfi 3종(bridgeOS), Sealed 스냅샷.


### 6-1. Option/시동디스크 부팅이 안 될 때 — 최종 해결 (성공 상태 세트)

자세히: `OPTION_BOOT_SUCCESS_RECIPE.md` · 다른 기기: `OPTION_BOOT_OTHER_MACS.md` · 덤프: `dumps/`

1. 상태: data_ark Activated · mobileactivationd enabled · 패치 스냅샷(Sealed)
2. `nvram -x efi-boot-device` → 현재 Preboot **IOMedia UUID** / **Path UUID** 읽기 (Revive·복원마다 바뀜)
3. 정책 3값 (`nvram -m`):
   `5eeb160f-45fb-4ce9-b4e3-610359abf6f8:StartupManagerPolicy=%03`
   `5eeb160f-…:StartupManagerManagedPolicy=%00`
   `94b73556-2197-4702-82a8-3e1337dafbfb:AppleSecureBootPolicy=%01`
4. `nvram -m BootOrder=8000`
5. `python3 make_boot0080.py --preboot-uuid <UUID> --path-uuid <UUID>` → `nvram -m Boot0080=%01…` 기록(284B)
   → `ioreg` 에 `Boot0080` 284B 확인
6. boot-args (bridgeOS) = amfi 3종 유지 → `sync; reboot` → **비프음** → 시동디스크 → macOS
