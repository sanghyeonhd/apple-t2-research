# 방어 계층 전체 설명 (6층) — 2026-12-29 기준 상태

| 계층 | 이름 | 내용 | 지금 상태 |
|---|---|---|---|
| **L1** | 업데이트 차단 | `softwareupdate --schedule off` + SoftwareUpdate defaults 5개 false + 설정 앱 자동업데이트 OFF · Tahoe 업데이트 알림 금지 | ✅ 완료 |
| **L2** | bootguard (macOS 안) | LaunchDaemon: 부팅 때+5분마다 efi-boot-device/data·Boot0080 exact 비교 → golden 복구 + `bless --setBoot --volume /`. 로그 `/var/log/t2bootguard.log` | ✅ 설치·재부팅 검증 완료 |
| **L3** | 프리부트 OpenCore | ESP 의 OpenCore: `NVRAM → Add` golden (7C436110/8BE4DF61/A5CE328C) + BootProtect=Bootstrap + RequestBootVarRouting → macOS 못 떠도 매 부팅 복원 | ⏭ 다음 |
| **L4** | T2 완화 RefindPlus | `sync_trust macos verify` — 3rd-party 경유로 T2 Chain-of-Trust 깨질 때 native reboot 우회 | ⏭ 다음 |
| **L5** | 물리 미디어·백업 | Sequoia 설치 USB · 부팅 가능 클론 · 문서/golden 사본 · TDM · 전원 OFF→ON 패턴 · 복구모드 시동디스크 | 예정 |
| **L6** | DFU 최후 수단 | gaster→SSH→nvram 성공값 복원 (`TAHOE_RECOVERY_HOWTO_DETAIL.md`) | 유지 |

**지금까지의 상태**: L1 완료 · L2 bootguard 재부팅 검증 완료 · **보안 없음(AppleSecureBootPolicy 0x00) + 외부 부팅 허용 설정 후 Sequoia 정상 부팅 확인**.
**다음**: L3 (OpenCore NVRAM write + BootProtect) + L4 (RefindPlus sync_trust) — **내장 ESP(disk0s1)에 직접** 설치 (외장/USB 선행 없음).

**문서**
- SAFETY_NET_PLAYBOOK.md — 5층 원안 + 갭 점검 + 6층 갱신
- MASTER_PROCEDURE_DFU_TO_LAYER4.md — DFU복원→Option부팅→L1→bootguard→복구모드 보안옵션→L3→L4 전체 절차 + 내장 ESP 직접 설치
- SIX_LAYER_SIMULATION_20261229.md — 6층 시나리오 시뮬레이션
- BOOTGUARD_SIMULATION_20261229.md — bootguard 시뮬레이션·한계
- NEXT_SESSION_LAYER3_PROMPT.md — L3·L4 새 세션 지시
- OPENCORE_15INCH_PROCEDURE.md — 15인치 BridgePatcher 성공 절차 요약
- bootguard/ — 설치 세트
- docs/ · dumps/ · files/
