# checkm8 원리와 오픈소스 구현체

**checkm8은 Apple SecureROM(부트롬)의 USB DFU 처리 코드에 있는 use-after-free 취약점(CVE-2019-8900)을 이용한 익스플로잇이다.** 롬에 새겨진 코드라 소프트웨어 업데이트로 고칠 수 없다. A5부터 A11까지와 T2(T8012) 칩이 대상이다. 2019년 9월 axi0mX가 `ipwndfu`로 공개했다. checkra1n과 palera1n은 이 익스플로잇으로 얻은 부트롬 코드 실행을 탈옥으로 확장한 도구다.

관련 오픈소스 166개(GitHub 159개, Gitee 6개, GitLab 1개)를 [checkm8-oss/](checkm8-oss/)에 분류별로 클론했다. 전체 목록은 [checkm8-oss/REPOS.md](checkm8-oss/REPOS.md)에 있다. 코드는 읽기만 했고 빌드하거나 실행하지 않았다.

## 1. 동작 원리

### 배경: DFU 모드와 IO 버퍼

DFU 모드의 SecureROM은 USB 제어 전송으로 펌웨어 이미지를 받는다. DFU에 진입하면 힙에 IO 버퍼(0x800바이트)를 할당한다. 호스트가 `DFU_DNLOAD` SETUP 패킷을 보내면 롬은 전역 변수 세 개에 데이터 단계 상태를 기록한다.

| 전역 상태 | 의미 |
|---|---|
| 데이터 버퍼 포인터 | 이어지는 데이터 패킷을 복사할 곳, 즉 IO 버퍼 |
| 예상 길이 | SETUP의 `wLength` |
| 현재 위치 | 지금까지 받은 바이트 수 |

### 취약점: 해제 후에도 남는 포인터

1. 호스트가 `DFU_DNLOAD` SETUP을 보내고 데이터 단계를 일부러 끝내지 않는다. 비동기 전송을 아주 짧은 타임아웃으로 걸었다가 취소하는 방식이다.
2. 이어서 `DFU_CLR_STATUS`(ipwndfu에서는 요청 번호 4)를 보내거나 USB를 리셋해 DFU를 종료시킨다. 이때 IO 버퍼는 해제된다.
3. 그러나 전역 데이터 단계 상태는 초기화되지 않는다. 포인터가 해제된 버퍼를 계속 가리킨다.
4. DFU가 다시 시작된 뒤 호스트가 데이터 패킷을 보내면 롬은 이미 해제된 메모리에 그 데이터를 쓴다. 이것이 use-after-free 쓰기다.

### 익스플로잇: 힙 배치와 콜백 덮어쓰기

UAF 쓰기만으로는 부족하다. 다음 DFU 사이클의 새 IO 버퍼가 해제된 자리에 다시 할당되면 아무 일도 일어나지 않는다. 그래서 힙을 미리 정렬한다(heap feng shui).

- **요청 객체 누수(leak):** USB 요청마다 `usb_device_io_request` 객체가 힙에 생긴다. `wLength`가 패킷 크기 0x40의 배수(0x40, 0xC0)이면 ZLP(zero-length packet) 처리 때문에 객체가 남는다. 배수가 아니면(0x41, 0xC1) 남지 않는다. ipwndfu의 `leak`/`no_leak`, `usb_req_leak`/`usb_req_no_leak`가 이 차이를 이용한다.
- **엔드포인트 정지(stall):** 응답을 끝내지 않은 요청으로 EP0를 막아 뒤 요청들이 큐에 쌓이게 한다.
- **칩별 차이:** A9X, A10, A10X, A11에는 요청 객체가 DFU 종료 후에도 남는 별도 누수가 있다. 그래서 `large_leak` 설정으로 객체를 대량으로 남긴다. A7~A9는 `hole` 값만큼 빈 자리를 만드는 방식을 쓴다.

