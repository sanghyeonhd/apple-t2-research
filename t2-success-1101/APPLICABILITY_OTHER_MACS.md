# 다른 맥북프로에 적용 가능한가 — 적용 조건 / 자가진단 / 미검증 범위

**작성:** 2026-12-27 · 이 성공은 bridgeOS **11.0.1 (24P6010)** 의 T2 Mac (iBridge2,14 J152fAP, MacBookPro16,1) 에서 나온 것.

---

## 0. 결론 (조건부 적용 가능)

**T2 Mac 이고, bridgeOS 11.0.1 (24P6010) 이고, `/usr/libexec/mobileactivationd` 의 해당 바이트가 이번 것과 같으면
같은 offset·payload 로 그대로 적용 가능하다.**

이번에 실측으로 확인된 것:
- **iBridge2,14** (MacBookPro16,1) 11.0.1 24P6010 → 이번 성공 전체(영구화+enabled+TDM)
- **iBridge2,3** (MacBookPro15,1) 11.0.1 24P6010 → 12/24 ret1 적용으로 Activated 성공 (동일 주소; 24P6010 의 mobileactivationd 는 11.0 24P6005 와 md5 동일)
- **iBridge2,14** 11.0 24P6005 → 12/24 ret1 5패치 성공
- **iBridge2,3** 8.4 21P4222 → **불가** (함수 주소가 다름 → 그 때는 별도 patch84b 사용)

⇒ 같은 bridgeOS 빌드면 **보드(iBridge2,x)가 달라도 mobileactivationd 바이너리(=주소)는 같다** 는 것이 요점.
(단 "영구화 스냅샷" 단계는 아직 iBridge2,14 11.0.1 에서만 실측 — 아래 §5)

---

## 1. 적용 전 자가진단 (필수 — 다르면 그 기기에서 offset 재분석)

DFU → gaster → SSH 로 들어가 (EXECUTION_SHEET §1) 아래를 확인:

```sh
cat /System/Library/CoreServices/SystemVersion.plist
#   → ProductVersion 11.0.1 / ProductBuildVersion 24P6010 이어야 함
ls -la /usr/libexec/mobileactivationd
xxd -p -s 30676 -l 8  /usr/libexec/mobileactivationd   # 패치 전이면 → ff4301d1f85f01a9
xxd -p -s 20096 -l 8  /usr/libexec/mobileactivationd   # → ff8305d1fc6f10a9
xxd -p -s 276788 -l 4 /usr/libexec/mobileactivationd   # → e1020000
```

| 확인 항목 | 이 성공의 값 | 다르면 |
|---|---|---|
| ProductVersion / Build | 11.0.1 / 24P6010 | **여기서 멈추고** 그 버전의 mobileactivationd 로 offset 재산출 |
| 0x77d4 8B (패치 전) | `ff4301d1f85f01a9` | 주소 다름 → 패치 금지 |
| 0x4e80 8B (패치 전) | `ff8305d1fc6f10a9` | 〃 |
| 0x43934 4B (패치 전) | `e1020000` | 〃 |
| (패치 후) 0x77d4/0x4e80 | `20008052c0035fd6` | 패치 적용 확인용 |
| (패치 후) 0x43934 | `60020000` | 〃 |

※ 이 3개 바이트 검사가 곧 "이 문서를 그대로 써도 되는가" 의 판정이다.
※ 확인 없이 offset·payload 를 그대로 dd 하지 말 것 (다른 버전이면 다른 함수를 덮어 써서 더 망가짐).

---

## 2. 기기마다 달라서 반드시 그 기기 값으로 바꿀 것

| 항목 | 이 기기 값 | 다른 기기에서 |
|---|---|---|
| data_ark 컨테이너 | `47584581-603A-4C90-B4A9-12AD6CA7D44D` | find: `for d in /private/var/containers/Data/System/*; do [ -f "$d/Library/internal/data_ark.plist" ] && echo $d; done` |
| data_ark uuidString | `28EEC7BD-…` | 초기화·기기마다 다름 (검사 안 함) |
| 스냅샷 이름 | `com.apple.os.update-EFC6C055…` | `snapctl list` 로 그 기기의 이름 사용, 그 이름으로 rename |
| ucrt (serial/UDID) | `ucrt.pem` 1613B (이 기기 serial C02CF0NRMD6W) | 그 기기 serial/UDID 로 만든 ucrt 가 원칙 (→ `refs/UCRT_BUILD.md`) |
| data_ark 컨테이너 경로를 쓰는 blitz 명령파일 | `blitz_cmds_after_erase.txt` 에 하드코딩 | `sed 's/47584581-…/<새UUID>/g'` 로 치환 |

