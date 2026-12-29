# Blocker research — checkm8 T2: "payload success but no PWND" (2026-12-19)

## 지금까지의 blocker
- gaster main: RESET/SETUP/SPRAY/PATCH ret true → reset → 0x1227 DFU, serial 에 PWND 없음
  (또는 reset 후 0x8600). issue #53 (hang) 은 t2fix 로 회피했지만 PWND 는 안 생김.
- Achilles: "Checkmate! / Exploit succeeded." → 상태는 0x1227 DFU / serial 그대로 (PWND 없음).
- ipwndfu8012 (t8012-DTS 포트): async 0x800 cancel 이 rc=-4 (NO_DEVICE) 로 실패, payload 단계까지 감.
- checkra1n 0.12.4: "Checkmate!" → "Got a device in DFU that should have been waiting for bootstrap"
  loop → error -31. 0.11.0 은 SIGSEGV.

## 새로 찾은 것 (OSS / real 폴더)
### 1) T2 checkm8 payload configuration 이 fork 마다 세 가지
- **svc64__ipwndfu** (03-ipwndfu-forks) `checkm8.py` — 원래 T2 support 커밋 e482231 (2020-03).
  - `disable_wxn` blob, struct `<1024sQ504x2Q496s32x>` … 0x1000006A5, 0x180000625, 0x1800006A5
  - callbacks: (write_ttbr0,0x18001C000), (tlbi,0), (**0x18001C610 + 0x2000000**,0),
    (write_ttbr0,0x18000C000),(tlbi,0),(**0x18001C000**,0)
  - # 아직 시도 안 함
- **hack-different__ipwndfu** (03-ipwndfu-forks) / t8012-DTS ipwndfu8012 — MCMrARM 의
  `81f2456 "T2: don't trash heap, add iboot img patch"` 변형.
  - `ttbr_patch_code`, struct `<1024sQ496x2Q8x496s32x>` …
  - callbacks: (0x18001C610 **- 0x2000000**), (0x18001C000 **- 0x2000000**)
  - 우리가 포트해 시도한 것. (ttbr0 페이지 3개 매핑, WXN disable 안 함, iBoot boot 가능)
- **gaster main** T2: callbacks (0x18201C610) … last = ret_gadget 0x10000012C.
  gaster/Achilles 로 시도한 것.

### 2) t8012 heap fix
- t8012-DTS 의 ipwndfu main: CPID 8012 이면 `checkm8.exploit()` 직후
  `t8012_heap_fix.fix_heap()` 호출 (block_1=0x1801edb40, block_2=0x1801fffc0 등).
- 우리 checkm9 은 파일만 이식하고 flow 미연결 (README 명시). **PWND 후** 에 붙여야 함.

### 3) palera1n (아직 시도 안 함) — 새 경로
- `10-linux-on-checkm8/HoolockLinux__docs/tutorials/SETUP_pongoOS.md`:
  T2 에서 palera1n 으로 PongoOS 부팅:
  `palera1n -lp -k /path/to/pongoOS/build/Pongo.bin`
  ("On Apple TV 4K and T2 there you should enter DFU mode directly beforehand",
   "stuck after Booting pongoOS... but device visually boots" 가능)
- 즉 palera1n 내장 checkra1n (patched) 이 T2 에서 동작한다는 의미.
- palera1n v2.4 (2026-07-27) macOS x86_64 binary + HoolockLinux Pongo.bin (238096 B) 확보:
  - `/Users/deniallee/Desktop/apple-t2-research/palera1n-dl/palera1n-macos-x86_64`
  - `/Users/deniallee/Desktop/apple-t2-research/checkm8-oss/10-linux-on-checkm8/HoolockLinux__docs/binaries/Pongo.bin`
  - help: "iOS/iPadOS/tvOS 15-26, bridgeOS 5-10 arm64 jailbreaking tool"; `-l` rootless, `-p` pongo shell, `-k` pongo image
- 관련: Hackers-In-inTrusion/T2_PWN_PongoOS (04-checkra1n-pongoos) 는 T2 전용 PongoOS.
  README: `checkra1n -c -v -k PongoConsolidated.bin -p` (modded checkra1n = checkrainb, 바이너리는 미확보).

### 4) 기타
- `checkm8-real/tr4mpass` 는 chip_db_table_rop.h 에 T2 config 만 있고 T2 경로는 없음.
- `splendasux__ipwndfu-py312` (03) 는 a9 에 8012 를 넣는 라우팅만 있고 payload 미이식 (scaffold).
- `hack-different__ipwndfu` main 은 Python3 전환이 돼 있고 `ttbr_patch_code` T2 변형을 그대로 사용.

## 다음 시도 순서 (DFU 재진입 후)
1. **palera1n v2.4** `-l -p -k HoolockLinux Pongo.bin` → PongoOS (0x4141) 나오나 확인.
   (HoolockLinux 문서가 T2 에서 이 방법이 실제로 부팅했다고 기술)
2. 위 실패 시 **svc64 원조 T2 payload config** (disable_wxn) 를 checkm9 t2 checkm8 에 변형으로 시도.
3. PWND 에 성공하면 `t8012_heap_fix.fix_heap()` (이식돼 있음) 를 붙이고
   `checkm9 t2 sigcheck` (patch 0x17A0019E4) → `apply_sigcheck` 순으로 진행.
