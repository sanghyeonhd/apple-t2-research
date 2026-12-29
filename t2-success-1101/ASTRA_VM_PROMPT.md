[MacBookPro16,1 T2 — VMware Fusion Tahoe VM 값 추출 — Astra 전달 프롬프트]

상황: 15.7.4(Sequoia) 성공 부팅 중. 512GB 볼륨 `Macintosh HD2` 에 macOS 26 Tahoe 깔려 있음
(실기 부팅은 복구모드/패닉). VM(VMware Fusion)에서 Tahoe 를 띄워 설치 상태 확인 + 값 추출이 목표.

읽을 것: 이 번들의 README_VM_BUNDLE.md · ONE_SHOT_SUCCESS_GUIDE.md · TAHOE_* 문서

할 일
1. VM 안에서 `bash extract_tahoe_vm_info.sh` 실행 (읽기 전용) → `~/tahoe_vm_info_*.txt`, `~/tahoe_candidate.json`
2. sw_vers (26.x?) · bless --info / · /System/Volumes/Preboot/<uuid>/.../boot.efi · Snapshot Sealed? · install.log tail
3. 결과 파일 그대로 회신

주의
- 호스트(Sequoia) NVRAM/디스크 수정 금지 — 읽기만.
- 15.7.4 볼륨( Macintosh HD ) Erase 금지.
- VM 은 T2 를 재현하지 못함 → VM 성공은 "설치 무결성" 증거일 뿐 실기 부팅 성공의 증거 아님.
- VM 설치본을 실기 볼륨에 복제하거나 "기기 정보(serial/보드) 바꿔치기" 하지 말 것.
