# 최종 방어 조합 — 자동업데이트·복구모드 무한반복·DFU 불가 대비

목표: 15.7.4(24G517) 성공 상태를 지키고, 어떤 사고가 나도 **DFU 없이** 되돌릴 수 있는 계층 방어를 갖춘다.
(전제: 지금 16인치 = Sequoia 15.7.4 성공 부팅 · bridgeOS 11.0.1 24P6010 · data_ark Activated · 패치됨)

---
## Layer 1 — 업데이트 차단 (가장 싸고 가장 중요)

```bash
sudo softwareupdate --schedule off

sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticCheckEnabled -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticDownload -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate CriticalUpdateInstall -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticallyInstallMacOSUpdates -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate ConfigDataInstall -bool false
```
- 시스템 설정 → 일반 → 소프트웨어 업데이트 → **자동 업데이트 모두 OFF**
- Tahoe 업그레이드 알림 / "지금 업데이트" 절대 안 누르기 — 이번 사고의 원인
- **업데이트가 bridgeOS 를 바꾸면 우리 패치(24P6010 기준)가 무효** → 부팅 불가
- /Applications 의 `Install macOS Tahoe.app` 는 지우거나 다른 볼륨으로
- 참고: macOS 업데이트만으로도 Preboot UUID/스냅샷이 바뀌어 boot entry 어긋남 (Tahoe 때 겪음)

## Layer 2 — bootguard LaunchDaemon (macOS 안에서 자동복구) [설치: `bootguard/`]

