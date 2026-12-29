# bridgeOS 11.0.1 성공 공식 — 전체 상세 기록 (Mac 초기화 시점 05:17 → TDM 성공 14:21 KST, 2026-12-27)

이 문서는 **초기화 직후부터 성공까지의 실제 작업을 시간순으로 빠짐없이** 적은 것이다.
다른 T2 맥북프로에서 그대로 재현할 수 있도록, 상태값·명령·결과·실패한 함정까지 적었다.
(기기: MacBookPro16,1 / A2141 1TB / iBridge2,14 J152fAP / bridgeOS 11.0.1 (24P6010) / macOS 볼륨 없음(지운 상태))

---

## A. 출발 상태 — "Mac 지우기" 직후 (2026-12-27 05:17 KST)

사용자: "지금 대상 맥을 mac지우기으로 초기화 한 상태에서 DFU을 활성화 시켰습니다"
→ USB `0x1227`(DFU) 확인. 기기는 macOS 볼륨이 지워진 상태, bridgeOS 만 남음.

이때 확인한 값 (DFU→ramdisk SSH 후):

| 항목 | 값 |
|---|---|
| SystemVersion | ProductVersion **11.0.1**, ProductBuildVersion **24P6010**, ProductName Bridge OS |
| data_ark 컨테이너 | `47584581-603A-4C90-B4A9-12AD6CA7D44D` |
| data_ark 값 | `-ActivationState = Unactivated`, `-BrickState = true`, `-BuildVersion = 24P6010`, `-ProductVersion = 11.0.1`, `-uuidString = 28EEC7BD-EE31-47C8-9477-1B2F86BDCC61`, `-PreSydroDataMigrationCompleted`, `-PreDawnDataMigrationCompleted` |
| activation_records | **없음** |
| mobileactivationd | **enabled** (disabled.plist 에 없음) |
| /cores/a | 51136B (ramdisk 내장 11.0 final_patch) |
| 컨테이너 목록 | `05644FD8-7D15-40EA-9A5E-7959DC14491F`, `A8702B74-547B-43B0-8FD7-89E7D16EBF62`, `47584581-…` |
| root | `/dev/disk1s1`, apfs sealed local read-only |

호스트 준비물(`/tmp`는 호스트 재시작 때 비워졌으므로 다시 만듦):
- `/tmp/t2ssh.exp` — expect 로 root@127.0.0.1:2222 (pw alpine) 접속, env `T2CMD` 실행
- `iproxy 2222 44` — (usbmux) 2222 → T2 44 포트
- 호스트의 `checkm9/.venv/bin/python`, gaster 빌드 등

---

## B. 05:17–05:33 — 1차 성공 (활성화 비프음이 났던 순간까지)

### B1. DFU → gaster → ramdisk → SSH

```bash
system_profiler SPUSBDataType | grep -c 0x1227        # 1 (DFU)
cd /Users/deniallee/Desktop/apple-t2-research/checkm9
GASTER_TIMEOUT=900 .venv/bin/python -u ../gaster-build/run_gaster.py \
  ../bin/palera1n-macos-x86_64 -r ../t2-analysis/ramdisk/ramdisk_patched.dmg -f -v
# → RC 0, "Booting Kernel..." ; USB 0x1227 → 0x8600
# iproxy 2222 44 ; ssh -p 2222 root@127.0.0.1 (alpine)
```
(참고: 이 커맨드의 `-k Pongo.bin` 은 hactivation 용 — 이번 성공 레시피엔 쓰지 않음.)

### B2. 상태 확인 (위 A 표)

확인 명령 예:
```sh
cat /System/Library/CoreServices/SystemVersion.plist
ls /private/var/containers/Data/System/
xxd -p -c 100000 .../47584581-.../Library/internal/data_ark.plist   # → 호스트에서 plistlib 디코드
launchctl print-disabled system | grep -i activation                  # (출력 없음 = enabled)
ls /cores/a                                                           # 51136
```

### B3. 일괄 적용 (한 SSH 세션에서 — gaster 후 SSH 는 1~2분내에 끊기고 지구본으로 넘어감)

blitz 스크립트(`blitz_after_erase.exp` + `blitz_cmds_after_erase.txt`) 로 한 번에:

1. **ret1_110.dylib (50728B) → `/cores/a`**
   - 호스트 파일을 hex 로 나눠 SSH 세션에 `printf '%s' '<hex>' >> /tmp/a.hex` × 26 (4000자 청크) → `xxd -r -p /tmp/a.hex > /cores/a`
   - `/cores/binpack/usr/bin/ldid -S /cores/a` → **LDID=0**
2. **ucrt.pem (1613B) → `<컨테이너>/Library/activation_records/ucrt.pem`**
   - `mkdir -p .../Library/activation_records`
   - `t2-analysis/certs/ucrt.pem` (1613B) 를 hex 청크로 올려 배치
