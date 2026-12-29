# t2-analysis — T2 iCloud Activation Lock 우회 조사 워크스페이스

## 구조
- `bins/` — mobileactivationd_110, libFDR.dylib, libauthinstall.dylib
- `decomp/` — Ghidra 디컴파일(mobileactivationd_110.c), JSON
- `certs/` — mad_certs/ (23 embedded certs), fdr_certs/, fcrt.pem, fcrt_leaf.key
- `build/` — patch_anchor.dylib, sikdump
- `scripts/` — patch_anchor.c, sikdump.c, hello_bridge.c, survey.sh
- `notes/` — STATE.md, INVESTIGATION_PLAN.md, FUNCTIONS.tsv
- `keys/` — (확장용)

## 빠른 시작
```
# 조사 상태
cat notes/STATE.md
# 조사 계획
cat notes/INVESTIGATION_PLAN.md
# 함수 찾기 (라인번호 포함)
grep -i "verify_ucrt" notes/FUNCTIONS.tsv
# 검색
scripts/survey.sh "UCRT" checkm8-real
```

## 도구
- Python: `../checkm9/.venv/bin/python`
- Ghidra: `/Users/deniallee/Applications/ghidra_12.2_PUBLIC/support/analyzeHeadless`
- palera1n: `../bin/palera1n-macos-x86_64`

## 비고
- `/tmp` 은 재부팅 시 소실. 이 폴더가 영속본.
- bash grep -r 은 47k 파일에서 매우 느림 → DSH grep tool(ripgrep) 사용 권장.