- 부팅 때 + 5분마다: efi-boot-device(503E75A5)/efi-boot-device-data/Boot0080(%10[%12%0e) 등을 성공값과 비교
- 다르면 golden 으로 되쓰고, **`bless --setBoot --volume /`** 로 공식 재-bless (blessed snapshot 포인터)
- 로그: /var/log/t2bootguard.log / 검사: `sudo bash /usr/local/etc/t2bootguard/bootguard.sh --check`
- 설치: `sudo bash install.sh`
- 한계: **macOS 가 부팅 못 하면(복구모드) 못 돈다** → Layer 3 필요

## Layer 3 — 프리부트 방어 (macOS 보다 먼저) — 가장 강력
### 3-a. OpenCore NVRAM Write (+ BootProtect)
- config.plist `NVRAM → Add`: 7C436110…(efi-boot-device, efi-boot-device-data) · 8BE4DF61…(Boot0080, BootOrder) ·
  A5CE328C…(Boot0080) = 성공값 (data, base64) · `NVRAM → Delete` 같은 키
- `Misc → Security → BootProtect = Bootstrap` (+ RequestBootVarRouting) → **OpenCore 부팅옵션을 NVRAM reset 에도 유지**
- → macOS 가 안 떠도(복구모드) 매 부팅 전에 항목을 성공값으로 되돌림
- 필요 조건: 시작 보안 **"보안 없음"** (AppleSecureBootPolicy 0x00) + 외부 부팅 허용.
  바꾸기 전에 %01/%03 기록.
- 상세: `ASTRA_DFU_ELIMINATION_PROMPT.md`, `ASTRA_OPENCORE_TAHOE_ATTEMPT_PROMPT.md`

### 3-b. RefindPlus + `sync_trust` (T2 Chain-of-Trust 완화)
- rEFInd 포크 (RefindPlusRepo/RefindPlus). config.conf:
  `sync_trust macos verify` — "3rd-party tool 로 Chain of Trust 가 깨진 경우 **native reboot 으로 우회**"
  (+ `disable_check_compat`, `disable_check_amfi` 등)
- 설치: `/EFI/BOOT/BOOTx64.efi` + config.conf (ESP 또는 USB) ; Secure Boot off 필요
- 장점: T2 boot-trust 문제 자체를 다루는 유일한 공개 기능
- 상세: README / config.conf-sample (sync_trust 섹션)

## Layer 4 — 부팅 미디어·백업 (DFU 없이 복구할 수 있는 물리 자산)
- **Sequoia 15.7.4 설치 USB** (또는 15.8.5 — bridgeOS 24P6010 동일) — Option → USB → 재설치 (Erase 아님)
- 15.7.4 **전체 백업** (Time Machine 또는 APFS 스냅샷 복제본) — 별도 디스크
- 이 문서·dumps·files·스크립트를 USB/다른 맥에도 복사 (현재 Host 15인치에 있음)
- 복구모드의 **시동 디스크 → Macintosh HD** 로 재-bless 시도 (값이 다 맞는데도 복구모드일 때)
- **전원 OFF→ON** (soft reboot 말고) → 비프음 → Option → Macintosh HD — 여러 번 성공한 패턴

## Layer 5 — DFU 최후 수단 (현재 방법)
- gaster → SSH → nvram 복원: `TAHOE_RECOVERY_HOWTO_DETAIL.md` · `TAHOE_BOOT_DECISION_PLAN.md`
- 성공값: Boot0080 284×3(8BE4DF61/A5CE328C/7C436110) · efi-boot-device 446 · data 622 ·
  BootOrder 8000 · 정책 03/00/01 · boot-args amfi 3종
- DFU 자체가 불가능한 상황을 대비 → Layer 4 (USB) 가 있어야 함

---
## 상황별 대응 표
| 상황 | 1차 | 2차 | 3차 |
|---|---|---|---|
| 자동업데이트 알림 | 누르지 않기 | Layer 1 로 차단 | — |
| Tahoe 시도 후 복구모드 | Option → Macintosh HD | 전원 OFF→ON | DFU 값 복원 |
| boot entry 어긋남(부팅됨) | bootguard 자동 (Layer 2) | `bless --setBoot --volume /` | DFU |
| macOS 아예 안 뜸(복구모드 반복) | OpenCore NVRAM write (Layer 3) | RefindPlus sync_trust | Sequoia USB 설치 |
| 부팅 디스크/USB 없음 | Recovery 시동디스크 | — | DFU |
| DFU 안 됨(케이블/둘째 맥 없음) | Sequoia USB (Layer 4) | — | — |

## 지금 당장 할 것 (순서)
1. Layer 1 업데이트 차단 명령 실행
2. `bootguard/` 를 16인치로 복사 → `sudo bash install.sh` → `--check` OK 확인 → 재시동 후 로그 확인
3. Sequoia 설치 USB 만들기 (또는 있으면 확인) + 성공 파일들 USB 복사
4. (여유될 때) OpenCore NVRAM write + BootProtect, 그 다음 RefindPlus sync_trust

---

## 갭 점검 (2026-12-29) — 5층에 빠져 있던 것 보완

기존 5층에 거의 다 있지만 아래가 **빠져 있었다**:

1. **Layer 4+ 「부팅 가능한 Sequoia 외장 클론」** — 설치 USB(재설치용)·백업과 별개. 외장 SSD 에 완전한 구동 가능 Sequoia 클론이 있으면
   내장이 망가져도 그걸로 바로 부팅해 작업·복원 가능. (이 기기는 bridgeOS 활성화 상태에 의존 → 다른 기기 부팅용은 아님)
2. **Layer 0 「기준값·문서의 다중 사본」** — 성공값(dumps·golden·명령)을 USB·다른 맥·종이/클라우드 등 여러 곳에. 한 곳 소실 대비.
3. **Layer 2+ 「모니터링·알림」** — bootguard 가 MISMATCH 를 복구하면 `osascript -e 'display notification …'` 또는
   상태 파일; 최소한 로그를 주기적으로 사람이 봐야 한다.
4. **Layer 1+ 「업데이트 차단 상태의 재검증」** — macOS 업데이트/리셋으로 defaults 가 되살 수 있음 →
   bootguard 정기 점검에 `softwareupdate --schedule`·SoftwareUpdate defaults 확인을 추가.
5. **Layer 3+ 「인터넷 복구(⌥⌘R) 금지」 규칙** — 인터넷 복구는 최신 macOS 를 받으려 함 → bridgeOS 가 바뀔 위험.
   문서화: 복구는 로컬 복구(⌘R)/USB 만.
6. **Layer 5+ 「DFU 자산의 지속성」** — /tmp 의 t2ssh.exp 등은 호스트 재시작으로 사라진 적 있음(실제 겪음).
   → `t2-success-1101/tmp_archive/` 같은 영구 위치에 복사 + 스크립트 재생성 절차 문서화.
   DFU 호스트(15인치)·케이블·gaster 툴 존재도 백업 대상.
7. **Layer 4+ 「TDM (Target Disk Mode)」** — 다른 맥에서 이 맥을 대상 디스크로 접근해 복구하는 경로(과거 사용) —
   대응표에 없음.
8. **「정기 드릴(리허설)」** — 월 1회 `bootguard.sh --check`·로그 확인, 분기 1회 USB(설치/클론) 부팅 시험.
   방어는 시험하지 않으면 썩는다.

→ 위 8개 항목이 빠진 부분; 나머지 (업데이트 차단·bootguard·OpenCore NVRAM write/BootProtect·RefindPlus·USB·DFU)는 기존 5층에 있음.

---

## 2026-12-29 13:3x 갱신 — 상태: Layer1 완료 · bootguard 재부팅 검증 완료

**T2 완화(RefindPlus sync_trust)를 필수가 포함된 새 계층표 (6층)**

| 계층 | 내용 | 상태 |
|---|---|---|
| L1 | 업데이트 차단 (softwareupdate off + defaults) | ✅ 완료 |
| L2 | bootguard LaunchDaemon (+bless) — 재부팅 검증 | ✅ 완료 |
| L3 | 프리부트: OpenCore NVRAM write + BootProtect(Bootstrap) | 다음 |
| **L4** | **T2 완화: RefindPlus `sync_trust macos verify`** | **다음 (필수 채택)** |
| L5 | 물리 미디어·백업 (설치 USB · 부팅 클론 · 문서 사본) | 예정 |
| L6 | DFU 최후 수단 | 유지 |

### 왜 T2 완화가 이제 레이어인가
- L3 로 매 부팅이 **third-party(OpenCore)** 를 거치게 되면 — T2 의 **Boot Chain of Trust** 가 깨져"선택한 항목 거부/무응답"이 생길 수 있는 조건이 됨.
- RefindPlus `sync_trust macos verify` = 그 경우 **native reboot 으로 선택한 target 을 부팅**하게 우회.
- 조합: 평소 **BootProtect → OpenCore → NVRAM write → Sequoia**; CoT 증상 시 **Option → EFI Boot → RefindPlus → macOS(sync_trust verify) → native reboot**.
- RefindPlus 설치는 ESP 별도 폴더 (예 /EFI/RefindPlus) 또는 /EFI/BOOT/BOOTx64.efi (EFI Boot) — OpenCore 는 /EFI/OC 유지.
  config.conf: `sync_trust macos verify` (+ `disable_check_compat`, `disable_check_amfi` 검토).
  Secure Boot "보안 없음" 은 L3 의 것을 그대로 사용.
