# 2026-12-26 02:2x KST — TDM 진입 조건 커널코드 분석

## FUN_fffffff00665b070 — "enter-tdm-mode" 처리 (kernelcache)
decompile: logs/ghidra-decomp-tdm.log (function was orphan code; MakeFunc.java 로 생성 후 디컴파일)

- `IOService::nameMatching("options")` → waitForMatchingService("options")
- 그 서비스(IODTNVRAM, "options")의 property **"enter-tdm-mode"** 를 읽음 (OSBoolean, safeMetaCast)
- true  → IOLog "enter-tdm-mode is TRUE" → FUN_fffffff006653cec(*(...+0x540)), FUN_fffffff006653cec(*(...+0x558))
- false → IOLog "enter-tdm-mode is FALSE"
- 이 함수를 호출하는 곳: BL 스캔 0건, 포인터 스캔 0건 (vtable/함수포인터 가능성) → 추가 조사 필요.

## 관련 심볼/문자열
- "enter-tdm-mode" 문자열 @ fffffff005b18cef/... — 이 함수에서 adrp+add (665b0a0, 665b0cc)
- `macefi.host_tdm_erase` (boot-args override) → FUN_fffffff006650518 에서 참조
- FUN_fffffff006650518 (host_tdm_erase/factory 처리, 큰 함수) — read logs/ghidra-decomp-tdm.log
- ioreg(t2_ioreg.txt): `+-o options <class IODTNVRAM>` ... "options-common" (IODTNVRAMVariables).
  Stats 에 "02:enter-tdm-mode"={"Present"=No,"Read"=1} → 20:47 덤프 시점에는 이 nvram 없었음.

## 결론
- TDM은 "enter-tdm-mode" nvram(var) 을 세팅하면 (bridgeOS nvram, nvram -p 로 보이는 store 가 options 노드로 감) 
  커널이 TRUE 로 읽어 TDM 진입 코드를 호출함.
- 지금까지 이 값을 세팅한 적은 있으나 그 뒤 erase/재부팅 등으로 현재는 없음(20:47 덤프 Present=No).
- 다음 DFU 때: `nvram enter-tdm-mode=1` (+ -s sync) 후 재부팅 → TDM 화면 확인.
  (target-mode=1 은 이미 있는데 별개 변수, 효과 불명)
- BootPicker(Option) 쪽은 아직 미해결. StartupManagerPolicy 03 을 GUID-qualified 로 제대로 쓴 뒤
  Option 키 시도 여부가 불명. FvAppBootPicker 상태(5) 진입 조건 추가 조사 필요.
