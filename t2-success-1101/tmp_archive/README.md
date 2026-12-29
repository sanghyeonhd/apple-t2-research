# tmp_archive/ — /tmp 작업 파일 보관 (2026-12-27, pre-host-restart)

호스트 /tmp 는 재부팅 시 사라지므로, 성공 작업에 쓰인 /tmp 파일들(142개, 약 25MB)을 그대로 복사해 둠.
(제외: 대화 데이터 greeting4.jsonl 134MB · mysess2.jsonl 20MB — 세션 원본은 SESSION_LOG 문서)

주요 파일:
- `t2ssh.exp` — run: `T2CMD='...' /usr/bin/expect -f <path>/t2ssh.exp` (ssh root@127.0.0.1:2222 pw alpine)
- `snapupload.exp` — /tmp/snapupload_cmds.txt 한 줄씩 실행하는 루프 expect
- `dyldtest.exp`, `scp_t2_up.exp`, `scp_t2_down.exp`, `snaplist.c`, `snaplist` — 실험용 헬퍼
- `blitz_cmds.txt`(= files/blitz_cmds_after_erase.txt), `blitz.exp`
- `boot0080_old.hex`(= files/boot0080_284B_template_old.hex) · `boot0080_300.hex` · `boot0080_write_cmd.txt` · `boot300_ioreg.txt` · `efibootdev_val.txt`
- `ark_*.txt` / `ark_*.cmd` / `nochime_state.txt` / `after_unact_state.txt` / `kick_restore_state.txt` — data_ark 상태 스냅샷
- `ma_full_hex.txt` — /usr/libexec/mobileactivationd 전체 hex dump (분석용)
- `gaster_*.log`, `iproxy.log` — gaster/sshd 로그
- `blitz_*_out.txt` / `snapupload_out*.txt` — 큰 출력 파일들 (hex 업로드 진행 로그)