3. **`launchctl kickstart -k system/com.apple.mobileactivationd`** → 3초 뒤 data_ark 확인
   - (kickstart 결과) data_ark: ActivationState=**Activated**, BrickState=**false**
4. **`launchctl disable system/com.apple.mobileactivationd`** → `print-disabled`: `"com.apple.mobileactivationd" => disabled`
5. **`sync; reboot`**

### B4. 결과
재부팅 → **활성화 비프음이 나고 활성화 부팅** (사용자 보고 05:33: "방금막 활성화 된 상태에서만 들리는 부팅음이 들렸습니다").
재부팅(복구모드 경유) 후 DFU→SSH 확인: data_ark Activated 유지, disabled 유지.

(이 1차 성공 직후 같은 내용으로 처음 문서를 작성했다가, 아래의 "부팅 후 비프음이 안 남" 문제로 이어짐.)

---

## C. 13:37–14:21 — "부팅할 때마다 자동" 문제 (#2) → 영구화 작업

사용자: "이게 한번 부팅되고 나서 … 활성화 상태일때 … 들리는 그게 안 들려요"
→ 1차 성공 이후 재부팅에서 상태가 유지되지 않는 문제. 조사 시작.

### C1. 13:37 상태 확인

- USB 0x8600, remotectl: `bridge-27 iBridge2,14 J152fAP 11.0.1`, 서비스: CSCRemoteSupportd + storage_mounter_proxy (복구모드).
- DFU→gaster→SSH: data_ark **Activated** / disabled 유지 (01차 성공 상태 그대로였음).

### C2. UIK 질문 → "ret 5번" (13:39–13:45)

- 질문: "ucrt 인증서가 uik 키값이랑 제대로 맞는지 확인 가능?"
  → leaf 공개키 `04ad0bee…` = `uik_pub_v3.pem` 과 일치. (경위: AKS `libaks_system_key_get_public(2,2)` 는 프로세스마다 다른 값 —
    04fd495f→04664249→04843f71→04ad0bee→0432d21e→0461f649; 같은 프로세스 안 2회는 동일. 고정 ucrt 로는 상시 일치 불가.)
- 사용자: "ret 1을 5번까지 해서" → 그때의 성공 로그 일치:
  **`ret1 patched ok=5 fail=0`** → `Successfully validated production UCRT.` → `Activation State: Activated`
  (5 = anchor6, anchor7, length 608, valid_ucrt_and_uik→ret1, verify_ucrt→ret1)
- 질문: "부팅 때마다 달라질텐데 그걸 캐치해서 자동으로 적용할 방법?" → #2 조사 시작.

### C3. 조사한 곳 (모두 부정적)

**launchd 계열**
- launchd 바이너리(`/sbin/launchd`)의 job 경로 문자열: `/System/Library/LaunchDaemons`, `/AppleInternal/Library/LaunchDaemons`(없음),
  `/System/Library/DeveloperModeLaunchDaemons`(존재, instruments/sysmond 2개) → 모두 sealed root.
- `/Library/LaunchDaemons` 는 있지만 `/Library` 가 `/` 와 같은 disk1s1(sealed) → 쓰기/영속 불가.
- `/private/var/db/com.apple.xpc.launchd/` → `disabled.plist`(우리가 쓰는 그것) + 빈 config/ 뿐. 추가 job 훅 없음.
- `/private/etc` 도 disk1s1 (sealed); `launchd.conf` 문자열도 launchd 에 없음.
- LaunchDaemons 97개 중 `/private/var` 를 쓰는 건 eligibilityd/remoted/bridgeOSUpdated 뿐 — 상태 파일 경로일 뿐.
- TweakLoader 주입 방식: `/cores/sbin/launchd` → `../payload`(palera1n 가짜 launchd), `/cores/dyld` 안에 `JB_TWEAKLOADER_PATH` 문자열.
  (ramdisk overlay 로 launchd/dyld 를 바꿔 끼우는 방식 → 정상부팅에는 못 씀.)
- `launchctl setenv TESTVAR hellopersist` → 같은 부팅에서 getenv 확인되나 **재부팅 후 빈 값** (비영속).

**스냅샷**
- 커스텀 arm64 툴 `snaplist`(fs_snapshot_list; attrlist.commonattr=ATTR_BULK_REQUIRED, buf 2048, loop) 로 목록:
  **`com.apple.os.update-EFC6C0553C2B4DD53B5F3925232B59173196FE1F772708B413FCBE0658C7245FA096943D5568F3D55A12BD671CA7D912`** (1개)
