# 확인된 성공 레시피 (bridgeOS 11.0 / 11.0.1, mobileactivationd = 11.0 과 동일 바이너리)
# 2026-12-24 확인: 이 상태(Activated + mobileactivationd disabled) → 시동디스크 부팅 성공, "Mac 활성화" 안 물음.

## 절차
1. DFU(0x1227) → gaster + ramdisk_patched.dmg 부팅 → 0x8600 → SSH (root@127.0.0.1:2222 / alpine, iproxy 2222 44)
2. dylib(예: ret1_110.dylib) 업로드 → /cores/a → `ldid -S /cores/a`
   constructor 에서 TweakLoader 주입. remap 기법(16KB 페이지 정렬 → mmap anon → mach_vm_remap FIXED|OVERWRITE → mprotect RX):
   - anchor6: pr(0x100042e08, 2085, fdrcert0.pem)   ← FDR-LOCAL-V1 PEM (certs/fdrcert0.pem)
   - anchor7: pr(0x100043650, 736, anchor_root.pem) ← certs/anchor_root.pem (607B)
   - len:     0x100043934 = 608
   - valid_ucrt_and_uik 0x1000077d4 → mov w0,#1; ret (20 00 80 52 C0 03 5F D6)
   - verify_ucrt       0x100004e80 → mov w0,#1; ret
   (ok=5 fail=0 로그, verify_ucrt rc=1)
3. ucrt: <container>/Library/activation_records/ucrt.pem 에 1613B ucrt.pem 배치 (mkdir -p; certs/ucrt.pem)
   - 컨테이너: 11.0 = 72F873A0-2A10-4F1F-8993-EE9D56392B14 / 11.0.1 = 8275CA0A-C407-4AC0-8099-7FACED80418D
4. `launchctl kickstart -k system/com.apple.mobileactivationd` → data_ark: ActivationState=Activated, BrickState=0
5. `launchctl disable system/com.apple.mobileactivationd`  ← 최종 상태 (이걸로 상태가 정상부팅에서도 유지됨)
6. 재부팅 → 시동디스크(Macintosh HD) 부팅 성공, "Mac 활성화" 안 뜸.
## 주의
- enable 하면 정상부팅 때 unpatched daemon 이 dealwith_activation 실패 → Unactivated 로 리셋 (그 뒤 "기기를 활성화하는 도중 오류"/ "Failed to create activation request" 등)
- 리셋 후 복구: 다시 2~5 (ret1 patch + ucrt + kickstart + disable)
- /tmp 는 자주 정리됨 → 중요한 소스/dylib 은 workspace 에 보관 (dylib 재빌드는 certs/fdrcert0.pem + anchor_root.pem 로)
- 11.0.1 (24P6010) 의 mobileactivationd 는 11.0 (24P6005) 과 md5 동일 → 동일 주소 사용 가능
