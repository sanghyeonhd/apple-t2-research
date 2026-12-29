# 실패 복기(회고) — 왜 성공 전까지 계속 실패했나 (전체 시도 카탈로그)

**작성:** 2026-12-27 · **대상:** T2 MacBookPro16,1 / iBridge2,14 J152fAP / bridgeOS 11.0.1 (24P6010)
**관련:** `RUNBOOK.md` (성공 매뉴얼) · `FULL_HISTORY.md` (12/27 시간순) · `SESSION_LOG_20261227.md`

이 문서는 **12/22 ~ 12/27 성공 직전까지 시도했다가 실패한 것 전부**를 모은 카탈로그다.
(8.4 기기 → 11.0.1, 1TB iBridge2,14, Greeting 세션 + 이 세션의 시도 포함)

---

## 0. 한 줄 결론

성공에 필요한 재료(**11.0.1 ret1 패치 · 디스크 dd · 스냅샷 · entitlement**)는 이미 손 안에 다 있었다.
그런데 **네 가지 잘못된 전제** 때문에 그때마다 "안 된다"고 결론내고 다른 길로 샜다.
성공한 방식은 그 전제들을 하나씩 뒤집으면 바로 나온다.

---

## 1. 잘못된 전제 4가지 (실패의 뿌리)

### 전제 A. "sealed 루트는 못 고친다" — 디스크 패치를 한 번 시도하고 접었다
- 12/25: `mount -u -w /` → `/usr/libexec/mobileactivationd` 에 ret1 5패치 dd → **검증 OK** → `reboot` → **원래 바이트로 원복**.
- 결론: "APFS sealed 스냅샷 때문 → 디스크 영구패치는 불가능" → 이 방향 폐기.
- 실제로는: **새 스냅샷을 만들어 기존의 부팅 스냅샷 이름(`com.apple.os.update-EFC6…`)으로 rename** 하면 됐다.
  (booter 는 "최신 스냅샷"이 아니라 "그 이름의 스냅샷"을 쓴다.)

### 전제 B. "Activated + mobileactivationd disabled 가 최종 성공 상태"
- daemon 을 disable 하면 부팅 때 `dealwith_activation`(재검증)이 아예 안 돌아 state 가 유지됨 → 12/27 05:33 "활성화 비프음" 성공 → 문서까지 씀.
- 그러나 그 상태: macOS 쪽 "Mac 활성화" 요청 시 daemon 이 없어 `Failed to create activation request`.
  enabled 로 돌리면 unpatched daemon 이 검증 실패 → `Unactivated` 리셋 → 다음 부팅부터 비프음 없음.
- 그건 "성공"이 아니라 **검증을 안 하게 만든 일시정지**였다. 진짜 최종 상태는 **daemon enabled + 패치된 바이너리(영구)**.

### 전제 C. "스냅샷 조작은 EPERM → 방법 없음"
- 12/27: `fs_snapshot_list` 는 성공(이름 확인)했지만 `fs_snapshot_create`/`delete` → root 로 `mount -u -w /` 후에도 **rc=-1 errno=1 (EPERM)**.
- 실제로는 **entitlement** 문제였다. `ldid -e` 로 전수조사 → `fsck_apfs`(apfs.create-sealed-snapshot / apfs.revert-to-snapshot / vfs.snapshot),
  `mobile_obliterator`(vfs.snapshot), `MSUEarlyBootTask`(apfs.revert-to-snapshot) 가 해당 권한 보유 →
  우리 툴에 `ldid -S<ents.plist>` 로 3키를 넣으니 **create rc=0**.

### 전제 D. "TDM 이 안 뜨는 건 펌웨어/NVRAM 설정 문제"
- 오랫동안: `target-mode=1`, `picker-target-mode`, `multi-target-mode`, `enter-tdm-mode`, `StartupManagerPolicy`,
  `StartupManagerManagedPolicy`, `AppleSecureBootPolicy`, `efi-boot-device`, `efi-boot-next`, `Boot0080`(284B/300B),
  `BootOrder`, `nvram -c` 후 복원, TDM 단축키, 시동 디스크 선택… **반복 조작·원복** → TDM 안 뜸.
