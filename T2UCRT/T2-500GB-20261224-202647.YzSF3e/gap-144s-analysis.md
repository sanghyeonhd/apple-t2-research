# 2026-12-23 21:57:19 → 21:59:43 UTC “144초 공백” 추적
(기존 sysdiagnose만 사용, 읽기 전용. bridgeOS 통합로그를 --info --debug로 재추출 + macOS 통합로그 대조)

## 결론 (근거 포함)
1. **재부팅 없음.** 이 구간에 해당하는 bridgeOS `=== system boot` 는 세션 전체에서 21:50:37.030 한 번뿐이고,
   BootSessionUUID `241B85CA-D4F9-46A7-8309-09B4821A0309` 은 20:26 KST dumpstate 의 BootSessionUUID 와 같다.
   (archive 전체에서 “system boot” 줄은 1개, 로그 범위 21:50:37 → 11:26:24 UTC)
2. **604 는 '실패 응답 후 종료' 패턴.** 21:57:19 “Invalid UDID”→Unactivated 뒤
   21:57:22.493 containermanagerd: “invalidated because the client process (pid 604) either cancelled the connection or exited”.
   * 604 에 대한 crash/ReportCrash 없음. 앞선 시도들(586→21:56:56.422, 595→21:57:06.499)도 똑같은 문구로 끝남 → 정상적인 시도 종료.
3. **그 사이 PID 778 이 존재했고 fatal crash 했다.** 21:57:51.390 ReportCrash 기동 →
   21:57:51.422 `Parsing corpse data for pid 778` → 21:57:51.615 `Formulating fatal 309 report for corpse[778] mobileactivationd`
   → 21:57:51.625 crash report 생성: `/private/var/mobile/Library/Logs/CrashReporter/mobileactivationd-2026-12-23-215751.ips`
   → 21:57:51.448 ASI: `dyld config: DYLD_INSERT_LIBRARIES=/cores/binpack/usr/lib/systemhook.dylib DYLD_LIBRARY_PATH=/cores/binpack/usr/lib/libroot`
   (즉 palera1n 램디스크/tweak 주입 상태에서 돈 프로세스). 778 의 로그는 mobileactivationd.log.2 에 없다 (crash 로 파일로그 유실 추정).
4. **939 는 crash 다음의 새 on-demand 기동.** 21:59:43.581 container lookup 부터 관측, 같은 초 파일로그에
   “Mobile Activation Startup” → “Successfully validated production UCRT.” → “Activation State: Activated”.
   기동 계기(누가/무엇이 XPC 요청을 보냈는지)는 그 시기 launchd 통합로그가 없어(이 아카이브의 launchd 라인은 09:20 UTC 이후만 보존) 미확정.
   다만 시도마다 매번 새 PID(86→…→604) 였던 전례 = on-demand 서비스.
5. **공백 구간에 UCRT 발급(서버 통신)·저장·재부팅 흔적 없음.** 그 창의 unified log 173줄(debug 포함)은 powerd 배터리 주기 로그와
   ReportCrash 관련만 있고, UCRT/CopyUCRTRequest/CreateActivationInfo 같은 기록은 없다. UCRT “검증”은 21:59:43 939 에서 일어남.
   (발급 요청은 macOS가 아니라 T2 파일로그·unified 어디에도 이 구간에는 없음)

## 시간 보정
- bridgeOS 통합로그·파일로그 = **UTC**. macOS sysdiagnose 통합로그 = **KST(UTC+9)**.
   근거: macOS `=== system boot` 2026-12-24 **07:01:19.417** KST ↔ bridge 22:01:19.56x UTC 시간대 사건과 일치.
   성공 21:59:43 UTC = 06:59:43 KST → macOS 부팅(07:01:19 KST)까지 96초.
- **21:57:19 UTC = 06:57:19 KST**, 21:59:43 UTC = 06:59:43 KST. (아래 표 UTC 기준)
- clock adjustment (전체 unified log “=== system wallclock time adjusted”):
   21:50:45.047 (부팅직후) / (성공 후) **22:01:19.567 → 시각이 2026-12-22 20:18:54.360 으로 점프** / 22:01:43.131 원복 →
   22:02:05.349 / 22:20:01.791 / 22:25:48.385 … 계속.
  ⇒ mobileactivationd.log.2 217행 이하의 `Tue Dec 22 20:18:55 2026 [939]` 들은 이 시계逆跳의 잔재(시간순 아님).
  ⇒ **21:57:19~21:59:43 구간 안에는 clock adjustment 없음** → 이 구간의 상대 순서는 신뢰 가능.

