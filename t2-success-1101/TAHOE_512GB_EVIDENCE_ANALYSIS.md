# 512GB Tahoe 증거 분석 (2026-12-29 15:30 KST / Downloads/tahoe512_evidence_20261229_1503)

## 1. 확인된 것 (REPORT.md)
- 512GB = macOS **26.7.5 (25G450)** `Macintosh HD2`, System 818917AA-…, Data 1BF7E8AE-…, container C8E6BFDD-…, Preboot BAD3D8D2-…
- 스냅샷 05735E15-… (XID 672, `com.apple.os.update-CFC5626A…`), blessed · **Sealed: Broken** (base) · **설치 성공**:
  install.log L1121 `Install Succeeded`, InstallHistory 26.7.5 (00:43:35 KST), .AppleSetupDone 존재, 사용자 홈 daniellee 1개
- `boot.efi` 723,512B SHA 7238ca9b… (System=Preboot), BridgeVersion 24.16.6010 / 24P6010, `.root_uuid` 1A097231… 미해석
- Tahoe Data unified log 실측 = **00:42:27–01:12:19 KST** (3.6M줄). 이 창에 **CODESIGNING·Invalid Page 0건**
  (mobileactivationd 는 00:42:38 Activated 로 정상 로그) — **loginwindow·Finder·user 서비스까지 올라온 '완전한 boot 처럼'** 보임
  ※ 이 시간대에 실제로 Tahoe 화면을 봤는지는 사용자 확인 필요 (지금까지 "Tahoe 부팅 성공 없음"으로 알고 있음)
- 지정했던 세 시간창(12/28 18:14~18:19, 12/29 01:17~02:14, 02:44~03:36)은 archive 범위 밖 → 0건.

## 2. ★ 크래시 스택을 처음 얻음 (host Sequoia /Library/Logs/DiagnosticReports/ProxiedDevice-Bridge)
- 12개 `.ips` (14:01 5건, 14:42–14:51 **새 7건**). 모두 `EXC_BAD_ACCESS`, `SIGKILL - CODESIGNING`,
  termination code 2 `Invalid Page`, codeSigningID com.apple.mobileactivationd, flags 0x23002301, validation category 1, trust 0xffffffff
- faulting thread 0 스택:
  `start → dyld4::prepare → runAllInitializersForMain → notifyObjCInit → load_images → load_categories_nolock →
   attachCategories → prepareMethodLists → (fault)`
  → **dyld 의 ObjC category 초기화 중** (mobileactivationd main 이전) 에 죽음.
- fault 주소: 매번 ASLR 로 바뀌지만 `__TEXT` base 를 빼면 **항상 0x40300** (예: 0x10031c300 − 0x1002dc000).
  nm 매핑: **`__OBJC_$_CATEGORY_INSTANCE_METHODS_NSDictionary_$_MobileActivation`** (0x100040300) —
  NSDictionary(MobileActivation) ObjC 카테고리 메타데이터.
- **이 16KB 페이지 [0x40000,0x44000) 에 우리 패치가 들어 있다**: 파일 offset 273928 (0x42E08) – 276788 (0x43934)
  → __TEXT-relative ≈ **0x41B88–0x426B4** (Fpad/Apad/len 패치). fault 0x40300 은 같은 페이지 안.
  ⇒ "패치한 페이지가 Tahoe 에서 코드서명 검사에 걸려 첫 터치(dyld objc 카테고리 로드)에서 kill" 이라는 그림과 일치.
  (우리가 패치한 ret1 두 곳 0x77D4·0x4E80 은 다른 페이지)
- 자동 재시도 10초 간격 5회(세션 CA977EEA), 14:45·14:51 등 별개 세션 추가.
- 14:07:32 **macEFI panic**: Exception 13 GPF (APFS 읽기 중) → local recovery. T2 stackshot thread 이름
  `mobileactivationd throttled after OS_REASON_CODESIGNING` (별건, 세션 다름).
- ⇒ "Sequoia 에선 안 죽고 Tahoe 에선 죽는 이유": Tahoe 부팅 초기 dyld 경로가 **이 페이지를 실제로 건드림** (Sequoia 는 이 경로를 안 탐) 가설.
  별개로 AMFI 완화 flag (amfi_get_out_of_my_way 등) 가 Tahoe 에선 안 먹을 가능성.

## 3. ★ SECURITY_DELTA 의 중요한 정정 — NVRAM 두 뷰 (S/G)
- 짧은 이름 **S** (`nvram -p`, ioreg options): AppleSecureBootPolicy **01** · StartupManagerPolicy **03** · SystemStartupMute 80 (현재)
- **GUID-정규화 G** (`94b73556…:AppleSecureBootPolicy`, `5eeb160f…:StartupManagerPolicy`) :
  **AppleSecureBootPolicy 00 (No Security)** · StartupManagerPolicy **01** · AppleSecureBootUefiPolicy 02 · Managed 00
- ⇒ 우리가 "보안 없음이 %01 로 되돌아갔다" 라고 한 것은 **S 뷰를 읽은 것**. G 기준으로는 **No Security(00/01) 가
  13:35–13:46 설정 이후 계속 유지**. 13:56·14:09·14:36·15:26 모두 G 00/01. — "되돌아갔다"는 결론은 오류.
- 우리의 DFU `nvram -m AppleSecureBootPolicy=%00` (GUID 없이) 는 S 뷰에 쓴 것 → G 에 영향 없음(무의미).
- `SystemStartupMute` 00→80 은 13:56–14:36 사이 실제 변화 (원인 미확인, 역방향 미관찰).
- AppleFailedBootVolumeUUID·BootState 현재 data-not-found; boot-args(7C43)·csr-active-config 등도 없음.
- Sequoia 현재: csrutil enabled, authenticated-root enabled, FileVault Off, Sealed Yes, snapshot 38227E18 (XID 57).

## 4. 다음 실험 후보 (가설)
- **macOS-store (7C43) boot-args 에 amfi 완화 플래그** (amfi_get_out_of_my_way=1 등) → Tahoe 부팅 시
  이 페이지 코드서명 검증이 완화되는지 시험 (아직 안 해본 조합; 지난 OCLP 시도는 keepsyms/no_compat_check 등만 썼음).
- Tahoe 전용 검증 경로에서 **그 페이지를 안 건드리게** 하기 — 어렵지만 이전 patch pages 와 무관한 fixup 가능성.
- crash 시각·page 로 TCP: "Sequoia 는 이 페이지를 안 만진다" 가설 검증 (Sequoia 로그에서 그 symbol 호출 여부).
- Tahoe Data log 의 00:42–01:12 세션이 진짜 데스크톱인지 사용자 확인.
