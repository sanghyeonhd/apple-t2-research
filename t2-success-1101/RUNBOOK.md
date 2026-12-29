# T2 bridgeOS 11.0.1 성공 RUNBOOK — Mac 지우기 → 스냅샷 영구패치 → daemon enabled → TDM

**2026-12-27 실제 성공(기기: MacBookPro16,1 / A2141 1TB / iBridge2,14 J152fAP / bridgeOS 11.0.1 24P6010) 재현용 실행 매뉴얼.**
성공 당일의 시간순 전체 경위(실패 포함)는 `FULL_HISTORY.md`, 실패 복기는 `RETROSPECTIVE_WHY_FAILED.md` 참조.
※ 이전의 "Activated + mobileactivationd disabled 후 재부팅" 레시피는 **구식/폐기**.

---

## 0. 한눈에 (5단계)

| 단계 | 하는 일 | 통과 기준 |
|---|---|---|
| 0 | DFU(0x1227) 확인 | USB `0x1227` |
| 1 | gaster + ramdisk_patched.dmg → SSH | `0x8600`, `remotectl`에 iBridge2,14 11.0.1 |
| 2 | `ret1_110.dylib`→/cores/a + `ldid -S` | `LDID=0` |
| 3 | `ucrt.pem`(1613B) → `<컨테이너>/Library/activation_records/ucrt.pem`; `launchctl kickstart -k system/com.apple.mobileactivationd` → Activated → `launchctl disable` → reboot | 로그 `ret1 patched ok=5` · `Successfully validated production UCRT.` · data_ark **Activated / BrickState false** · **활성화 비프음** |
| 4 | 디스크 `/usr/libexec/mobileactivationd` 에 ret1 5패치 dd → xxd 검증 → **새 스냅샷 → 기존 이름(`com.apple.os.update-EFC6…`)으로 rename** → reboot | 재부팅 후에도 xxd `20008052c0035fd6` · `60020000` |
| 5 | `launchctl enable system/com.apple.mobileactivationd` → reboot | 로그 `Successfully validated production UCRT.` / `Activation State: Activated` · data_ark Activated · **enabled** · **TDM 단축키(**T 키**) 성공** |

---

## 1. 전제 / 필요 조건

- 대상: T2 Mac 중 **bridgeOS 11.0.1 (24P6010)** 인 기기 (이 성공의 패치 주소는 11.0/11.0.1 용)
- 상태: **Mac 지우기(초기화) 직후** — macOS 볼륨 없음, data_ark Unactivated/BrickState true, mobileactivationd enabled,
  activation_records 없음, `/cores/a` = 51136B(ramdisk 내장)
- 호스트: macOS + `checkm9/.venv` (python), `gaster-build/run_gaster.py`, `bin/palera1n-macos-x86_64`,
  `t2-analysis/ramdisk/ramdisk_patched.dmg`, iproxy, `expect`
- USB-C 케이블 (호스트 ↔ 타깃)
- DFU 진입은 **물리 조작** (사용자 수동; 이 문서의 범위 밖 — 우리가 확인하는 것은 `0x1227` 이다). 재부팅 후에는 0x8600 이므로 다시 DFU 로.
- ⚠ gaster ramdisk 부팅 후 SSH 는 **1~2분 안에 끊기고 지구본(인터넷 복구)으로 넘어감** → 한 SSH 세션에서 일괄 처리.

### 1-0. 초기화(맥 지우기) 단계 — 이 레시피의 출발점

- macOS 15 **인터넷 복구 → 복구 지원(Recovery Assistant) → "Mac 지우기"** → 확인 → 자동 재시동(지구본).
- 결과(실측): bridgeOS 11.0.1 유지 · macOS 볼륨 없음 · `data_ark` 새 컨테이너 47584581-… (Unactivated/BrickState true) ·
  activation_records 없음 · mobileactivationd enabled · /cores/a 51136.
- 그 다음 전원 끄고 **DFU(0x1227)** → §3 STEP0-1.
- ※ DFU Restore/idevicerestore 의 "erase" 는 이 성공 레시피가 아님.

### 지우기 직후 이 기기에서 확인된 실제 값 (기준 스냅샷)