- 실제 원인: **기기가 활성화(Activated) 상태가 아니었기 때문**.
  활성화 안 된 상태: 부팅 때 애플 로고만, **비프음 없음** → TDM 진입 안 됨.
  이번 성공 레시피로 활성화한 순간 **비프음 → TDM 단축키 성공**.

---

## 2. 실패 시도 전체 카탈로그

### 2.1 UCRT/인증서·검증 통과 쪽 (12/22, 11.0 기기 iBridge2,14)

| # | 시도 | 결과 / 왜 |
|---|---|---|
| 1 | UCRT 체인 직접 구성 (anchor_root CA → intermediate → leaf, 우리 키로 서명) | 체인 자체는 OK. CoreTrust `verify_ucrt` 계속 실패 |
| 2 | CoreTrust 오류 `0x90105` (cert+0xf8 marker 불일치) | Apple marker extension(OID) 구조를 실제 형식으로 재인코딩해서 해결 |
| 3 | 이어서 `0xa0120` (validateSignatureEC 실패) | anchor 공개키 경로/정책 분석, leaf 프로필(OID 10.2 추가·KU 등) 보강 등 여러 시도 |
| 4 | `_CTEvaluateUcrtTestRoot` 직접 호출은 성공(0)인데 verify_ucrt 는 0xa0120 | 정책(X509PolicyUcrt)·경로 분석으로 한참 소모 |
| 5 | UIK 공개키를 ucrt leaf 에 넣기 (uik_pub.pem → build_leaf) | AKS (2,2) UIK 가 **프로세스마다 바뀜** (04fd495f→04664249→04843f71→04ad0bee→0432d21e→0461f649) → 고정 ucrt 로는 매번 불가 |
| 6 | OID 10.1 / 8.7 / 10.2 구조 → 실제 Apple 형식으로 재인코딩 | 일부 오류(Invalid Serial / Invalid UDID)는 통과시킴 |
| 7 | serial/UDID 를 기기 값으로 교체 (build_leaf.py 수정 재발급) | "Invalid Serial." → "Invalid UDID." 로 진행은 됐지만 완전통과 실패 |
| 8 | Gestalt 로 UDID/ECID 얻기 (objc_msgSend copyAnswer) | constructor 시점 호출에서 **daemon 크래시** |
| 9 | slide 버그: `_dyld_get_image_vmaddr_slide(0)` 이 systemhook dylib 의 slide 였음 | **모든 패치가 no-op**. mobileactivationd 이미지의 slide 로 고침 (find_slide) |
| 10 | text page `mprotect` 로 코드 패치 | 코드서명으로 실패 → `mach_vm_remap`(FIXED|OVERWRITE) 16K 페이지 remap 로 우회 → 성공 |
| 11 | `_verify_ucrt` 를 직접 호출하는 diag dylib (`verify_ucrt(data, opts)`) | 크래시·에러 덤프(CFError userInfo)로 원인 추적에 사용 |
| 12 | os_variant 조작: `kern.osvariant_status` 쓰기, boot-arg `osbuildconfig=development` | shell 에서 EPERM (PID1 만 쓰기 가능); boot-arg → `kern.osbuildconfig: release` 그대로 (효과 없음) |
| 13 | hactivation (Pongo `-k dtre_hax/Pongo.bin` → device tree: iFPGA/XGSC0, internal_build) | **핵황 per-boot 성공** ("Hactivation is enabled, short circuiting activation state to Activated") — 재부팅하면 사라짐 |
| 14 | T2 SN-Changer (시리얼 변경) 계열: DFU/CDC serial 포트 탐색, 시리얼 명령 `serialnumber` 시도 | DFU USB 인터페이스에 CDC ACM 없음; `cu.builtin-serial0` 등 응답 없음/점유 → 무산 |
| 15 | 8.4 → 11.0 업그레이드/다운그레이드 시도 | (아래 2.5) |