→ **초기화 직후의 data_ark 컨테이너는 새 것으로 바뀐다.** (이번: erase 전 → erase 후 47584581-… 로 새로 생김)

**그대로 쓰는 것 (기기 독립)**: offset 5개, payload 파일들(Fpad_2085/Apad_736/ret1_8b/len_4b), ret1_110.dylib,
절차 순서(EXECUTION_SHEET), snapctl/entitlements.

---

## 3. ucrt 는 다른 기기에서 어떻게?

- 이번 성공에서는 1613B ucrt (이 기기용) 을 넣었다.
- 이 레시피는 **`valid_ucrt_and_uik`·`verify_ucrt` 를 ret1 패치로 "항상 통과"** 시키므로
  ucrt 내용 정합성(serial/UDID)에 대한 의존은 낮다. **단, 파일은 있어야 한다** (없으면 `no ucrt file` → 실패).
- 다른 기기에서 시도: 그 기기 값으로 만든 ucrt 가 있으면 그것을 쓰는 게 제일 안전.
  (`refs/UCRT_BUILD.md` / scripts/build_leaf*.py · oid101real.py 로 제작.)
- **미검증**: "다른 기기에서 남의(이 기기의) ucrt 로도 통과하는가" 는 실측 안 함 — 테스트 필요.

---

## 4. 다른 T2 모델 (적용 가능성 추정)

- 대상이 **T2 칩이 있는 Intel Mac** 인지 확인 (iBridge2,x). Apple Silicon(arm64e macOS, T2 없음) / T1(iBridge1,x) 은 이 레시피 대상 아님.
- T2 모델 예: MacBookPro15,1/15,2/15,3/15,4, **16,1**(이번), iMac Pro, Mac mini 2018, MacBook Air 2018/2019, iMac 2020 …
- **검증된 것**: iBridge2,14 (16,1) 11.0.1 / iBridge2,3 (15,1) 11.0.1·11.0 / iBridge2,14 11.0
- **미검증**: 위 표에 없는 iBridge2,x 모델 → **§1 자가진단(버전·바이트)을 통과하면 같은 offset 이므로 이론상 동일**
  (바이트가 같으면 성공 > 확률 높음; 다르면 멈춤)
- Apple Silicon·T1·비-T2 는 해당 없음.
- 같은 모델이라도 bridgeOS 버전이 다르면(11.0/11.0.1 외) 주소 다름 → 그 버전 기준으로 재분석.
  (Revive 를 하면 8.4→11.0.1 로 올라간 사례 있음 → 항상 버전 확인.)

---

## 5. 미검증 / 주의 (다른 기기에서 꼭 기록할 것)

- **영구화(스냅샷 rename) 단계는 이 iBridge2,14 11.0.1 에서만 실측**.
  · 다른 iBridge2,x 11.0.1 에서도 `snapctl list` 의 스냅샷 이름·`fs_snapshot_*` 동작이 같은지는 미확인 → 시도해 보고 기록.
- 다른 기기의 ucrt 정합성은 미검증 (§3).
- `snapctl` 의 entitlement (vfs.snapshot 등) 부여가 다른 기기에서도 먹히는지는 미확인(같은 bridgeOS 면 같을 것).
- 보드별 `bridgeOS` 빌드가 다르면 (예: 다른 모델에 다른 빌드) 위 주소·바이트가 다를 수 있음 → §1 자가진단 필수.
- 시리얼/ECID/UDID/컨테이너/스냅샷 이름은 모두 "그 기기에서" 확인할 것.

---

## 6. 요약 — 다른 MacBook Pro 에서 하는 순서

1. 그 기기를 **Mac 지우기** → DFU → gaster → SSH (EXECUTION_SHEET §-1~§1)
2. **§1 자가진단**: 11.0.1 (24P6010) + 바이트 3개 일치 → OK; 다르면 중단하고 재분석
3. 그 기기의 container `C` 확인 → blitz 명령파일의 container 치환 → §2 (1차 blitz) → 비프음
4. 다시 DFU → §3 (그 기기 스냅샷 이름으로 rename) → §4 enable → TDM
5. 모든 값은 `EXECUTION_SHEET.md` 그대로, §2 표의 "기기별로 바꾸는 것"만 바꾼다.


> **TDM 성공 후 Option/시동디스크 부팅을 다른 기기에서 → `OPTION_BOOT_OTHER_MACS.md`**