| 항목 | 값 |
|---|---|
| SystemVersion | 11.0.1 / 24P6010 / Bridge OS |
| data_ark 컨테이너 | `47584581-603A-4C90-B4A9-12AD6CA7D44D` |
| data_ark | `-ActivationState = Unactivated`, `-BrickState = true`, `-BuildVersion = 24P6010`, `-ProductVersion = 11.0.1`, `-uuidString = 28EEC7BD-EE31-47C8-9477-1B2F86BDCC61` |
| activation_records | 없음 |
| mobileactivationd | enabled (disabled.plist 에 없음) |
| /cores/a | 51136B (11.0 final_patch, ramdisk 내장) |
| 컨테이너 목록 | `05644FD8-7D15-40EA-9A5E-7959DC14491F`, `A8702B74-547B-43B0-8FD7-89E7D16EBF62`, `47584581-…` |
| root | `/dev/disk1s1` apfs sealed read-only |

> **다른 기기에서 할 때**: 컨테이너 UUID 와 스냅샷 이름은 기기마다 다르다 → §7 참조.
>
> **파일 위치**: 이 성공 폴더에는 `files/` 아래에 위 파일들의 사본이 있다 (`files/ret1_110.dylib` 등). 문서 표의 이름은 `files/` 기준으로 읽으면 된다. 원본: `../t2-analysis-84/`, `../t2-analysis/certs/ucrt.pem`.
>
> **리뷰 노트(2026-12-27)**: RUNBOOK 의 해시 9개·offset(hex↔dec) 5쌍을 실제 파일과 대조해 전부 일치 확인. 추가 보완: §6 시작 전 DFU 안내, §6-4 참조 번호 수정(4.4→6-4), §12 hex 업로드 절차 부록 추가.

---

## 2. 필요한 파일 (이 성공 폴더 `files/` 기준) + SHA-256