### 2.2 Activate state / data_ark 직접 조작 쪽

| # | 시도 | 결과 / 왜 |
|---|---|---|
| 1 | data_ark 플래그를 `Activated`/`BrickState=false` 로 직접 편집 | 다음 부팅에서 검증 실패로 `Unactivated` 로 리셋됨 |
| 2 | `mobileactivationd` disabled ↔ enabled 반복 | enabled 로 부팅 → unpatched verify 실패 → Unactivated → "비활성화 창" |
| 3 | `hactivationEnabled=true/false` 토글 | 성공 시점 데이터에 있던 키라 시도(사라진 뒤 복원) — 하지만 그 키 자체는 해결책 아니었음 |
| 4 | `data_ark.plist` 에 `chflags uchg` (immutable) / activation_records dir uchg | 덮어쓰기 막아 Viewed 유지 시도 → 시뮬레이션상 여전히 메커니즘 미통과 / 다른 문제 유발 |
| 5 | `activation_records`(ucrt) 삭제 후 재배치 반복 | 실패 후 daemon 이 직접 지움 (cleanup race) → 경재 타이밍 이슈 |
| 6 | 8.4 시절 hactivation 으로 "Activated" 만든 채 재부팅 | data_ark Activated 이지만 매 부팅 적용 불가 |
| 7 | 모바일액티베이션 데몬 enabled 상태의 "커서만 도는 화면"을 장시간 대기(10분+) |아무 일도 없었음 |

### 2.3 NVram / EFI / 부팅 설정 쪽 (12/24~26, 11.0.1)

| # | 시도 | 결과 / 왜 |
|---|---|---|
| 1 | `nvram target-mode=1` / `picker-target-mode` / `multi-target-mode` / `enter-tdm-mode` | TDM 안 뜸. `enter-tdm-mode` 는 `(iokit/common) invalid argument` 로 거부 |
| 2 | `nvram -m` 로 "Mac NVRAM store" 에 StartupManagerPolicy=03 / AppleSecureBootPolicy / enter-tdm-mode | 읽는 저장소 구분은 확인했지만 TDM 은 그대로 |
| 3 | `StartupManagerPolicy`(plain/GUID) 00↔03, `AppleSecureBootPolicy` 00/01/02 조작 | 효과 없음 |
| 4 | `efi-boot-device` (IOMatch UUID + MediaFilePath) 설정 / `efi-boot-next` / BLLastBSDName 제거 변형 | 부팅 안 됨 (지구본) |
| 5 | EFI `Boot0080` 284B ↔ 300B("Mac OS X") 정리, BootOrder=8000 | 무효 |
| 6 | `nvram -c` (전체 초기화) → reboot, auto-boot/bootdelay 복원 | 무효 |
| 7 | `AppleSecureBootPolicy` 0(No Security) | 무효 |
| 8 | `Startup Disk` 앱의 "Target Disk Mode 로 재시동" (startupdiskhelper → nvram target-mode=1) | 같음 |
| 9 | `bless` 로 시동지정 (인터넷복구 터미널 시도) | 안 됨/터미널 비읽음 |
| 10 | T 키(시동 TDM) / Option 키(시동관리자) | 무효(당시에는) → 활성화 후에 TDM 단축키 됨 |
| 11 | macOS 복구의 "시동 디스크 선택 → Macintosh HD → 재시동" | 무효 |
| 12 | 수정: BootPickerChoice/obliteration etc | 무효 |

### 2.4 TDM·외장/설치 미디어