정렬이 끝나면 새 IO 버퍼는 다른 곳에 할당된다. 옛 버퍼 자리에는 요청 객체들이 놓인다. 이후 보내는 데이터가 이 객체의 `callback`과 `next` 필드를 덮어쓴다. USB 리셋이 일어나면 롬이 대기 중인 요청을 정리하면서 덮어쓴 콜백을 호출한다. 이 콜백 체인으로 롬 함수를 인자와 함께 차례로 부른다(ROP와 비슷하다). 이 방식으로 페이지 테이블 권한을 바꾸고 셸코드로 점프한다.

### 페이로드가 하는 일

- 이미지 서명 검사(image4 sigcheck)를 패치해 서명되지 않은 iBSS/iBEC를 받아들이게 한다.
- USB 시리얼 번호 뒤에 ` PWND:[checkm8]`을 붙인다. 도구들은 이 문자열로 성공 여부를 판정한다. 이 상태를 pwned DFU라고 부른다.
- 메모리 읽기·쓰기와 AES 엔진(GID 키) 사용을 위한 사용자 정의 USB 요청 핸들러를 심는다. gaster는 이 핸들러로 펌웨어 KBAG을 복호화한다.

### 한계

| 항목 | 내용 |
|---|---|
| 지속성 | 없다(tethered). 재부팅하면 다시 DFU에 넣고 익스플로잇을 실행해야 한다. |
| 접근 조건 | USB 물리 연결과 DFU 진입이 필요하다. 원격 공격은 불가능하다. |
| SEP | SEP는 별도 롬으로 동작한다. checkm8만으로 SEP와 패스코드로 보호된 데이터는 열리지 않는다. |
| A12 이후 | Apple Wiki에 따르면 UAF 자체는 A12와 A13에 남아 있다. 다만 추가 메모리 누수가 없어 checkm8 방식으로는 익스플로잇할 수 없다. 2026년에 공개된 usbliter8은 USB 컨트롤러(DWC2)의 DMA 버퍼 결함이라는 다른 버그로 A12/A13을 공략한다([09-after-checkm8-a12-a13](checkm8-oss/09-after-checkm8-a12-a13)). |
| 성공률 | 타이밍에 의존해 실패할 수 있다. palera1n 문서는 AMD 데스크톱 CPU 호스트에서 성공률이 낮다고 적고 있다. |

## 2. 클론한 저장소

GitHub에서 `checkm8`, `ipwndfu`, `pongoOS`, `gaster`, `checkra1n`, `palera1n`, `securerom`, `bootrom exploit`, `limera1n`, `bridgeOS`, `t8012` 등으로 검색했다. Gitee는 검색 API가 결과를 주지 않아 웹 검색으로 찾았다. 저장소별 원본 주소, 최종 커밋, 크기는 [REPOS.md](checkm8-oss/REPOS.md)에 있다.

| 분류 | 개수 | 크기 | 내용 |
|---|---|---|---|
| [01-checkm8-implementations](checkm8-oss/01-checkm8-implementations) | 32 | 157MB | checkm8 익스플로잇 구현체. C, Rust, Java, Swift, WebUSB, Windows 드라이버 포트 포함 |
| [02-hardware-ports](checkm8-oss/02-hardware-ports) | 16 | 201MB | Arduino, Raspberry Pi Pico, RPi용 하드웨어 포트(주로 A5) |
| [03-ipwndfu-forks](checkm8-oss/03-ipwndfu-forks) | 22 | 77MB | 칩 지원 추가, Python 3 포팅, 서명 패치 등 기능이 다른 ipwndfu 포크 |
| [04-checkra1n-pongoos](checkm8-oss/04-checkra1n-pongoos) | 27 | 1.5GB | pongoOS와 그 모듈, checkra1n 툴체인, xnuspy 등 |
| [05-palera1n](checkm8-oss/05-palera1n) | 11 | 215MB | palera1n 본체와 jbinit, iBoot 페이로드, BridgeOS SDK |
| [06-boot-downgrade-tools](checkm8-oss/06-boot-downgrade-tools) | 22 | 724MB | Fugu, ra1nsn0w, 테더드 부팅, 다운그레이드, nonce 설정, 램디스크 도구 |
| [07-securerom-iboot-analysis](checkm8-oss/07-securerom-iboot-analysis) | 12 | 7MB | SecureROM·iBoot 분석용 IDA/Ghidra/Binary Ninja 로더, 복호화·패치 도구 |
| [08-earlier-bootrom-exploits](checkm8-oss/08-earlier-bootrom-exploits) | 8 | 7MB | limera1n, SHAtter, alloc8 등 checkm8 이전 부트롬 익스플로잇 |
| [09-after-checkm8-a12-a13](checkm8-oss/09-after-checkm8-a12-a13) | 4 | 19MB | A12/A13용 usbliter8과 이를 쓰는 도구 |
| [10-linux-on-checkm8](checkm8-oss/10-linux-on-checkm8) | 4 | 78MB | checkm8로 Linux를 부팅하는 프로젝트 |
| [11-papers-talks](checkm8-oss/11-papers-talks) | 2 | 5MB | 대학 수업 논문과 발표 자료 |
| [gitee](checkm8-oss/gitee) | 6 | 195MB | Gitee에만 있거나 GitHub 원본과 내용이 다른 저장소 |

