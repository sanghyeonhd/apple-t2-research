# VMware Fusion / Astra 전달용 번들 (2026-12-27 밤)

목적: **VMware Fusion 에서 Tahoe 를 띄워** (1) 설치 상태 확인, (2) 값 추출(`extract_tahoe_vm_info.sh`),
(3) 실기 부팅항목(Tahoe 용) 재구성에 쓸 값을 확보.

⚠ 이 VM 작업은 **T2 검증을 재현하지 못한다** — VM 부팅 성공/실패는 실기 부팅 가능성의 증거가 아님.

## 이 번들에 든 것
- `extract_tahoe_vm_info.sh`  ← VM 안에서 실행할 읽기 전용 스크립트 (0~35 항목)
- `ONE_SHOT_SUCCESS_GUIDE.md` · `TAHOE_ATTEMPT_AND_RECOVERY.md` · `TAHOE_RECOVERY_HOWTO_DETAIL.md`
- `OPTION_BOOT_SUCCESS_RECIPE.md` · `OPTION_BOOT_OTHER_MACS.md` · `GLOSSARY.md`
- `dumps/success_dump_1750.txt` · `dumps/success_verify_20261227_180046.txt` · `dumps/success_deep_20261227_180438.txt` (성공 상태 원문)
- `files/boot0080_284B_success_current.hex` · `files/boot0080_284B_template_old.hex`
- `make_boot0080.py` (UUID 치환 도구)
- `tmp_archive/t2ssh.exp` · `tmp_archive/snapupload.exp` (DFU SSH helper)

## VM 에서 할 일
1. `bash extract_tahoe_vm_info.sh` → `~/tahoe_vm_info_*.txt` · `~/tahoe_candidate.json`
2. `sw_vers` (26.x?) · `bless --info /` · Preboot boot.efi · snapshot Sealed · install.log tail
3. 결과 파일 그대로 회신

## 절대 하지 말 것
- 호스트(Sequoia) NVRAM·디스크 등 수정 (읽기만)
- 15.7.4 볼륨 Erase
- VM 설치본을 실기 볼륨으로 복제 / "기기 정보 바꿔치기"