| # | 시도 | 결과 / 왜 |
|---|---|---|
| 1 | TDM 진입 화면은 떴는데 호스트에서 디스크 안 잡힘 (USB-C 케이블) | macOS 11+ Intel T2 TDM 은 **Thunderbolt 케이블 필요** → Thunderbolt 케이블로 성공 (12/23) |
| 2 | Thunderbolt 40Gbps 인식·/dev/disk15 등 확인 후 asr 복제 | 성공 (Sequoia-TDM-500GB 기록) |
| 3 | TDM 후 blessing/시동디스크 선택 등 | 인터넷복구 지구본 |
| 4 | 외장 Sequoia 15.8.5 설치 미디어 부팅 시도 (createinstallmedia) | 부팅 실패 (지구본) |
| 5 | 외장 Catalina 설치 미디어 시도 | 같음 |
| 6 | TDM 화면 (번개+USB) 안 뜰 때: `nvram target-mode=1` (효과 없음 — 위 2.3) | 같음 |
| 7 | TDM 복제 후 macOS 볼륨이 bridgeOS 쪽 디스크 목록에 안 보임(2GB만) | namespace 문제; 별도 조사 |
| 8 | `target-mode` 로 재시동 후 전원 완전히 껐다 켜기(2번 부팅해야 TDM) | 그 때는 됐지만 그건 pre-erase 시절; 이번엔 아닌 |

### 2.5 버전 / 다운그레이드 / 설치 / 업데이트 쪽

| # | 시도 | 결과 / 왜 |
|---|---|---|
| 1 | "Tahoe 업그레이드" 시도 | macOS 15.7.4 그대로; bridgeOS만 11.0.1 (Revive) 이되어 이후 부팅 문제 |
| 2 | `idevicerestore` 로 bridgeOS 11.0 (24P6005) update (IPSW 다운로드, SHA 검증) | `downgrade_check`: "OS to be installed is older than OS on device — update not allowed 11.0 < 11.0.1" → **거부** |
| 3 | 같은 IPSW 로 erase variant (Customer Erase Install) | 가능하지만 데이터 전체 삭제 → 당시 보류/회피 |
| 4 | `SystemVersion.plist` 를 11.0/24P6005 로 falsify (mount -u -w /, chmod) | 재부팅 후 무시; 다운그레이드 체크도 안 봄 |
| 5 | bridgeOS 11.0.1 IPSW 로 11.0.1 도 받아 비교 분석 (OS/ramdisk dmg) | 분석만, 해법 아님 |
| 6 | 외장 15.8.5 설치 시도, 인터넷 복구 "macOS 재설치" 시도 | 인터넷 복구 오류 (2005F / 2100F / 2500F — 네트워크) |
| 7 | Wi-Fi 핫스팟/다른 네트워크 시도 | 같음 (네트워크 계속 오류) |
| 8 | macOS 시스템의 다운그레이드 체크의 "Current OS Version" 의 출처 추적 | 파일 로드 실패 시 skip 이라는 점까지 봤지만 실패 |
| 9 | Revive(DFU) 로 11.0.1 재설치 | 여러 번 반복; 버전은 그대로 11.0.1 |
| 10 | DFU Restore/Revive 로 「초기화」 | 여러 번; 데이터/상태 날아감 → 다시 시작 |
| 11 | macOS 재시동 후 복구모드 지구본 자동 진입 | 거듭됨 |

### 2.6 코드 주입·자동 실행·영구화 메커니즘 (12/27)