전체 3.2GB다. 40MB가 넘는 GitHub 저장소 8개와 Gitee의 palera1n 미러는 최신 커밋만 받았다(얕은 클론). 그래도 `checkra1n/toolchain`은 미리 빌드된 컴파일러가 들어 있어 1.4GB를 차지한다. 디스크 여유가 약 9GB뿐이니 필요 없으면 이 폴더부터 지워도 된다.

### 먼저 볼 저장소

| 폴더 | 내용 |
|---|---|
| [axi0mX__ipwndfu](checkm8-oss/01-checkm8-implementations/axi0mX__ipwndfu) | checkm8 원본 공개 구현(Python 2) |
| [0x7ff__gaster](checkm8-oss/01-checkm8-implementations/0x7ff__gaster) | checkm8을 C로 다시 구현. T2(cpid 0x8012) 지원, KBAG 복호화 기능 |
| [0x7ff__eclipsa](checkm8-oss/01-checkm8-implementations/0x7ff__eclipsa) | A8, A8X, A9용 checkm8 PoC. 성공하면 ` PWND:[eclipsa]` 표시 |
| [LinusHenze__ipwndfu_public](checkm8-oss/01-checkm8-implementations/LinusHenze__ipwndfu_public) | pwned DFU에서 img4 이미지(iBSS/LLB)를 올리고 서명 검사를 지우는 `rmsigchks.py`를 더한 포크. s5l8960x와 t8011 지원 |
| [pgarba__King](checkm8-oss/01-checkm8-implementations/pgarba__King) | checkm8 C 포트. EljakimHerrewijnen/checkm8의 Python 구현이 이를 바탕으로 했다 |
| [galli-leo__emmutaler](checkm8-oss/01-checkm8-implementations/galli-leo__emmutaler) | SecureROM 퍼징 도구. 퍼징으로 checkm8 버그를 재발견한 과정 |
| [a1exdandy__checkm8-arduino](checkm8-oss/02-hardware-ports/a1exdandy__checkm8-arduino) | Habr 분석글 저자의 iPhone 7용 Arduino PoC |
| [checkra1n__pongoOS](checkm8-oss/04-checkra1n-pongoos/checkra1n__pongoOS) | checkra1n이 checkm8 이후 올리는 부팅 전 실행 환경. 커널 패치파인더(KPF) 포함 |
| [palera1n__palera1n](checkm8-oss/05-palera1n/palera1n__palera1n) | A8~A11과 T2용 오픈소스 탈옥. iOS 15 이상, bridgeOS 5 이상 |
| [LinusHenze__Fugu](checkm8-oss/06-boot-downgrade-tools/LinusHenze__Fugu) | checkm8 기반 첫 오픈소스 탈옥. A10/A10X, iOS 13 |
| [tihmstar__ra1nsn0w](checkm8-oss/06-boot-downgrade-tools/tihmstar__ra1nsn0w) | checkm8 기기용 64비트 테더드 부팅 도구 |