| 파일 | 크기 | SHA-256 | 설명 |
|---|---|---|---|
| `ret1_110.dylib` | 50728 | 4aac046893336d2fc51ba94d5cb2545b9ac708ddc75533c0c45b9ed91e294945 | ret1 5패치 dylib (ramdisk 주입용) |
| `ucrt.pem` | 1613 | 9fa165a35bf9c5a8ea54b8e6ffb21ee6244e2b206dfe43a4282c99efa03b77bb | ucrt (이 기기용) |
| `Fpad_2085.bin` | 2085 | 4e5aeb6f7187c7ba896d2f45c477c1c4f27416801487ad8f24dd3f94a4e6553d | FDR-LOCAL-V1 PEM 1504B + 0x00 패딩 |
| `Apad_736.bin` | 736 | 1941c48dedccf38b7ad5305d42e465222d4e1c030a41c58667560c9ada9cd1c2 | anchor_root PEM 607B + 패딩 |
| `ret1_8b.bin` | 8 | 5103ba3de080c52a046485f800433848701faa49ab8f60241a80987ca249d7ac | `20 00 80 52 C0 03 5F D6` (mov w0,#1; ret) |
| `len_4b.bin` | 4 | b30aa58394978eac8c1062c6de848bc8ce47c4f438a5fc1879f1549c2d993e5f | `60 02 00 00` (=608) |
| `snapctl_arm64_ent` | 50632 | 443f60d9786004d8f341ebeb488bd386f58ee0368251721d78c8ba28af604a02 | snapshot 툴 (미서명 — §6-4 에서 ldid 서명) |
| `snapctl.c` | 1471 | 75020d161f7ee1a64e8647639a159833e177cc99510f5acb581cfee363b22b7d | 위 툴 소스 (fs_snapshot_list/create/delete/rename/revert) |
| `snapctl_ents.plist` | 359 | 2a9faa6772941661766598ee147030ede1c5536ba003bebf9d4d5afbdd5eda06 | entitlement |
| `blitz_after_erase.exp` | 390 | 4779eb532e8e4ed521a474e86a5614783e132909cefc374da3eada32a472862c | 1차 적용 일괄 expect 스크립트 |
| `blitz_cmds_after_erase.txt` | 106381 | a0b809274a655748adfcd9d88beffdcd3f43314662223deae122afa592a48f0e | 1차 적용 명령 목록 (컨테이너 경로 하드코딩 주의) |
| `ret1_110.c` | 5796 | f2fe571c7986f975d6d1f890cab28f75545e4e27020fa295d567c3f66cecf87a | ret1 dylib 소스 |

> SHA-256 이 다르면 그 파일은 쓰지 말고 다시 준비.

### 호스트 헬퍼

`/tmp/t2ssh.exp` (있으면 재사용; /tmp 는 호스트 재시작시 비워짐 → 사본 **`tmp_archive/t2ssh.exp`**):
```
#!/usr/bin/expect -f
set timeout 60
spawn ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o PreferredAuthentications=password -o PubkeyAuthentication=no -p 2222 root@127.0.0.1
expect -re "(?i)password:"
send "alpine\r"
expect -re {[#$] $}
send -- "$env(T2CMD)\r"
expect -re {[#$] $}
send "exit\r"
expect eof
```
사용: `T2CMD='...' /usr/bin/expect -f /tmp/t2ssh.exp`
(호스트에서 `iproxy 2222 44` 를 먼저 띄운다.)

---

## 3. STEP 0–1: DFU 확인 → gaster ramdisk → SSH

```bash
system_profiler SPUSBDataType | grep -c 0x1227      # 1 이어야 함
cd /Users/deniallee/Desktop/apple-t2-research/checkm9
GASTER_TIMEOUT=900 .venv/bin/python -u ../gaster-build/run_gaster.py \
  ../bin/palera1n-macos-x86_64 -r ../t2-analysis/ramdisk/ramdisk_patched.dmg -f -v
#  로그: "Booting Kernel..." → RC 0
#  USB: 0x1227 → 0x8600 ; remotectl list: iBridge2,14 J152fAP 11.0.1 (24P6010)
iproxy 2222 44 &        # (백그라운드)
# ssh root@127.0.0.1 -p 2222 (pw alpine)  ; 또는 위 t2ssh.exp
```
(참고: `-k Pongo.bin` 은 hactivation 용 — 이 성공 레시피엔 쓰지 않는다.)

---

## 4. STEP 2: 상태 확인 (기록해두기)

```sh
cat /System/Library/CoreServices/SystemVersion.plist        # 11.0.1 / 24P6010
ls /private/var/containers/Data/System/                     # 기기 컨테이너 목록
ls <C>/Library/activation_records                           # 없음 ← 지우기 직후
launchctl print-disabled system | grep -i activation        # (출력 없음 = enabled)
ls -la /cores/a                                             # 51136
```
`<C>` = `/private/var/containers/Data/System/47584581-603A-4C90-B4A9-12AD6CA7D44D` (이 기기)
data_ark 읽기:
```sh
xxd -p -c 100000 <C>/Library/internal/data_ark.plist
#  ← 이 hex 를 호스트 python: plistlib.loads(bytes.fromhex(hex)) 로 디코드 → Unactivated / BrickState true 확인
```

---

## 5. STEP 3: 1차 — ret1 적용 → Activated → 활성화 비프음

> 이 단계는 "**한 SSH 세션에서 연속**" (SSH 가 곧 끊김). blitz 스크립트(`blitz_after_erase.exp` + `blitz_cmds_after_erase.txt`)가 그대로 이 흐름이다:
> - `blitz_after_erase.exp` = ssh 로 접속 → `blitz_cmds_after_erase.txt` 명령을 한 줄씩 보내고 prompt 기다림.
> - 명령 파일은 4000자 hex 청크로 dylib/ucrt 를 업로드하는 부분이 들어 있다.

⚠ `/cores/a` 에 들어있는 ramdisk 내장 **51136B `final_patch` 는 verify_ucrt 패치가 없어** 넣어도 `Invalid UDID` 로 실패한다. 반드시 **`ret1_110.dylib` (50728B)** 로 교체할 것.

### 5-1. ret1_110.dylib → /cores/a
```sh
# (a) 호스트 → hex → device `xxd -r -p` 로 /cores/a  (또는 scp -O -P 2222)
xxd -r -p <hex> > /cores/a
/cores/binpack/usr/bin/ldid -S /cores/a
echo $?                 # → LDID=0
ls -la /cores/a         # 50728
```
### 5-2. ucrt
```sh
mkdir -p <C>/Library/activation_records
# ucrt.pem 1613B → <C>/Library/activation_records/ucrt.pem
ls -la <C>/Library/activation_records/ucrt.pem     # 1613
```
### 5-3. kickstart → Activated
```sh
launchctl kickstart -k system/com.apple.mobileactivationd
sleep 3
# /private/var/mobile/Library/Logs/mobileactivationd/mobileactivationd.log.0 를 확인:
#   ret1 patched ok=5 fail=0
#   dealwith_activation: Successfully validated production UCRT.
#   dealwith_activation: Activation State: Activated
# data_ark 재확인: ActivationState=Activated / BrickState=false
```
### 5-4. disable → reboot
```sh
launchctl disable system/com.apple.mobileactivationd
launchctl print-disabled system | grep -i activation     # => disabled
sync; reboot
```
### 결과 (통과 기준)
**활성화 비프음**이 나고 활성화 부팅. 이후 DFU→SSH 로 확인하면 data_ark Activated / disabled 유지.

---

## 6. STEP 4: 영구화 — 디스크 패치 + 스냅샷 (핵심)

> 이 STEP 전에 **다시 DFU(0x1227) → gaster → SSH** 로 들어와야 한다. (STEP 3 의 reboot 로 기기는 0x8600(복구모드/지구본) 상태)
> 이때 들어가면 `/cores/a` 는 다시 51136B(ramdisk 기본값)이고 data_ark 는 Activated+disabled 상태 그대로다. (STEP 3 의 효과 유지)

### 6-1. root 를 쓰기 가능으로
```sh
mount -u -w /            # err 없음 (이걸 안 하면 아래 dd 가 실패)
```

### 6-2. `/usr/libexec/mobileactivationd` 에 5패치 dd

**dd 경로는 `/cores/binpack/bin/dd`** (`/cores/binpack/usr/bin/dd` 는 없다 → 조용히 실패하니 주의)

```sh
DD=/cores/binpack/bin/dd
$DD if=Fpad_2085.bin of=/usr/libexec/mobileactivationd bs=1 seek=273928 conv=notrunc
$DD if=Apad_736.bin  of=/usr/libexec/mobileactivationd bs=1 seek=276048 conv=notrunc
$DD if=len_4b.bin    of=/usr/libexec/mobileactivationd bs=1 seek=276788 conv=notrunc
$DD if=ret1_8b.bin   of=/usr/libexec/mobileactivationd bs=1 seek=30676  conv=notrunc
$DD if=ret1_8b.bin   of=/usr/libexec/mobileactivationd bs=1 seek=20096  conv=notrunc
```

| 패치 | 파일 | offset hex | offset dec | byte |
|---|---|---|---|---|
| anchor6 (FDR-LOCAL-V1 PEM 2085B) | Fpad_2085.bin | 0x42e08 | 273928 | …2085B |
| anchor7 (anchor_root PEM 736B) | Apad_736.bin | 0x43650 | 276048 | …736B |
| length 608 | len_4b.bin | 0x43934 | 276788 | `60 02 00 00` |
| valid_ucrt_and_uik → ret1 | ret1_8b.bin | 0x77d4 | 30676 | `20 00 80 52 C0 03 5F D6` |
| verify_ucrt → ret1 | ret1_8b.bin | 0x4e80 | 20096 | `20 00 80 52 C0 03 5F D6` |

### 6-3. 검증 (이 값이 안 나오면 중단)
```sh
xxd -p -s 30676 -l 8  /usr/libexec/mobileactivationd   # 20008052c0035fd6
xxd -p -s 20096 -l 8  /usr/libexec/mobileactivationd   # 20008052c0035fd6
xxd -p -s 276788 -l 4 /usr/libexec/mobileactivationd   # 60020000
```

### 6-4. 스냅샷 생성 → 이름 교체 (← 이게 "영구화")

**이 부분이 성공의 열쇠**: booter 는 "최신 스냅샷"을 고르지 않고 **원래 이름의 스냅샷(`com.apple.os.update-EFC6…`)** 을 쓴다
→ 우리 스냅샷을 그 이름으로 rename 해야 반영된다. 스냅샷 조작은 **entitlement 없으면 EPERM** → ldid 로 부여.

1. `snapctl_arm64_ent` (50632B) 를 device `/private/var/tmp/snapctl` 로 업로드, `snapctl_ents.plist` 도.
   (업로드 방법은 §12 와 동일: hex 청크 → `xxd -r -p`. `snapctl_arm64_ent` 는 미서명 → 다음 2번에서 ldid.)
2. entitlement 서명:
```sh
cd /private/var/tmp
/cores/binpack/usr/bin/ldid -Ssnapctl_ents.plist snapctl   # entitlements: vfs.snapshot / apfs.create-sealed-snapshot / apfs.revert-to-snapshot
```
3. 스냅샷 목록 확인:
```sh
/private/var/tmp/snapctl list
#  ← 이 기기의 실제 이름을 확인해서 아래에서 그 이름을 쓴다 (이 기기는 com.apple.os.update-EFC6C0553C2B4DD53B5F3925232B59173196FE1F772708B413FCBE0658C7245FA096943D5568F3D55A12BD671CA7D912)
```
4. 생성·이름 교체:
```sh
/private/var/tmp/snapctl create com.apple.os.update-PERSIST3          # rc=0
/private/var/tmp/snapctl rename <원래스냅샷이름> old-EFC6-B2
/private/var/tmp/snapctl rename com.apple.os.update-PERSIST3 <원래스냅샷이름>
/private/var/tmp/snapctl list     # 이 기기 최종: old-EFC6-BAK, old-EFC6-B2, <원래스냅샷이름>(패치본)
#   ※ 새 기기에서 처음 한 번이면 백업은 1개만 생긴다 (백업 이름은 임의로 정하면 됨).
sync; reboot
```
5. 재부팅 후 DFU→gaster→SSH 로 §6-3 의 xxd 재확인 → 패치 유지(=`20008052c0035fd6`).

### 6-5. daemon enabled → 최종 확인
```sh
launchctl enable system/com.apple.mobileactivationd
sync; reboot
```
→ DFU→gaster→SSH 후:
- `data_ark`: ActivationState **Activated** / BrickState false (uuid 28EEC7BD…)
- `launchctl print-disabled system`: **com.apple.mobileactivationd => enabled**
- mobileactivationd 로그: **`Successfully validated production UCRT.`** → `Activation State: Activated`
- **TDM 단축키(**부팅 중 T 키**)로 TDM 진입 성공**

---

## 7. 다른 기기에서 재현할 때 (반드시 바꿔야 하는 것)

> 상세: **`APPLICABILITY_OTHER_MACS.md`** (적용 조건 · 자가진단 바이트 · 미검증 범위)
> 자가진단(필수): SystemVersion **11.0.1 / 24P6010** + 패치 전 xxd 3값
> `0x77d4=ff4301d1f85f01a9`, `0x4e80=ff8305d1fc6f10a9`, `0x43934=e1020000` 가 아니면 멈추고 offset 재분석.

- **container UUID**: 기기마다 다름 → `ls /private/var/containers/Data/System/` 로 data_ark 있는 것 찾기
  (`…/Library/internal/data_ark.plist` 가 있는 컨테이너).
- **스냅샷 이름**: 기기마다 다름 → `snapctl list` 로 그 기기의 `com.apple.os.update-<hash>` 를 읽어서 그대로 사용.
  (이 문서의 `com.apple.os.update-EFC6…` 는 이 기기의 값.)
- **ucrt**: 이 기기의 serial/UDID 기반 1613B. 다른 기기면 그 기기용 ucrt 를 준비(빌드)해야 한다.
  (UCRT_BUILD.md 참조. 단 verify_ucrt 를 ret1 로 패치하므로 내용 정합성은 덜 민감 — 그래도 파일은 있어야 함.)
- **bridgeOS 버전**이 11.0.1 (24P6010) 이면 그대로; 다르면 함수 주소가 달라 패치 무효.
- **serial/ECID/UDID** 는 기기별 (= ucrt 10.1 필드). 이 문서의 값은 이 기기 것임.
- data_ark uuidString / container uuidString 등은 기기·초기화마다 다름.

---

## 8. 문제 해결 (증상 → 원인 → 조치)

| 증상 | 원인 | 조치 |
|---|---|---|
| dd 후 xxd 가 예전 바이트 | dd 경로 틀림(`/cores/binpack/usr/bin/dd` 없음) | `/cores/binpack/bin/dd` 사용 |
| kickstart 후 `Invalid UDID` | `/cores/a` 가 51136B final_patch (verify_ucrt 패치 없음) | ret1_110.dylib 50728B 로 교체 + ldid |
| xxd 가 `32303030…`(ASCII) | `xxd -r -p` 빠뜨림 | 반드시 hex → binary |
| snapshot create EPERM | entitlement 없음 | ldid -Ssnapctl_ents.plist (3키) |
| 스냅샷 만들고 reboot 했는데 패치 안 보임 | booter 는 최신 스냅샷을 안 씀 | 새 스냅샷을 원래 이름으로 rename; 기존은 rename 백업 |
| launchctl kickstart → "Could not find service" | disabled job 은 등록 해제됨 | `launchctl bootstrap system /System/Library/LaunchDaemons/com.apple.mobileactivationd.plist` 또는 reboot |
| 도구 사라짐 | /private/var/tmp 는 부팅마다 비움 | 매 부팅 재업로드 + ldid |
| /cores/a 가 51136 | 부팅마다 md0 초기화 | ramdisk 용일 뿐; 영구는 disk+snapshot |
| SSH 안 됨 (0x8600) | ramdisk 부팅 상태 아님 | DFU 다시 → gaster |
| gaster 후 SSH 1~2분 후 끊김 | 사양 | 한 세션에서 일괄(blitz 스크립트) |
| `tr`/`sort`/`timeout` 없음 | busybox | 다른 도구로 대체 |
| /tmp 비어 있음 (호스트) | 호스트 재시작 | t2ssh.exp·iproxy 다시 준비 |

---

## 9. UIK 공개키 "영구화" 상세 (이번 성공의 핵심 원리)

### UIK 는 프로세스마다 바뀐다
- `dealwith_activation` → `valid_ucrt_and_uik(leaf)` → `libaks_system_key_get_public(2,2)` (committed UIK) 와
  `SecCertificateCopyKey(ucrt)` `isEqualToData` 비교.
  불일치 → "UCRT public key does not match UIK public key" → 실패 → handle_deactivate.
- 관측: (2,2) UIK = `04fd495f… → 04664249… → 04843f71… → 04ad0bee… → 0432d21e… → 0461f649…`
  (호출(프로세스)마다 다름; 같은 프로세스 안 2회는 동일; (1,1)은 안정)
  → 고정 ucrt 로는 매번 통과 불가.
- 그래서: **ret1 5패치**로 `valid_ucrt_and_uik` (0x1000077d4) · `verify_ucrt` (0x100004e80) → `mov w0,#1; ret`
  → UCrt/UIK 비교를 항상 통과. (`ret1 patched ok=5 fail=0`)

### 1차 vs 2차
- **1차(비프음)**: 위 패치가 **ramdisk 메모리**(`/cores/a` → TweakLoader 주입)에만 → 재부팅하면 사라짐.
- **2차(영구화)**: 같은 5패치를 **디스크 `/usr/libexec/mobileactivationd`** 에 기록 + **스냅샷으로 고정**.
  → 껐다 켤 때마다(=매 부팅 mobileactivationd 기동 때) 패치된 바이너리가 로드돼 UIK 가 새로 만들어져도 자동 통과.
  = "부팅마다 자동으로 UIK 공개키와 ucrt 공개키를 일치시켜 주는 작업"

### 확인 포인트 / 주의
- 재부팅 후 xxd: 0x77d4·0x4e80 = `20008052c0035fd6`, 0x43934 = `60020000` (스냅샷 패치 반영)
- 로그 `Successfully validated production UCRT.` ; data_ark Activated ; daemon **enabled** (1차 땐 disabled)
- 이건 UIK 키 자체를 영구화한 게 아니라 **UIK 비교·verify 를 항상 통과시키는 패치의 영구화**.
  `libaks_system_key_operate(2,1)` (UIK commit/bump) 경로는 건드리지 않음.

---

## 10. 성공 시점의 스냅샷 상태 (참고)

- 초기: `com.apple.os.update-EFC6C0553C2B4DD53B5F3925232B59173196FE1F772708B413FCBE0658C7245FA096943D5568F3D55A12BD671CA7D912`
- 거친 이름들: `old-EFC6-BAK`, `old-EFC6-B2` (원본 백업), `com.apple.os.update-EFC6…` (패치본, 현재 부팅)
- 성공 후: `launchctl print-disabled system` → com.apple.mobileactivationd => **enabled**
- 성공 후: data_ark → **Activated**, BrickState **false**

---

## 11. 이 성공의 세션 대화록 (그대로)

→ **`SESSION_LOG_20261227.md`** : 2026-12-27 05:17(초기화 직후) ~ 14:21(TDM 성공) 동안의
사용자 발화·어시스턴트 답변·그때마다 실행한 작업(툴 콜 description/command)을 시간순 그대로 옮긴 기록.

---

## 12. 부록 A — 파일 밀어넣기(hex 청크) 방법 + blitz

실제 성공 때 사용한 업로드 방법: ssh 세션 안에서 hex 문자열을 4000자 청크로 `printf '%s' '<hex>' >> /tmp/x.hex` 로 붙이고 → `xxd -r -p /tmp/x.hex > <대상파일>`.
(scp 도 시도했으나 멈추는 경우가 있었다 → hex 청크가 확실.)

### 호스트에서 명령 파일 만들기 (예: ret1_110 → /cores/a)
```python
import binascii
h = binascii.hexlify(open('files/ret1_110.dylib','rb').read()).decode()
cmds = [': > /tmp/a.hex']
for i in range(0, len(h), 4000):
    cmds.append("printf '%s' '" + h[i:i+4000] + "' >> /tmp/a.hex")
cmds.append('xxd -r -p /tmp/a.hex > /cores/a; chmod 755 /cores/a; '
            '/cores/binpack/usr/bin/ldid -S /cores/a; echo LDID=$?; ls -la /cores/a')
open('/tmp/cmds.txt','w').write('\n'.join(cmds)+'\n')
```

### expect 루프 (blitz_after_erase.exp 와 같음)
```
#!/usr/bin/expect -f
set timeout 120
spawn ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o PreferredAuthentications=password -o PubkeyAuthentication=no -p 2222 root@127.0.0.1
expect -re "(?i)password:"
send "alpine\r"
expect -re {[#$] $}
set fh [open "/tmp/cmds.txt" r]
while {[gets $fh line] >= 0} {
  send -- "$line\r"
  expect -re {[#$] $}
}
close $fh
expect eof
```
실행: `/usr/bin/expect -f /tmp/blitz.exp | tee /tmp/blitz_out.txt`

- `files/blitz_cmds_after_erase.txt` — 05:33 1차 성공 때 쓴 명령 목록 **전체** (ret1 dylib+ucrt 업로드, ldid, kickstart, disable, reboot 포함).
  ⚠ 이 파일에는 **컨테이너 경로 `…/47584581-…/` 가 하드코딩**되어 있다 → 다른 기기는 그 부분을 그 기기의 container uuid 로 바꿔 쓸 것.
- 파일이 제대로 올라갔는지는 xxd 로 확인: `xxd -p -s 30676 -l 8 /usr/libexec/mobileactivationd` 등.

### 전체 검토 체크리스트
- [x] SHA-256 9개 = 실제 파일과 일치
- [x] offset hex ↔ dec 정합 (0x42e08=273928, 0x43650=276048, 0x43934=276788, 0x77d4=30676, 0x4e80=20096)
- [x] 단계 순서: DFU→gaster→SSH → ret1+ucrt→kickstart→disable→reboot → DFU 다시→mount -u -w / → dd 5 → xxd → snapctl(entitlement)→create→rename→reboot → enable→reboot → TDM
- [x] 각 단계 "통과 기준" 명시
- [x] 컨테이너/스냅샷/ucrt 는 기기별 → §7


---

## 13. 실패 시에도 올바른 길로 — 판단/복구 트리

**원칙: DFU(0x1227) → gaster → ramdisk SSH 는 언제든 다시 들어갈 수 있다** (볼륨 상태와 무관 — Pongo 로 부팅).
무엇이 잘못됐는지 확인 → 아래 표대로 되돌린다. **추측으로 NVRAM/버전을 건드리지 말 것** (그게 실패의 큰 부분).

| 멈춘 지점 | 확인 | 올바른 복구 |
|---|---|---|
| DFU 0x1227 안 보임 | `system_profiler … 0x1227` / 0x8600 | 전원 10초 → DFU 콤보 다시. 0x8600 은 DFU 아님 |
| gaster 후 SSH 안 됨 | 0x8600? iproxy 살아있나? | DFU 다시 → gaster 재시도. `iproxy 2222 44` 다시(호스트 재시작 때 죽음); `/tmp/t2ssh.exp` 재준비 |
| SSH 1~2분내 끊김 | 0x8600→지구본 | 정상 사양. 한 SSH 세션에 명령 몰아서(blitz). 다시 DFU→gaster |
| `kickstart` → "Could not find service" | `print-disabled system` 에 disabled | `launchctl bootstrap system /System/Library/LaunchDaemons/com.apple.mobileactivationd.plist` (rc0) → kickstart; 또는 reboot |
| kickstart 후 state Unactivated | 로그에 Invalid UIK/UCRT / Invalid UDID | STEP3 다시. `/cores/a` 가 ret1_110(50728B) + `ldid -S` 인지 확인 |
| dd 후 xxd 그대로 | dd 경로/seek | `/cores/binpack/bin/dd` 로 다시. seek 값 (§6-2 표). `mount -u -w /` 확인 |
| xxd 가 `32303030…` (ASCII) | 바이너리 대신 텍스트 | `xxd -r -p` 로 hex→binary 다시 |
| snapshot create EPERM | entitlement | `/private/var/tmp` 재업로드 → `ldid -Ssnapctl_ents.plist snapctl` (3키) |
| 스냅샷 후 reboot 해도 패치 안 남음 | `snapctl list` 이름 | 스냅샷을 **원래 이름으로 rename** 했는지 (§6-4) |
| reboot 후 부팅 실패(복구모드 등) | | DFU→gaster→SSH 는다시 가능. **원복** = 스냅샷 이름 되돌리기: `snapctl rename <패치본> <임시>` → `snapctl rename old-EFC6-B2 <원래스냅샷이름>` → reboot (old-EFC6-BAK 도 백업) |
| enable 후 reboot → Unactivated | 패치가 아직 안 살아있음 | STEP4(디스크 dd + 스냅샷)부터 다시. (STEP3 의 ret1 을 ramdisk 에서 다시) |
| 상태가 엉킴 | | 다시 "Mac 지우기" → STEP 0 부터 (거의 출발점으로 돌아감) |
| reboot 후 비프음이 안 남 | 활성화 상태? | active 면 expected: daemon enabled + patch 영속. 아니면 STEP3/4 확인 |

### 하지 말 것 (실패로 이어졌던 길)
- NVRAM/버전(다운그레이드·SystemVersion falsify·kernelcache patch) 부터 건드리지 말 것.
- disabled 로 "상태 유지"를 성공으로 착각하지 말 것 (그건 검증 회피).
- EPERM → "불가능" 단정 금지 (entitlement 확인).


---

## 14. data_ark 상태 읽기 (호스트 python 헬퍼)

```bash
# device 에서 hex 로 받기
T2CMD='xxd -p -c 100000 <C>/Library/internal/data_ark.plist' /usr/bin/expect -f /tmp/t2ssh.exp > /tmp/ark.txt 2>&1
```
```python
# 호스트에서: /tmp/ark.txt 의 HEXSTART.. 사이 hex 를 plistlib 로 디코드
import re, plistlib
s=open('/tmp/ark.txt').read()
h=re.sub(r'[^0-9a-f]','', s.split('HEXSTART')[-1].split('HEXEND')[0])
print(plistlib.loads(bytes.fromhex(h)))
# → {'-ActivationState': 'Activated', '-BrickState': False, '-BuildVersion': '24P6010', …}
```
(같은 방법: xxd -p 로 뽑아 hex→bytes→plistlib.)

## 15. 2차 전수조사(누락 점검) 결과 — 2026-12-27 15:0x

- SESSION_LOG 의 14:00~14:21 실제 최종 성공 명령들을 RUNBOOK §6/§9/§12 와 대조 → 누락 없음.
- 추가로 발견해 채운 것: `final_patch 51136 는 Invalid UDID` 경고(§5, §8), DFU 진입은 수동(범위밖) 명시(§1),
  snapctl 업로드가 §12 방식임을 명시(§6-4), 백업 스냅샷 수가 기기마다 다른 점(§6-4),
  data_ark 상태를 읽는 호스트 hex→plistlib 헬퍼(§14).
- 검사: sha256 전수 일치, offset 정합, 파일 존재, 문서 간 주요 값 일치 (AUDIT_REPORT.md 참조).


---

> **2차 성공(대상디스크 복원 후 Option/시동디스크 부팅) → `OPTION_BOOT_SUCCESS_RECIPE.md` · 경위 `FIX_OPTION_BOOT_AFTER_TDM.md` · 다른 기기 `OPTION_BOOT_OTHER_MACS.md`**
