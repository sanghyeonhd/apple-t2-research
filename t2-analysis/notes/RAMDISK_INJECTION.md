# RAMDISK INJECTION (fakedyld TweakLoader 패치) — 2026-12-22

## 경로
- palera1n 바이너리 (`bin/palera1n-macos-x86_64`) 내 `ramdisk_dmg_lzma`:
  - LZMA 스트림 @ file 0x85cd0, 길이 54688 (0xd5a0)
  - 길이 변수 @ 0x93270 (uint32 0xd5a0)
  - 포인터 `&ramdisk_dmg_lzma` = 0x100085cd0, 그 포인터 저장 @ 0x7c988
- LZMA 해제 (Python lzma FORMAT_ALONE) → 2,097,152 bytes HFS (`/tmp/ramdisk.dmg`)
- 마운트 → `dyld`(fakedyld), `payload`, `payload.dylib` 등

## 패치
1. `dyld` 의 `"JB_TWEAKLOADER_PATH=@default"` (offset 0x5ed3) → `"JB_TWEAKLOADER_PATH=/cores/a"` (동일 28자)
2. `/a` 에 패치 dylib 배치 — min_anchor.dylib (8608 bytes, FDR-LOCAL-V1 PEM 로
   `_FactoryUCRTRootCAPEM` @0x100042e08 (index6) 덮어씀)
3. 재압축 LZMA preset6 → 56547 bytes

## 사이즈 문제 / 해결
- 원본 슬롯 54688 → 재압축 56547 (1859 초과). binary 재삽입 불가.
- **palera1n `-r <file>` / `--override-ramdisk`** 옵션 존재 (override_file) → 파일로 직접 전달.
  사이즈 제한 없음. mmap 후 `*orig=addr; *orig_len=st_size`.
- 저장: `t2-analysis/ramdisk/ramdisk_patched.lzma` (56547), `ramdisk_patched.dmg` (2097152)

## 다음 DFU 세션에서 할 일
```
palera1n -k Pongo.bin -r t2-analysis/ramdisk/ramdisk_patched.lzma -f -v
```
→ 부팅 후 /private/var/tmp/patch_log.txt 생성 여부로 dylib 로드 확인
→ "loaded progname=..." / "PATCHED" 확인
→ (성공 시) FactoryUCRTForbidden=0 재설정 + mobileactivationd 재시작 → 팩토리 경로 검증

## 검증 시 예상 (anchor6 = FDR-LOCAL-V1)
- mobileactivationd 가 systemhook TweakLoader 로 /cores/a dlopen → constructor →
  _FactoryUCRTRootCAPEM (0x100042e08) → FDR-LOCAL-V1 PEM 덮어씀
- FCRT (CN=sik-TEST-anchor-verify) 로 검증 시도 → 신뢰 통과 여부 보기
  (CN 은 아직 placeholder → CN 검사에서 막힐 것; CN 정확히 'sik-<SIK>-<UDID>' 필요)

## 남은 것
- UCRT 앵커 (case7 SEP Root CA @0x10004366c, case8 @0x1000457c4? QA)
  → _copyRootCertificate(7/8) PEM + LEN 변수(_UCRTRootCAPEMLen / _QAUCRTRootCAPEMLen)
  → dylib 에 추가 패치 필요
- FCRT CN: 'sik-<SIK hex>-<UDID>' — SIK 필요 (Library/uik/uik.pem 또는 AKS(2,2or3))