- `fs_snapshot_create`·`fs_snapshot_delete` → **rc=-1 errno=1 (EPERM)** (root, `mount -u -w /` 후에도 동일)
- `ldid -e` 로 엔타이틀 스캔 → `MSUEarlyBootTask`(apfs.revert-to-snapshot), `mobile_obliterator`(vfs.snapshot),
  `/sbin/fsck_apfs`(apfs.create-sealed-snapshot / revert-to-snapshot / vfs.snapshot) 발견.
- **해결**: 커스텀 `snapctl` 에 아래 entitlements 를 `ldid -S` 로 부여하면 snapshot create 성공 (rc=0):
  ```
  com.apple.private.vfs.snapshot = true
  com.apple.private.apfs.create-sealed-snapshot = true
  com.apple.private.apfs.revert-to-snapshot = true
  ```
  (파일: `snapctl_arm64_ent`, `snapctl.c`, `snapctl_ents.plist` — workspace)

**DYLD / AMFI**
- `launchctl setenv DYLD_INSERT_LIBRARIES /private/var/tmp/ret1test.dylib` → enable → bootstrap → kickstart
  → daemon 은 떴지만 unpatched 로 `handle_deactivate: UIK bumped/committed → Unactivated`, 로그파일(diag11.log) 없음 → **무효**.
- `launchctl enable` 후 바로 kickstart → "Could not find service …"; 
  `launchctl bootstrap system /System/Library/LaunchDaemons/com.apple.mobileactivationd.plist` (rc 0) 후에는 kickstart 가능.

### C4. 영구화 — 성공 (14:07–14:21)

#### C4-1. 디스크 패치

```sh
mount -u -w /
DD=/cores/binpack/bin/dd      # ★ 여기! /cores/binpack/usr/bin/dd 는 없다
$DD if=Fpad_2085.bin of=/usr/libexec/mobileactivationd bs=1 seek=273928 conv=notrunc
$DD if=Apad_736.bin  of=/usr/libexec/mobileactivationd bs=1 seek=276048 conv=notrunc
$DD if=len_4b.bin    of=/usr/libexec/mobileactivationd bs=1 seek=276788 conv=notrunc
$DD if=ret1_8b.bin   of=/usr/libexec/mobileactivationd bs=1 seek=30676  conv=notrunc
$DD if=ret1_8b.bin   of=/usr/libexec/mobileactivationd bs=1 seek=20096  conv=notrunc
```

| 파일 | 내용 | offset(hex) / dec |
|---|---|---|
| Fpad_2085.bin | FDR-LOCAL-V1 PEM 1504B + 0x00 패딩 → 2085B | 0x42e08 / 273928 |
| Apad_736.bin | anchor_root PEM 607B + 0x00 패딩 → 736B | 0x43650 / 276048 |
| len_4b.bin | `60 02 00 00` (=0x260=608) | 0x43934 / 276788 |
| ret1_8b.bin | `20 00 80 52 C0 03 5F D6` | 0x77d4 / 30676 |
| ret1_8b.bin | 동일 | 0x4e80 / 20096 |

검증 (이 값이 나와야 성공):
```sh
xxd -p -s 30676 -l 8 /usr/libexec/mobileactivationd   # 20008052c0035fd6
xxd -p -s 20096 -l 8 /usr/libexec/mobileactivationd   # 20008052c0035fd6
xxd -p -s 276788 -l 4 /usr/libexec/mobileactivationd  # 60020000
```

#### C4-2. 새 스냅샷 → 이름 교체 → 재부팅

```sh
# snapctl 은 이 부팅에서 다시 올려서 /private/var/tmp 에 있음 + ldid -S ents (매 부팅 재업로드)
/private/var/tmp/snapctl create com.apple.os.update-PERSIST3          # rc=0
/private/var/tmp/snapctl rename com.apple.os.update-EFC6… old-EFC6-B2   # 기존 스냅샷 백업
/private/var/tmp/snapctl rename com.apple.os.update-PERSIST3 com.apple.os.update-EFC6…
/private/var/tmp/snapctl list
#   → old-EFC6-BAK, old-EFC6-B2, com.apple.os.update-EFC6…(패치본)
sync; reboot
```

**중요**: booter 는 "최신 스냅샷"을 고르지 않고 **원래 이름(com.apple.os.update-EFC6…)의 스냅샷**을 사용한다.
→ 새 스냅샷을 그 이름으로 rename 해야 반영됨.
(재부팅 후 DFU→gaster→SSH 에서 위 xxd 바이트가 그대로면 성공. 이번엔 그렇게 확인됨.)

#### C4-3. daemon enabled → 최종 확인 (성공)

```sh
launchctl enable system/com.apple.mobileactivationd
sync; reboot
```
→ 재부팅 후 DFU→gaster→SSH:
- `data_ark`: ActivationState **Activated**, BrickState false (uuid 28EEC7BD…)
- `launchctl print-disabled system`: **com.apple.mobileactivationd => enabled**
- mobileactivationd 로그: **`Successfully validated production UCRT.` → `Activation State: Activated`**
- 그 후 **TDM 단축키로 TDM 진입 성공** (14:21 사용자 확인)