### Gitee 저장소

Gitee에서 찾은 저장소는 대부분 GitHub의 미러였다. 커밋을 비교해 원본과 다른 것만 클론했다.

| 저장소 | 처리 | 이유 |
|---|---|---|
| wanyzh/ipwndfu_public | 클론 | LinusHenze/ipwndfu_public과 HEAD가 다르다 |
| Digits/ipwndfu, n0s/ipwndfu | 클론 | axi0mX 원본과 HEAD가 다르다 |
| mods_mc/PyBoot | 클론 | MatthewPierson/PyBoot와 HEAD가 다르다 |
| liu-yiyangyang/palera1n | 클론(얕음, 모든 브랜치) | 원본에 없는 `checkp4le`, `checkra1n`, `gui` 브랜치가 있다 |
| databuser/pongoOS | 클론 | SylixOS 부팅을 지원하는 pongoOS 포트 |
| osxiaochuan/ipwndfu | 생략 | Digits/ipwndfu와 HEAD가 같다 |
| solitary321/ipwndfu, cracklee/ipwndfu | 생략 | axi0mX 원본과 HEAD가 같다 |
| chenlunzhijian/stablea7 | 생략 | GitLab 원본 devluke/stablea7과 같다. 원본을 클론했다 |
| style00/pongoOS | 생략 | checkra1n/pongoOS의 초기 커밋 하나만 있는 사본 |
| liao-haixun/ipwndfu | 실패 | 로그인을 요구해 익명으로 받을 수 없다 |
| kamado/checkra1n | 생략 | 코드가 없고 checkra1n ISO 바이너리(각 30~130MB)만 있다 |

### 클론하지 않은 저장소

검색 결과 중 다음은 일부러 받지 않았다.

- **활성화 잠금·iCloud·MDM 우회 도구:** tr4mpass와 그 사본들, LIBRE-HACKTIVATOR와 그 사본들, BlackRa1n, Goldra1n, Broque-Ramdisk, CyAss, Onii_Ramdisk, Aurora-Icloud-bypass, hacktivate, checkm8_toolbox, T2 Mac용 bibimbap("Hactivation") 등이다. 도난 방지 기능을 무력화하는 용도라 제외했다.
- **잠긴 기기의 보안 기능을 우회하거나 데이터를 빼내는 도구:** T2 Mac의 펌웨어 잠금을 푸는 efiunlock, T2 Mac에서 사용자 데이터를 추출하는 t2dataextraction과 t8012-DTS, 잠금 화면의 USB 제한을 푸는 usbpatchd, ios_triage다.
- **이름만 같은 무관한 저장소:** 체스 앱, 할 일 목록 등 `CheckM8`이라는 이름의 다른 프로젝트들이다.
- **악성코드 위험이 있거나 내용이 없는 저장소:** 코드 없이 Windows 설치 파일이나 외부 다운로드 링크만 있는 것, 0KB 저장소, 출처가 불분명한 checkra1n Windows 바이너리 배포본이다.
- **단순 사본:** 원본과 내용이 같은 포크와 복사본이다. 단, 원본이 삭제된 usbliter8은 남아 있는 사본 두 개를 받았다.

### checkra1n과의 관계

checkra1n 본체는 공개되지 않은 바이너리다. 오픈소스로 공개된 부분은 pongoOS뿐이다. 실행 흐름은 다음과 같다.

1. checkm8으로 pwned DFU를 만든다.
2. 패치한 부트 단계로 pongoOS를 올린다.
3. pongoOS의 KPF가 XNU 커널을 패치한다.
4. 램디스크와 탈옥 로더를 붙여 부팅한다.

palera1n도 같은 구조를 오픈소스로 구현했다. checkm8 단계에 checkra1n 바이너리나 자체 구현을 쓴다.

## 3. 코드에서 원리 따라가기