## 원문 타임라인 (UTC; 괄호 안 KST)
| UTC | KST | 원문 / 사건 |
|---|---|---|
| 21:50:37.030 | 06:50:37 | `=== system boot: 241B85CA-D4F9-46A7-8309-09B4821A0309` (unified L2) |
| 21:50:45.047 | 06:50:45 | `=== system wallclock time adjusted` (L24) |
| 21:57:18 | 06:57:18 | log.2 L176 `[604] Mobile Activation Startup` (build 24P6010, J680AP, iBridge2,3) |
| 21:57:18 | | log.2 L193 `dealwith_activation: Failed to verify UCRT. … Code=-1 "Invalid UDID."` |
| 21:57:18 | | L194 `delete_an_item: Successfully deleted …/8275CA0A…/Library/activation_records` |
| 21:57:18-19 | | L195-197 `handle_deactivate: UIK bumped.` / `UIK committed.` / `dealwith_activation: Activation State: Unactivated` |
| 21:57:19.764 | 06:57:19 | containermanagerd sandbox token for systemgroup…mobileactivationd (604 관련 마지막 근처) |
| 21:57:22.493 | 06:57:22 | `containermanagerd[44:664] … invalidated because the client process (pid 604) either cancelled the connection or exited` (debug L22) |
| 21:57:51.390 | 06:57:51 | `ReportCrash[779:a95] ReportCrash (unified) launched in agent mode` |
| 21:57:51.422 | | `Parsing corpse data for pid 778` (L54) |
| 21:57:51.448 | | `ASI found [dyld] (sensitive) 'dyld config: DYLD_INSERT_LIBRARIES=/cores/binpack/usr/lib/systemhook.dylib DYLD_LIBRARY_PATH=/cores/binpack/usr/lib/libroot '` (L58) |
| 21:57:51.615 | | `Formulating fatal 309 report for corpse[778] mobileactivationd` (L62) |
| 21:57:51.625 | | `client log create type 309 result success: /private/var/mobile/Library/Logs/CrashReporter/mobileactivationd-2026-12-23-215751.ips` (L88) |
| 21:59:43.581 | 06:59:43 | `mobileactivationd[939:c00] … Requesting container lookup` (debug L99) → 939 기동 |
| 21:59:43 | | log.2 L198 `[939] Mobile Activation Startup` (L199 build 24P6010, L209 should_hactivate false) |
| 21:59:43 | | log.2 L215-216 `dealwith_activation: Successfully validated production UCRT.` → `Activation State: Activated` |
| 21:59:47.678 | 06:59:47 | containermanagerd: pid 939 connection invalidated (연결 종료일 뿐 종료 아님; 939 는 계속 살아있음) |
| 22:01:19.417 | 07:01:19 | (macOS) `=== system boot: 03E7F0A3-092F-414D-A413-978F5A79D484` — 96초 후 macOS 부팅 |
| 22:01:19.567→.36 | 07:01:19 | bridge clock `→ 2026-12-22 20:18:54.360` 으로逆跳 |
| 22:01:43.131 | | `=== system wallclock time adjusted` (원복) |

## 시도 이력 (같은 boot 세션, 21:51→21:59)
| 시작 UTC | PID | 결과 (dealwith_activation) |
|---|---|---|
|21:51:44|86|Failed to verify UCRT … "Invalid Serial." → Unactivated|
|21:54:50|246|Failed to load UCRT → Unactivated|
|21:55:01|255|Invalid UIK/UCRT: "Failed to verify UCRT with UIK pub key." → Unactivated|
|21:55:19|403|Failed to load UCRT → Unactivated|
|21:55:29|414|Invalid UIK/UCRT … → Unactivated|
|21:56:22|562|Invalid Serial → Unactivated|
|21:56:52|586|Failed to load UCRT → Unactivated|
|21:57:02|595|Failed to verify UCRT … "Failed to query UCRT device identifiers." → Unactivated|
|21:57:18|604|Invalid UDID → Unactivated → (21:57:22 conn 종료)|
|—|**778**|**(crash 21:57:51, fatal 309; file log 없음)**|
|21:59:43|939|Successfully validated production UCRT → **Activated**|

