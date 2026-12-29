# 15인치(MacBookPro15,1) 에서 Tahoe 를 OpenCore(BridgePatcher) 로 성공한 절차 — 16,1 참고용 요약

출처: ~/Desktop/Tahoe-OpenCore-Installation (03-INSTALLATION-PLAN · 06-EFI-VALIDATION · 08-ROLLBACK-PLAN ·
09-INSTALLATION-LOG · 10-POST-INSTALL-VALIDATION), 실제 작업 2026-12-28 18:37~18:59 KST.

## 도구
- **BridgePatcher 4.0.0.2024000** (OCLP 기반; GitHub 릴리스 + Sigstore 서명 검증) — T2 Tahoe 용.
- EFI 빌드: `05-EFI-GENERATED/OpenCore-Build-MacBookPro15,1` (내장·외장), 백업 `04-EFI-BACKUP*`.
- **보안 설정**: 시작 보안 유틸리티에서 **"보안 없음(No Security)" + "외부/제거 가능한 미디어에서 시동 허용"**.
  (OpenCore 설정이 SIP 일부를 완화 — 별도 `csrutil disable` 안 함.)
- 설치 매체: 외장 91.9GB "Install macOS Tahoe"(26.7.5), 대상: 내장 새 APFS 볼륨 `Macintosh Tahoe`.
- 내장 EFI(disk0s1) 원본 148개 파일 백업 → EFI/OC + System 133개 파일 추가 (ocvalidate 통과).

## 절차 (15인치에서 실제)
1. 복구에서 재시동 → ⌥ Option → **BridgePatcher (USB)** 또는 **EFI Boot** (외장 OpenCore) 선택.
2. OpenCore 메뉴 → **Install macOS Tahoe** (항목이 안 보이면 Space) → 대상 볼륨 `Macintosh Tahoe` 만 선택.
3. 설치 중 여러 번 재시동 → 매번 외장 유지, 필요시 ⌥ → EFI Boot. 진행 중엔 macOS Installer, 완료 후 Macintosh Tahoe 선택.
4. 설정 지원 → 새 계정 → 10-POST-INSTALL-VALIDATION 체크.
5. 외장 분리 후 전원 ON+⌥ → **내장 OpenCore** (BridgePatcher (SSD) / EFI Boot, Windows 로 보일 수도) → Macintosh Tahoe.
6. Sequoia(기존) 쓰려면: Option → Macintosh HD. (기본 시동디스크/Startup Disk 에서 Macintosh HD 재지정 가능)

## 16,1 에 적용 시 (앞선 분석 반영)
- 15,1 은 **Tahoe 지원 목록에서 빠진(dropped) 모델** 이라 T2TahoeFixup 이 필요했음.
- **16,1 은 Tahoe 공식 지원 모델** → 같은 EFI 를 그대로 쓸 수 없음: **MacBookPro16,1 용으로 빌드/config 수정** 필요.
  (T2TahoeFixup 은 "native supported T2 Macs … dormant unless forced" → `-t2tahoeforce` / `-t2acmfallback` 로 강제 시도)
- 16,1 은 지금 **bridgeOS 패치(활성화)** 상태 (24P6010) — 이게 Tahoe 부팅 실패(CODESIGNING) 원인 가설.
- 이 시도는 **Layer 3 (OpenCore NVRAM write) 안전망** 을 먼저 깔고 하는 게 안전.
- 15인치 EFI 경고: T2 보안 낮춤 → 실패 시 08-ROLLBACK-PLAN 대로 원복.

## 파일
- `docs/15inch-opencore/` 에 위 15인치 문서 원문 5개 포함 (내용은 15,1 값 기준 — 16,1 용으로 그대로 실행 금지, 참고용).
- `docs/ASTRA_OPENCORE_TAHOE_ATTEMPT_PROMPT.md` — 16,1 OpenCore Tahoe 시도 지시문.
- `docs/ASTRA_DFU_ELIMINATION_PROMPT.md` — OpenCore NVRAM write/BootProtect 설계 지시문.
