# reverse — Apple T2 (T8012) checkm8 research workspace

2026-12-19 기준, Apple T2 (T8012, CPID `0x8012`) checkm8 연구/복구 도구 모음입니다.
테스트 기기: 2019 MacBook Pro (BDID `0x3a`), DFU `SRTG:[iBoot-3401.0.0.1.16]` (외부 USB 연결).
진행은 기기 소유자의 명시적 요청 아래 수행한 연구·복구 작업입니다.

## 현재 상태 — 아직 성공 못 했습니다

checkm8 단계에서 **PWND DFU serial (`PWND:[checkm8]`) 을 한 번도 못 봤습니다.**

- `gaster` / `Achilles`: `Checkmate!` / `Exploit succeeded.` 로그는 나지만, 재열거된 05ac:1227
  serial 에 `PWND` 가 없음 (upstream gaster issue #53: T2 PATCH 후 hang / no PWND).
- ipwndfu8012 (t8012-DTS 포트): `libusb_cancel_transfer rc=-4 (NO_DEVICE)` 에서 멈춤.
- checkra1n 0.12.4: "checks... bootstrap resetting" loop → error -31; 0.11.0 은 SIGSEGV.
- 아직 시도하지 않은 것: palera1n T2 PongoOS, svc64 원조 T2 payload variant.
- 자세한 로그/분석: `checkm9/reports/dfu-test-20261219/` 참고.

## 구조

```
checkm9/                          메인 Python 패키지 (T2 checkm8 포트 + 오케스트레이터)
  checkm9/t2/                     checkm8.py, dfu.py, usbexec.py, sigcheck.py,
                                  t8012_heap_fix.py, flow.py, local.py, cli.py
  t2_session_orchestrator.py      상태 기반 우선순위 래더 (DFU -> methods -> post-pwn)
  tests/                          unit tests (81) + virtual DFU harness
  reports/                        모든 시도 로그, 분석 문서, 시뮬레이션 결과
gaster-build/                     패치된 gaster (t2fix: #53 workaround) + T2 payload 변형 +
                                  run_gaster.py PTY 러너
gaster-good/                      7ffffff236 (regression 이전) gaster 빌드
achilles-build/                   Achilles 소스/빌드 + retry_until_pwned.py
macvdmtool-src/                   USB-PD VDM 원격 DFU 시도 (Intel host 에서는 unlock 실패)
crypto-bypass-analysis/           Checkm8.info 앱 Hikari 난독화 분석
reference/                        실제로 사용한 최소 upstream 소스 발췌
                                  (t8012-DTS ipwndfu8012, 0x7ff gaster, svc64/hack-different checkm8, HoolockLinux 문서)
bin/                              palera1n-macos-x86_64, HoolockLinux Pongo.bin
```

## 빠른 실행

```sh
cd checkm9
# 의존성: pyusb (bypass extra). 로컬 .venv 사용을 권장
.venv/bin/python -m unittest discover -s tests          # 81 tests
.venv/bin/python t2_session_orchestrator.py --probe     # read-only HIL preflight
.venv/bin/python t2_session_orchestrator.py            # DFU 일 때 래더 실행
```

`t2_session_orchestrator.py` 래더 순서:
`palera1n → achilles → svc64_original → gaster_good → t2fix → checkra1n → gaster_main`
상태 분기: `PWND` → heap-fix + sigcheck patch / `PONGO` → 성공 / `DFU` → 다음 방법 /
`IBRIDGE(05ac:8600)`·`ABSENT` → 수동 재진입 필요.

주요 시뮬레이션·설계 문서:
- `checkm9/reports/dfu-test-20261219/PRIORITY_DECISION.md` (우선순위)
- `checkm9/reports/dfu-test-20261219/STATE_PREP.md` (상태 대비)
- `checkm9/reports/dfu-test-20261219/CODE_REVIEW.md` (리뷰/보강)
- `checkm9/reports/dfu-test-20261219/BLOCKER_RESEARCH.md` (blocker 조사)
- `checkm9/reports/dfu-test-20261219/REPORT.md` (전체 시도 로그)

## 주의 / provenance

- 이 저장소는 third-party 전체 코퍼스(`checkm8-oss`, `checkm8-real`)와 Apple 앱 디컴파일
  (`full-decomp`)은 포함하지 않습니다 — 용량과 라이선스 문제.
  압축본은 비공개 릴리스 `large-artifacts-20261229`에 있습니다. 복원 방법은 [RESTORE.md](RESTORE.md)를 보세요.
- 포함된 제3자 소스: gaster (0x7ff, Apache-2.0; MCMrARM T2 변형 포함), Achilles
  (alfiecg24, LICENSE.md 포함), macvdmtool (AsahiLinux, Apache-2.0), palera1n binary,
  HoolockLinux docs 의 Pongo.bin. 각 라이선스 파일을 참고하세요.
- `reports/` 의 로그에는 테스트 기기의 ECID/serial 이 들어 있습니다. 사적인 데이터입니다.
- 시뮬레이션 확률은 Bayesian prior 기반 추정치이며 측정된 성공률이 아닙니다.


## T2UCRT 기록 (2026-12-22 ~ 12-29)

`T2UCRT/` — T2 UCRT / activation 연구와 Sequoia·Tahoe 설치/복구 시도의 원문 기록 일체.

- `T2_UCRT_Research/` — UCRT 조사 보고서·데이터·참고자료 (reports/, data/, references/)
- `Catalina-A2141/` — Catalina A2141(16") 쪽 Sequoia 설치/USB 작업
- `Sequoia-TDM-500GB/` · `Sequoia-TDM-1TB-1227/` — Target Disk Mode 전송 기록
- `EFI-Check-1227/` · `WD-FAT32-1227/` — EFI/외장 FAT32 점검 기록
- `T2-500GB-20261224-202647.YzSF3e/` (+ .zip) — 500GB 볼륨 레코드
- `DeepSeek/` — 관련 프롬프트·증거


## 저장소 구성 (2026-12-29 폴더 정리)

- `docs/` — 최상위 분석 보고서 27개 (CHECKM8_*, T8012_*, LIBUSB_*, IRECOVERY2_*, REA_ANALYSIS 등)
- `RESTORE.md` — 다른 컴퓨터에서 전체를 복원하는 방법 (`RELEASE_SHA256SUMS`: 릴리스 파일 체크섬)
- `Deepseek/` — DeepSeek(dsh) 작업 세션 백업
- `packages/` — Checkm8.info 설치 패키지/zip
- `scripts/` — fix_efi_type.py
- `T2UCRT/` — T2 UCRT·activation 연구 및 Sequoia/Tahoe 시도 기록 (2026-12-22~29)
- `t2-success-1101/` — 15.7.4 성공 상태 문서·덤프·bootguard·프롬프트 모음
- `t2-analysis/`, `t2-analysis-84/`, `t8012-binary-audit/`, `ghidra-audit/`, `macefi/`, `full-decomp/` — T2 펌웨어 분석
- `checkm9/`, `achilles-build/`, `gaster-build/`, `gaster-good/`, `checkm8-oss/`, `checkm8-real/` — checkm8 / DFU 툴
- `vm/`, `opencore/`, `efiboot/`, `checkra1n-dmg/`, `palera1n-dl/` — VM·EFI·도구
- `evidence/`, `t2-state-backup-20261225/`, `t2-boot-control/`, `t2-repo-comparison/`, `libusb-comparison/`, `libusb-compiler-study/`, `crypto-bypass-analysis/`, `macvdmtool-src/`, `reference/`, `bin/` — 기타 자료