## 확인된 것 / 미확인
- 확인: 재부팅 없음(단일 boot 세션), 604 후 crash(778), 21:59:43 939 success, 공백 중 UCRT 서버요청/저장 흔적 없음.
- 미확인: 604 를 종료시킨 주체(직접 기록 없음; crash 아님), 778 의 crash 사유(보고서 본문 없음), 939 를 띄운 XPC 요청 주체(launchd 로그 결손).
- 778 crash report 본문은 이 Mac 에 `/Library/Logs/DiagnosticReports/ProxiedDevice-Bridge/Retired/mobileactivationd-2026-12-23-215751.ips` (root 전용, 12448B) 로 존재 — sysdiagnose 에는 없음, 사용자 권한으론 read 불가.
- 이 아카이브에서 launchd 통합로그는 2026-12-24 09:20 UTC 이후만 보존되어 있어(그 이전은 로그 로테이션) 기동 결정을 볼 수 없음.

## 부록 — PID 778 crash report 본문 (관리자 인증으로 읽음: /tmp/mobileactivationd_778.ips, 원본 .../Retired/…215751.ips)
- header: timestamp `2026-12-23 21:57:51.00 +0000`, os_version `Bridge OS 11.0.1 (24P6010)`, bug_type 309, incident 3C7DA83B-F95F-4D39-B6E1-0899BDB37BCA
- captureTime 21:57:51.4012, **procLaunch 21:57:51.3555** → **부팅후 450초**, 수명 **약 46 ms**.
- exception: `EXC_BAD_ACCESS` / `SIGSEGV` / `KERN_INVALID_ADDRESS at 0x7c3c1188e548dd37`
  codes `1, 0x7c3c1188e548dd37`; termination SIGNAL 11 "Segmentation fault: 11", byProc exc handler
- faultingThread 0 = main thread (queue com.apple.main-thread), 33 frames.
- **stack (top→):**
  0 `__CF_IS_OBJC` (CoreFoundation)  1 `CFStringGetCString + 84` (CoreFoundation)
  2 libMobileGestalt.dylib +0x5470   3 libMobileGestalt.dylib +0x5f48 (기호 없음)
  4 **`init + 432` in image `a` = /cores/a** (uuid c3c517f1-4683-3416-9f69-9a86a19eb452, base 0x100b58000, 32KB)
  5.. dyld `findAndRunAllInitializers` … ← **/cores/a 의 constructor(정적 초기화) 안에서 MobileGestalt 문자열 API 호출 중 크래시**
- 사용 이미지: /cores/binpack/usr/lib/systemhook.dylib (uuid deab7dd0-…), /usr/libexec/mobileactivationd (b75eb50d-70a8-314e-93a5-2b40a723f6ec),
  /cores/a, /cores/usr/lib/dyld.
- `vmRegionInfo`: 0x7c3c1188e548dd37 "is not in any region" — 전형적인 garbage pointer (읽을수 없는 주소).
- 결론: 778 은 /cores/a 의 static initializer 가 MobileGestalt→CFStringGetCString 경로에서 bad pointer → SIGSEGV 로 즉사.
  ⇒ 이후 939 기동 때는 /cores/a 가 교체됐거나 다른 UCRT 등 입력이 달라 성공했을 것(로그만으론 diff 미확인).

## 22:01:19 UTC system boot 의 성격 / 직전 shutdown 신호
- **macOS 부팅이다** (T2/bridgeOS 재부팅 아님). macOS 통합로그 첫 줄:
  `2026-12-24 07:01:19.417 Ts [0:0] === system boot: 03E7F0A3-092F-414D-A413-978F5A79D484` (07:01:19 KST = 22:01:19 UTC).
  이 아카이브에서 06:5x대(macOS) 로그는 0줄 — 이 런의 macOS 세션은 07:01:19에 시작.
- bridge 쪽은 같은 boot 세션 유지: system boot 는 21:50:37.030 하나뿐(241B85CA…), 22:01:19 부근에 새로운 bridge boot/UUID 없음.
- **직전 shutdown/reboot 신호 없음**: bridge unified log(기본 dump + `--info --debug`, 21:50:37→22:01:19) 에서
  shutdown|reboot|power off|halt|SIGTERM|restart|shutdownctl 검색 0건 (debug 83줄에도 없음).