---

## D. 이번에 밟은 함정들 / 주의사항 (다시 실수하지 말 것)

1. **dd 경로** `/cores/binpack/bin/dd` (O). `/cores/binpack/usr/bin/dd` 는 없음 → 이 실수로 첫 시도가 전부 무효였음(조용히 실패).
2. **`xxd -r -p` 빠뜨림** — `printf '20008052C0035FD6' > ret1.bin` 은 text(16B)를 씀. 반드시 `| xxd -r -p` 로 binary 변환.
3. **스냅샷 이름** — 새 스냅샷을 만들고 기존 `com.apple.os.update-EFC6…` 이름으로 rename 해야 booter 가 선택.
4. **entitlements 없이** fs_snapshot_create/delete → EPERM.
5. **/private/var/tmp 는 부팅 때 비워짐** — snapctl/ents 등은 매 부팅 재업로드 + ldid 재서명.
6. **/cores/a** (ramdisk md0) 는 부팅마다 초기화 — 디스크 영구 패치는 snapshot 쪽.
7. `launchctl enable` 만 한 뒤 `kickstart` → “Could not find service…” (disabled job 은 등록 해제됨).
   → `launchctl bootstrap system /System/Library/LaunchDaemons/com.apple.mobileactivationd.plist` 또는 재부팅.
8. `launchctl setenv` 은 재부팅 후 사라짐 (비영속). DYLD_INSERT_LIBRARIES 는 이 bridgeOS 에서 무효.
9. 라・무디스크(`/cores/a`)의 ret1 패치는 재부팅이면 사라짐 → 1차 성공(비프음)만으론 다음 부팅에서 다시 리셋.
10. `/cores/binpack/usr/bin/ldid` 경로 (ldid -S /cores/a) — 있다.
11. gaster 후 SSH 세션은 1~2분 안에 끊기고 지구본(인터넷 복구)으로 넘어감 → 한 SSH 세션에서 일괄 처리해야 편함.
12. `tr`/`sort`/`timeout` 명령은 bridgeOS 에 없음 (busybox). 사용 불가.
13. host `/tmp` 는 호스트가 재시작되면 비워짐 (t2ssh.exp 등 다시 만들 것).
14. DFU 진입은 사용자 물리 조작(전원) 필요 — 재부팅/셧다운 후에는 0x8600 → 0x1227 로 다시.

---

## E. 파일 목록 (workspace `t2-analysis-84/`, `t2-analysis/`)

- `t2-analysis-84/ret1_110.dylib` (50728B) , `ret1_110.c` — ret1 5패치 dylib
- `t2-analysis/certs/ucrt.pem` (1613B) — ucrt
- `t2-analysis-84/Fpad_2085.bin`, `Apad_736.bin`, `ret1_8b.bin`, `len_4b.bin` — 디스크 패치 파이로드
- `t2-analysis-84/snapctl_arm64_ent` (50632B, entitlements 서명됨), `snapctl.c`, `snapctl_ents.plist`
- `t2-analysis-84/blitz_after_erase.exp`, `blitz_cmds_after_erase.txt` — 1차 적용 스크립트(hex 청크)
- `t2-analysis-84/RECIPE_AFTER_ERASE_1101.md` — 요약 레시피(이 문서가 상세)
- 스냅샷 이름: `com.apple.os.update-EFC6C0553C2B4DD53B5F3925232B59173196FE1F772708B413FCBE0658C7245FA096943D5568F3D55A12BD671CA7D912`
  - 현재 스냅샷 목록: `old-EFC6-BAK`, `old-EFC6-B2`(원본들), `com.apple.os.update-EFC6…`(패치본, 현재 부팅)

## F. 시간 요약

- 05:17 초기화 직후 DFU → 05:33 1차 성공(비프음)
- 13:37 "비프음 안 남" → 13:51~14:21 영구화 작업 → 14:21 TDM 성공
- 14:24 이 상세 기록 작성

---

## G. "UIK 공개키 영구화" 상세
→ `RECIPE_AFTER_ERASE_1101.md` 의 **부록 — "UIK 공개키 영구화" (매 부팅마다 자동 통과) 상세** 에 별도 정리.
(rq: UIK (AKS 2,2) 는 프로세스마다 바뀜 → valid_ucrt_and_uik·verify_ucrt 를 ret1 패치로 항상 통과 →
 그 5패치를 디스크+스냅샷으로 영구화 → 매 부팅 자동 통과 → daemon enabled → TDM 성공)

---

## H. 세션 대화록 (그대로)
→ `SESSION_20261227_0517_1421.md` (05:17~14:21 대화+작업 시간순 원문 발췌)