| # | 시도 | 결과 / 왜 |
|---|---|---|
| 1 | `/Library/LaunchDaemons` 에 스크립트 job 을 두고 영속 실행 | `/Library` 가 sealed root (disk1s1) 위 → 쓰기 불가 |
| 2 | `/System/Library/LaunchDaemons` / `/AppleInternal/...` / `DeveloperModeLaunchDaemons` | sealed(없음/읽기전용) |
| 3 | `/private/var/db/com.apple.xpc.launchd` (data, 쓰기 가능) 에 job 추가 | 안에 disabled.plist + 빈 config 뿐, job 추가 훅 없음 |
| 4 | `/private/etc/launchd.conf` (launchd.conf) | `/private/etc` 도 sealed root, launchd 에 관련 문자열 없음 |
| 5 | `launchctl setenv VAR …` 로 env 주입 영속화 | 같은 부팅에서만 유효 — 재부팅 후 빈 값 |
| 6 | `launchctl setenv DYLD_INSERT_LIBRARIES /private/var/tmp/ret1test.dylib` → bootstrap→kickstart | daemon 은 unpatched 로 기동(`UIK bumped → Unactivated`), diag11.log 없음 → **무효** (AMFI/SIP 또는 env 미전달) |
| 7 | `launchctl bootstrap system <plist>` (kickstart "Could not find service" 대응) | 로 부팅 중 재등록은 성공(유효한 우회) — 단, 영속 아님 |
| 8 | `launchd` 바이너리 문자열에서 job 경로 조사 | (조사만) 추가 경로 없음 |
| 9 | `/private/var/tmp` 에 툴 두고 계속 쓰기 | 부팅 시 비어버림(`/private/var/tmp` cleared) → 매번 재업로드 |
| 10 | PALERA1N 덤스 (TweakLoader/payload) 재현 | `/cores/sbin/launchd`→payload, `/cores/dyld` 가 `JB_TWEAKLOADER_PATH` 읽음 → ramdisk overlay 전용 |
| 11 | disk 의 binary patch (스냅샷 없이) | reboot 후 revert |
| 12 | 새 스냅샷 create → reboot | 반영 안 됨 (booter 는 같은 이름 스냅샷) |
| 13 | dd 로 패치 → 스냅샷 create → reboot | (1차 시도) 무효 — **dd 경로 오류**: `/cores/binpack/usr/bin/dd` 없음 |
| 14 | dd 로 패치 (문자열을 그대로) | 무효 — xxd -r -p 빠뜨림(ASCII 16바이트)。 |
| 15 | `snapctl` entitlement 없이 snapshot | EPERM |
| 16 | `fs_snapshot_rename` 없이 / 이름 그대로 reboot | (위 12) 반영 안 됨 |
| 17 | 새 스냅샷을 원래 이름으로 rename → reboot | **성공 → 패치 유지!** |

### 2.7 자원 / 기타

| # | 시도 | 결과 |
|---|---|---|
| 1 | 인터넷 복구가 2005F/2100F/2500F 로 실패 | 네트워크 문제 (핫스팟에서도) |
| 2 | 호스트 재시작으로 /tmp (t2ssh.exp, dylib 들) 소실 | 재업로드 반복 |
| 3 | 전원 꺼짐/충전 안됨 (battery) | 충전하고 SMC 리셋 후 복구 |
| 4 | `nvram boot-args="-v"` (verbose) | 부팅 로그 옵션 이후 부팅 불가 — 삭제함 |
| 5 | `boot-args` 에 `amfi_get_out_of_my_way=1` | (있던 값) — 별도 코드 주입 실험에는 무효 |
| 6 | QEMU/UTM 시뮬레이션 (동작 대조) | 분석만 |
| 7 | (있던) `target-mode` 가 잔류 | 관리 안 됨; 재시동 |
| 8 | `date`/`timeout`/`sort`/`tr` 명령 없음 (busybox) | 대용 |

---

## 3. 시간대별 연대기 (실패 중심)