- 그 대신 보이는 macOS 부팅 진입 직전 시퀀스:
  - `22:01:16.434` usermanagerd[48] keybagd.xpc 연결 → `.681 CREATED a keybag for the user`
    → `.683 Created user 502` → `usermanagerd createUserSession_BridgeOS posting notification: com.apple.mobile.keybagd.user_started`
    → `Loaded User Session with ID 502`
  - `22:01:18.257` powerd `Process kernel_task.0 Released Idle Sleep Preventer "AppleUSBVHCIDeviceController"`
  - `22:01:19.201` powerd Released Idle Sleep Preventer "AppleARMBacklight"
  - `22:01:19.557` AppleUVCCamera UvcVHCICameraController create → `.567` USB service … → `.568` Create UvcCamera
  - macOS: `/var/log/system.log`: `Dec 24 07:01:19 localhost bootlog[0]: BOOT_TIME 1798063279 417968`
- macOS `/var/log/system.log` 에서 07:01:19 BOOT_TIME 직전의 마지막 기록은 `Dec 23 05:26:54 … login[98924]: USER_PROCESS`
  (복제 전 원본 맥 시절기록) → 그 직전에 **SHUTDOWN_TIME 기록 없음**. (이 파일에서 첫 SHUTDOWN_TIME 은 07:25:34.)
- 해석: 정상 종료/리셋 로그 없이, bridgeOS 가 살아 있는 그 상태에서 usermanagerd 의 user session 생성과 함께
  macOS (x86_64) 부팅으로 바로 전환됨. "T2 재부팅"이 아니라 **macOS 부팅 전환**이며,
  직전 로그에 shutdown/reboot 를 지시한 기록은 발견되지 않음(누가/무엇이 트리거했는지는 미기록).
  (직후 22:01:19.567 에서 bridge 시계가 2026-12-22 20:18:54 로 역점프 → 22:01:43 원복.)

## 22:01:16 usermanagerd createUserSession 트리거 / 사용자 입력 / macOS 로그 (추가 추적)
### 1) 트리거 — 호출자 명시 없음, "macOS 부팅 핸드오프" 패턴
- unified log 21:59:43→22:01:19 에서 **usermanagerd 를 호출한 XPC 클라이언트 이름은 안 남음**.
  주변 프로세스는 usermanagerd/powerd/multiversed/softwareupdated/dfrd/AppleUVCCamera/containermanagerd/mobileactivationd/UserEventAgent 뿐.
  loginwindow/SetupAssistant 를 비롯한 macOS 프로세스는 이 시각에 없음(macOS 미기동). mobileactivationd 도 21:59:43↔22:02:06 사이 파일로그 없음 → 호출자 아님(증거상).
  launchd 통합로그는 그 시기 이 아카이브에 없음(보존은 09:20 UTC 이후) → spawn 경로 미확인.
- usermanagerd 파일로그(usermanagerd.log.0) 1520행: 22:01:16.274330Z `In UserSessionConfigured` 로 시작 → (기존 uid502 세션 제거·재생성) → `.679853 Created user 502`
  → `.679888 usermanagerd createUserSession_BridgeOS posting notification: com.apple.mobile.keybagd.user_started` → `Loaded User Session with ID 502`.
  ※ 같은 22:01:16 의 이 "In UserSessionConfigured" 줄은 unified log 에는 없고 파일로그에만 있음.
- **이 시퀀스는 매 macOS 부팅 직전에 반복**된다(같은 아카이브): 22:25:50.528 → boot 22:25:52.595 / 02:13:43.364 → boot 02:13:45.418 /
  09:26:42.040 → boot 09:26:44.085 / 10:45:38.416 → boot 10:45:40.478 ; 모두 boot 2~3초 전.
  (그리고 21:50:44.918 = usermanagerd 시작 직후에도 1회.)
- 늦은 부팅(09:26:42, 10:45:38)에서는 그 직전에 **multiversed(multiverse multiboot) `Received 'EFBS' value 3 → 20`, kernel MacEFIManager
  `kSMCNotifyBootStatus newState=17`** 등 T2 boot-status 흐름이 연이어 찍힘 → usermanagerd UserSessionConfigured.
  (22:01:16 직전에는 그 EFBS/SMC 줄이 unified 로그에 없음 — 그 시각대 kernel/multiversed 로그가 보존 안 됨. 하지만 타이밍·메시지·후속 flow 동일.)
