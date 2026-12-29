# [새 세션 지시] MacBookPro16,1 — macOS-store boot-args 로 AMFI 완화 시험 (맥OS 켜진 채로 설정 → 재시동 → Tahoe)

## 상태
- Sequoia 15.7.4 (24G517) 정상 부팅 · L1(업데이트 차단)·L2 bootguard 설치됨 · **G-정규화 정책 = AppleSecureBootPolicy 00 (No Security)/StartupManagerPolicy 01**
  (`nvram -p` 의 short-name S 는 01/03 — 이 둘은 다른 뷰; G 를 봐야 함: `nvram 94b73556-2197-4702-82a8-3e1337dafbfb:AppleSecureBootPolicy`)
- 512GB Tahoe = **macOS 26.7.5 (25G450)**, 볼륨 이름 **Macintosh HD2**(시동 관리자 표시) · System 818917AA… · Preboot BAD3D8D2… · 그룹 1BF7E8AE…
- 지금 상태에서 Tahoe 부팅 시도 → T2 bridgeOS `mobileactivationd` **SIGKILL CODESIGNING / Invalid Page** (45/45 fault offset 0x40300,
  16KiB page 0x40000–0x43fff = 우리 패치 페이지 0x43934 등이 있는 페이지) → 부팅 실패(복구/꺼짐)
- Sequoia 성공값: Boot0080 284×3 · efi-boot-device 503E75A5/13A0423D · data 622 · BootOrder 8000 · boot-args(bridgeOS) amfi 3종
- **macOS-store boot-args (7C436110) 은 현재 없음** (초기화 상태)

## 목표 (아직 안 해본 실험)
**macOS-store(7C436110) boot-args 에 AMFI 완화 플래그**를 넣고 Tahoe 로 부팅 —
그 패치 페이지의 코드서명 검증이 완화되어 통과하는지 확인.
(지난 OCLP 시도는 keepsyms=1 -no_compat_check·csr-active-config 등만 있었고 이건 안 해봄.)

## 할 일 (Sequoia 켜진 상태에서)
1) 기록: `nvram -p | grep boot-args` (없음 확인) · `sw_vers` · `nvram 7C436110-…:boot-args` 결과 저장.
2) **설정** (root):
   `sudo nvram boot-args="amfi_get_out_of_my_way=1"`
   → 확인: `nvram -p | grep boot-args` / `nvram -x boot-args`
3) 재부팅 → **Option(⌥) → 시동 관리자 → `Macintosh HD2` (26.7.5 Tahoe)** 선택 (Macintosh HD=Sequoia 아님!)
   → 결과 관찰/사진: 성공(로그인·데스크톱) / 복구모드 / 바로 꺼짐
4) 성공하면: `sw_vers`(26.7.5?) · 로그인 · 기록. 실패면: DFU 로 상태 확인(별도).
5) **원복**: Sequoia 복귀 후 `sudo nvram -d boot-args` → boot-args 없는 원래 상태로.
   (안 되면 DFU 에서 원복/확인)
6) (선택 2차) `amfi_get_out_of_my_way=1` 이 안 되면 `amfi=0x80` 또는 `amfi_get_out_of_my_way=1 amfi=allow_any_signature...` 도 시도 가능 —
   한 번에 하나만 바꾸고 기록.

## 주의
- 이번엔 **boot-args 하나만** 바꾼다. csr-active-config·IAS_ENV_SKIP_ATTESTATION·BridgePatcher-* 등은 넣지 말 것 (이전에 충돌).
- Erase·nvram -c·업데이트 금지. 실패 시: 전원 OFF→ON → 비프음 → Option → Macintosh HD (Sequoia).
- Sequoia 복귀가 안 되면 DFU (`TAHOE_RECOVERY_HOWTO_DETAIL.md`) — boot-args 삭제 + 성공값 확인.