| 시기 | 한 일 |
|---|---|
| 12/22 | 11.0 기기(iBridge2,14): UCRT 체인 빌드 → 오류 0x90105/0xa0120 → slide 버그 → mprotect→remap 로 verify_ucrt 성공 → 재부팅 영속화 검증 (성공) |
| 12/23 | 8.4 기기(iBridge2,3): patch84b → Activated; hactivation (per-boot); TDM (Thunderbolt) 및 asr 복제; `nvram target-mode` 무효 |
| 12/24 | DFU Revive 로 8.4→11.0.1; UIK 재검토; nvram/기타 조작 다수; 1TB 11.0.1 화; hactivationEnabled 등 |
| 12/25 | 디스크 patch → reboot → revert ("sealed 불가" 결론); 11.0 IPSW downgrade 거부; SystemVersion falsify; TDM/various |
| 12/26 | kernelcache patch → boot fail → recovery; nvram -m; TDM 등; 토글류 |
| 12/27 05:17 | **Mac 지우기 직후** → DFU → ret1 + ucrt → Activated(비프음). "성공!!" → 문서 |
| 12/27 13:37~ | 재부팅 후 비프음 없음 → #2 조사 → launchd/setenv/DYLD 무효 → snapshot EPERM → entitlement 발견 → dd/xxd 실패 → 스냅샷 이름 교체 → **성공** → enabled 화 |
| 12/27 14:21 | **TDM 단축키 성공** |

---

## 4. 왜 그런 전제가 생겼나 (인지·운영)

- **"성공 상태 유지 = 이대로 됐다"** — disabled 로 검증을 피해 state 를 유지한 것을 성공으로 착각.
- **"root 권한이면 전부 된다"** — `fs_snapshot_*` EPERM 을 "불가능"으로 단정. entitlement 확인 안 함.
- **"한 번 실패 = 그 경로 없음"** — 12/25 디스크 패치 원복 → "sealed" 결론. 그 "왜" 를 더 파보지 않은 것.
- **표면 증상 추적에 집중** — TDM·버전·NVRAM 등만 추적 → 근본(활성화/검증 통과) 를 늦게.
- **세션·기기 분산** — 500GB(iBridge2,3) vs 1TB(iBridge2,14), Greeting 세션 vs 이 세션 → 같은 시도 반복 / 착각 승계.
- **/tmp 초기화·호스트 재시작** — t2ssh.exp·iproxy·dylib 를 매번 재준비.

---

## 5. 전제를 깨준 전환점 (12/27)

1. 13:37 사용자: "한 번 부팅되고 나서 비프음이 안 들린다" → 지속성 문제 제기
2. 13:44 "부팅 때마다 달라질텐데 자동으로 적용할 방법?" → #2 조사 시작
3. launchd·setenv·DYLD 전부 무효 → 스냅샷 시선
4. `fs_snapshot_list` 성공(이름 확인) → create/delete EPERM
5. `ldid -e` entitlement 전수조사 → fsck_apfs 등 → ldid 로 권한 부여 → create 성공
6. 새 스냅샷을 **원래 이름으로 rename** → reboot → **패치 유지 확인**
7. `launchctl enable mobileactivationd` → reboot → `Successfully validated production UCRT.` → **enabled + Activated**
8. → **비프음 + TDM 단축키 성공**

---

## 6. 교훈 / 재발 방지 체크리스트

- [ ] "검증을 피해 state 를 지켰다"(disabled, uchg 등) 와 "**검증을 통과한다**"(패치) 를 구분할 것.
- [ ] "EPERM → 불가능" 이라 단정하지 말고 **누가·무슨 entitlement 가 가능한지** (`ldid -e` 전수조사) 확인.
- [ ] "한 번 원복됐다" 로 그 길을 버리지 말 것 — **왜 원복됐는지**(스냅샷? 구조? 이름?) 확인.
- [ ] TDM 안 뜸의 1순위 원인은 펌웨어 설정이 아니고 **활성화(Activated) 상태인지 (비프음)**.
- [ ] 버전/다운그레이드로 먼저 가지 말 것.
- [ ] 세션이 바뀌면 이 문서와 RUNBOOK 를 먼저 읽고 가정을 승계할 것.
- [ ] 기기·초기화마다 바뀌는 것 (container UUID, 스냅샷 이름, ucrt) 을 하드코딩하지 말 것.
- [ ] `dd` 는 `/cores/binpack/bin/dd`, hex 는 `xxd -r -p`, 스냅샷은 **이름 rename** — 그때의 3대 함정.