- ⇒ 직접 호출자 필드는 미기록. 정황상 사용자 UI 조작이 아니라 **macOS 부팅/T2 boot-status 핸드오프의 정상 단계**(매 부팅 반복).
### 2) 사용자가 화면에서 뭘 눌렀나 — 증거 없음
- 21:59:43→22:01:19 (96초) 로그에 "계속/다음/Apple ID 입력" 같은 UI 문자열 자체가 없음 (macOS UI 아님, bridgeOS UI 로그 그런 것 없음).
- 유일한 activity 성격 줄: `22:00:49.682 powerd[35] systemLoad Activity changes from 0x0 to 0x1 … hidActive:1 displayOff:0`
  → HID activity 1. 그러나 **같은 패턴이 다른 macOS 부팅 직전에도 반복**(09:26:39.890, 10:45:34.517, 02:27:38.841, 22:25:50 전 등) → 부팅/화면 wake 단계로 보임. 특정 입력 아님.
- hidd/backboardd/터치 이벤트 로그 없음; dfrd Touch Screen power 토글은 22:01:19.047 부터(부팅 시점). ⇒ **사용자 조작의 증거 없음(자동 진행으로 보임)**.
### 3) 그 96초의 macOS 쪽 로그 — 없음
- macOS 통합로그 아카이브 첫 줄이 `2026-12-24 07:01:19.417 … system boot` → 그 이전(07:00:00–07:01:19) 0줄, 06:5x도 0줄.
  macOS는 07:01:19에 부팅했기 때문. `activation succeeded → proceed to boot` 같은 macOS 로그는 존재하지 않음(그 시각 macOS 미실행).
- /var/log/system.log 도 07:01:19 `BOOT_TIME` 이전에는 Dec 23 05:26 기록까지 비어 있음(앞서 확인).

## 22:01:1x 부팅 핸드오프 "원인 명령/프로세스" 재확인 — EFBS/SMC 로그는 이 부팅이 아니다
- **정정**: `multiversed … Received 'EFBS' value 3/20/16/17` 와 `kSMCNotifyBootStatus newState=17` 은 이 아카이브에서
  **2026-12-24 09:26:38–42 UTC** 와 **10:45:36–38 UTC** 두 부팅에만 있다 (EFBS 총 14줄). **22:01:16 부근엔 0줄.**
  (해당 부팅들의 순서: 09:26:42.035 EFBS 17 → 09:26:42.040 usermanagerd In UserSessionConfigured → 09:26:44.085 macOS boot;
   10:45:38.411 EFBS 17 → .416 usermanagerd → 10:45:40.478 macOS boot.)
- 22:01:16 직전 unified 로그엔 SMC/EFBS/multiversed-boot-status/kernel 문장이 전혀 없음(그 시각대 kernel·multiversed 로그 미보존),
  shutdown/reboot/SIGTERM 0건, inbound RemoteXPC/SSH(dropbear) 로그 0건(아카이브에 dropbear 라인 자체가 없음).
- 그 시각의 첫 관측점은 usermanagerd 파일로그 `22:01:16.274330Z In UserSessionConfigured` 뿐(호출 XPC 이름 없음; unified 에는 이 줄도 없음).
- 22:00:49.682 powerd `Activity 0x0→0x1 … hidActive:1` 는 유일한 pre-event 이지만,
  다른 부팅 직전(09:26:39.890, 10:45:34.517, 02:27:38.841)에도 나오고 일부 부팅(02:13:43 등)엔 없음 → 부팅/디스플레이 wake 로 추정, 명령 아님.
- ⇒ **22:01:1x 핸드오프를 일으킨 명령/프로세스는 보존된 로그에 기록돼 있지 않다(미확인).**
  후보: (a) multiversed/SMC boot-status 경로(다른 부팅에서 관측; 이번엔 로그 결손), (b) 램디스크 SSH 세션에서의 reboot 명령
  (dropbear 기록 없음), (c) host 측 multiboot 요청(로그 없음). — 확정 근거 없음.
- 검색 명령: grep EFBS bridge archive → 14줄(09:26/10:45만); grep 22:01 EFBS → 0; unified `=== system boot` 1개(21:50:37);
  greps shutdown|reboot|SIGTERM|SSH|dropbear in 21:50:37–22:01:19 → 0.