| 단계 | ipwndfu | gaster |
|---|---|---|
| stall과 leak 요청 정의 | [checkm8.py:118](checkm8-oss/01-checkm8-implementations/axi0mX__ipwndfu/checkm8.py:118) | [gaster.c:863](checkm8-oss/01-checkm8-implementations/0x7ff__gaster/gaster.c:863) |
| 힙 배치 | [checkm8.py:474](checkm8-oss/01-checkm8-implementations/axi0mX__ipwndfu/checkm8.py:474) | [gaster.c:897](checkm8-oss/01-checkm8-implementations/0x7ff__gaster/gaster.c:897) `checkm8_stage_spray` |
| 데이터 단계 중단(UAF 상태 만들기) | [checkm8.py:490](checkm8-oss/01-checkm8-implementations/axi0mX__ipwndfu/checkm8.py:490) | [gaster.c:848](checkm8-oss/01-checkm8-implementations/0x7ff__gaster/gaster.c:848) `checkm8_stage_setup` |
| 덮어쓰기와 페이로드 전송 | [checkm8.py:503](checkm8-oss/01-checkm8-implementations/axi0mX__ipwndfu/checkm8.py:503) | [gaster.c:1009](checkm8-oss/01-checkm8-implementations/0x7ff__gaster/gaster.c:1009) `checkm8_stage_patch` |
| 콜백 체인 구성 | [checkm8.py:53](checkm8-oss/01-checkm8-implementations/axi0mX__ipwndfu/checkm8.py:53) `usb_rop_callbacks` | 페이로드 어셈블리 `payload_*.S` |
| 칩별 오프셋 | [checkm8.py:426](checkm8-oss/01-checkm8-implementations/axi0mX__ipwndfu/checkm8.py:426) | [gaster.c:514](checkm8-oss/01-checkm8-implementations/0x7ff__gaster/gaster.c:514) |

처음 읽는다면 ipwndfu의 `exploit()` 함수([checkm8.py:463](checkm8-oss/01-checkm8-implementations/axi0mX__ipwndfu/checkm8.py:463))가 가장 짧다. 그다음 gaster에서 같은 단계를 C로 확인하는 순서를 권한다.

## 4. 이 폴더의 A2141과의 관계

- A2141(MacBookPro16,1)의 T2는 checkm8 대상 칩이다. palera1n README의 T2 지원 목록에도 MacBookPro16,1이 있다.
- **checkm8과 위 도구들은 활성화 잠금을 정상적으로 해제하지 않는다.** 활성화 잠금은 Apple 활성화 서버가 기기 일련번호 기준으로 판단한다. T2에서 코드를 실행해도 서버의 잠금 기록은 바뀌지 않는다. 잠금 해제는 [RECOVERY_OPTIONS.md](RECOVERY_OPTIONS.md)의 계정 소유자 제거나 Apple 구입 증명 절차로 진행해야 한다.
- T2는 Intel 쪽 부팅의 신뢰 기반이다. 출처가 불분명한 checkm8 도구를 T2에 실행하면 bridgeOS를 복원한 뒤에도 기기가 오염된 상태로 남을 수 있다(OUCHbar FAQ). 상용 "Checkm8.info" 도구는 이 저장소들과 관계가 없다. 이름만 같은 별도 제품이다.

## 출처

- [Habr: Technical analysis of the checkm8 exploit](https://habr.com/ru/post/472762)
- [The Apple Wiki: checkm8 Exploit](https://theapplewiki.com/wiki/Checkm8_Exploit)
- [CERT/CC VU#941987](https://kb.cert.org/vuls/id/941987/)
- [36C3: The One Weird Trick SecureROM Hates](https://media.ccc.de/v/36c3-11238-the_one_weird_trick_securerom_hates)
- [OUCHbar FAQ](https://paper.dropbox.com/doc/OUCHbar--A9CuZXZu3CBHYb2MzShFKQ2BAQ-OSBDo3SOCEetgQy3cGZqx)
- [palera1n README](https://github.com/palera1n/palera1n)
