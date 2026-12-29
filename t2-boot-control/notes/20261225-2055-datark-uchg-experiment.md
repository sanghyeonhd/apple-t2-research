# 2026-12-25 20:55 KST — data_ark uchg 실험 (지속성 우회 시도 #N)

## 아이디어
mobileactivationd 의 `_store_dict` 는 `open(path, O_RDWR|O_TRUNC)`로 data_ark.plist 를 제자리 덮어쓴다
(atomic rename 아님 — 복호화 결과 확인). 따라서 파일에 `chflags uchg` 를 걸면
daemon 이 검증 실패 후 `_handle_deactivate` 에서 ActivationState=Unactivated 를 쓰려 해도
디스크의 data_ark.plist 가 바뀌지 않는다.
그러면: (a) data_ark in-memory store 는 Unactivated (같은 부팅의 XPC 조회는 Unactivated),
(b) 디스크는 Activated 유지 → 다음 부팅의 firmware "activation state" 질의가 Activated 를 볼 수 있음.

## 실행 (20:52–20:55, 현재 ramdisk boot, before reboot)
- backup: /tmp/t2_state_20261225_2052/{data_ark.plist,ucrt.pem,disabled.plist,nvram.txt}
  data_ark md5 785ec2417f164ea6f92b2f4c9135cd3b (391B), ucrt md5 dbe087b7e4288c151b10c699fa500d00 (1613B)
- `chflags uchg <container>/Library/internal/data_ark.plist` (rc=0, `ls -lO` → uchg)
- `mv /cores/a /cores/a.ret1.bak` (unpatched daemon 되게)
- `launchctl enable system/com.apple.mobileactivationd` (rc=0)  → "Could not find service" for kickstart
- `launchctl bootstrap system /System/Library/LaunchDaemons/com.apple.mobileactivationd.plist` rc=0
- `launchctl kickstart -k system/com.apple.mobileactivationd` rc=0
- log 11:51:54 daemon (pid 468): "Invalid UIK/UCRT ... Failed to verify UCRT with UIK pub key."
  → delete_an_item activation_records (삭제됨) → UIK bumped/committed → "Activation State: Unactivated"
- BUT: data_ark.plist is still Activated/BrickState=false (uchg, 391B, unchanged mtime 11:19).
  (in-memory data_ark store == Unactivated, disk == Activated.)
- ps: mobileactivationd pid 468 running.

## 다음: reboot (normal boot)
- 기대: firmware 의 activation state 질의가 disk 상 Activated 를 읽으면 macOS 볼륨이 없어도
  recovery 가 아니라 TDM(target-mode=1 잔존)/다른 화면? 확인 필요.
- 아니면 여전히 internet recovery + "Mac 활성화".
- 결과 확인 후 DFU 재진입 → gaster ramdisk → data_ark/로그 확인.

## note
- 이 상태를 되돌리려면: `chflags nouchg data_ark.plist`; /cores/a.ret1.bak 복원; activation_records/ucrt.pem 복원 필요
  (ucrt.pem 은 /tmp/t2_state_20261225_2052/ucrt.pem 에 있음). daemon enable 상태임.
