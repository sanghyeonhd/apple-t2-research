# checkm9

macOS에서 USB·DFU 장치를 확인하고 Apple 공식 복구 작업의 로그를 정리하는 읽기 전용 진단 도구입니다. HTML 보고서에서 장치 목록, 오류 코드, 복구 단계와 수집 상태를 함께 볼 수 있습니다. 보고서는 로컬에 저장되며 앱이 서버에 데이터를 보내지 않습니다.

## macOS 앱

Finder에서 [Checkm9.app](dist/Checkm9.app)을 더블클릭합니다. [진단 앱 안내](macos/README.md)에서 USB 진단, 로그 분석, 서명 검증, 보고서 저장 방법과 빌드 절차를 확인할 수 있습니다.

## 명령줄과 기존 실행기

명령줄 도구는 Python 3.10 이상과 macOS가 필요합니다. 기본 진단은 외부 Python 패키지 없이 실행됩니다. [서명 검증](#서명-검증)에는 `cryptography`와 `PyNaCl`이 필요합니다.

Finder에서 [Checkm9.command](/Users/deniallee/Desktop/reverse/checkm9/Checkm9.command)를 더블클릭하면 현재 USB 상태와 최근 24시간의 로그를 수집하고 HTML 보고서를 엽니다. 이 실행기는 로그 수집을 최대 120초 기다립니다. 각 실행은 별도 보고서 폴더를 만듭니다.

현재 Mac에서 생성한 [첫 전체 보고서](/Users/deniallee/Desktop/reverse/checkm9/reports/verified-live/report.html)와 [검증 기록](/Users/deniallee/Desktop/reverse/checkm9/VALIDATION.md)도 포함했습니다.

첫 보고서의 오류 18건을 Apple 업데이터 원본과 대조한 [A2141 복원 상세 분석](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/REPORT.md)도 확인할 수 있습니다. 준비 구간의 연결 단절과 복원 중 정상 단계 전환을 구분했으며, 해당 세션의 최종 복원 상태는 성공(`status: 0`)입니다.

추가 USB 오류 6건은 [USB 요청·전원 상세 분석](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/REPORT.md)에서 커널과 전원 로그로 대조했습니다. 상태값 조회 실패, 비치명적 인터페이스 설정 오류, 실제 연결 소실, 앱 사이의 USB 접근 충돌을 구분했습니다.

[USB 독점 접근 분석](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/REPORT.md)은 충돌 9건의 요청자와 점유자를 대조하고, Apple USB 서비스의 재시도와 후속 복원 결과를 확인합니다. 조회 범위를 넓혀 발견한 DFU 이전 3건은 별도로 기록했습니다. 점유가 관찰된 시각과 연속 점유 시간은 구분합니다.

[00:14:42 충돌 상세 분석](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/REPORT.md)은 앞선 3건을 15초 구간의 커널 전체 기록과 대조합니다. Chrome의 점유가 Apple USB 열기를 막은 영향과, 그 뒤 발생한 링크 소실의 미확인 원인을 구분했습니다.

[USB 전송 오류·연결 정리 분석](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/REPORT.md)은 연결 소실 후 오류 완료 2건, USB 네트워크 인터페이스 종료, remoted의 분리 상태 전환과 XPC 취소를 대조합니다. 단절 전 실제 송수신 통계와 요청 식별의 한계도 기록했습니다.

터미널에서는 다음과 같이 사용할 수 있습니다.

```sh
cd /Users/deniallee/Desktop/reverse/checkm9

# 현재 USB 상태만 확인
python3 -m checkm9 scan

# 현재 USB와 최근 24시간 로그로 HTML / JSON / Markdown 보고서 생성
python3 -m checkm9 report

# 최근 한 시간의 복구 로그
python3 -m checkm9 logs --last 1h

# 내보낸 UTF-8 로그 파일 분석: JSON 배열, ndjson, 일반 텍스트
python3 -m checkm9 logs --file /path/to/recovery.log

# 여러 파일을 한 보고서에 포함
python3 -m checkm9 report --file /path/to/first.log --file /path/to/second.log

# Apple Console에서 내보낸 아카이브
python3 -m checkm9 logs --archive /path/to/Recovery.logarchive --last 7d

# 알려진 로컬 로그 위치 확인
python3 -m checkm9 sources

# 자동 처리용 JSON. 출력 파일이 이미 있으면 덮어쓰지 않음
python3 -m checkm9 scan --json --out usb-snapshot.json
```

`report --out 새폴더`는 지정한 새 디렉터리에 `report.html`, `report.json`, `report.md`를 만듭니다. `scan`과 `logs`의 `--out`은 새 JSON 파일 경로입니다. 기본 보고서 위치는 현재 작업 디렉터리의 `reports/checkm9-날짜-시각/`입니다. 기존 결과는 자동으로 덮어쓰지 않습니다.

| 명령 | 하는 일 |
|---|---|
| `scan` | macOS의 USB 레지스트리와 시스템 정보를 읽어 현재 장치 표시 |
| `logs` | Apple 복구 관련 통합 로그 또는 지정한 파일의 메시지·오류 코드 분석 |
| `report` | USB 스냅샷과 로그를 합쳐 검색 가능한 로컬 HTML 및 원시 JSON 생성 |
| `sources` | 제한된 공식 앱 로그 위치의 존재 여부와 바로 아래 파일 목록 표시 |

USB 수집은 `system_profiler SPUSBDataType -json`과 `ioreg -a -p IOUSB -l -w 0`을 사용합니다. VID·PID·연결 위치가 같으면 두 관찰을 합칩니다. 호스트의 `T2Bus`, `AppleUSBVHCIBCE` 버스 또는 `Built-In` 속성이 있는 장치는 내부 장치로 따로 분류합니다. 호스트 내부의 `Apple T2 Controller`를 연결된 복구 대상 Mac으로 세지 않습니다.

Apple의 `05ac:1227` USB ID 또는 운영체제가 보고한 DFU 이름을 후보 근거로 사용합니다. 이 ID는 여러 Apple 장치가 사용할 수 있으므로 A2141이나 특정 T2 기기라고 확정하지 않습니다. DFU 후보와 Finder의 “Mac DFU Mode” 표시도 별개의 관찰입니다. [USB ID Repository](https://usb-ids.gowdy.us/read/UD/05ac), [Apple 공식 Mac 펌웨어 복구 안내](https://support.apple.com/ko-kr/108900).

로그는 기본적으로 `/usr/bin/log show`를 통해 읽습니다. Apple 복구 관련 프로세스·프레임워크 경로와 메시지 내용을 함께 선별합니다. 프로세스 메타데이터를 이용한 필터이며 바이너리 서명 검증 기능은 아닙니다. 수동으로 지정한 파일은 `user_supplied_file`로 표시하여 실제 Apple 로그라는 보증과 구분합니다. 아카이브에도 `--last` 시간 범위가 적용되므로 오래된 아카이브에 최근 기록이 없을 수 있습니다.

메시지는 DFU, 다운로드, 진행 단계, 연결 해제, 시간 초과, 저장 공간, 인증, 오류, 완료 언급으로 분류합니다. 오류 코드를 보존하지만 번호만으로 케이블 불량이나 하드웨어 고장을 확정하지 않습니다. 구성요소의 완료 기록은 전체 복구 완료로 세지 않으며, 실패와 완료 기록이 함께 있으면 둘 다 유지합니다. 연결 해제 기록도 그 자체로 복구 실패 판정은 아닙니다.

현재 USB 상태와 과거 로그가 같은 기기의 기록인지는 자동으로 연결하지 않습니다. 여러 파일은 입력한 순서대로 표시하고 세션을 합치지 않습니다. HTML에서 오류/주의/진행 정보를 선택하거나 메시지·프로세스·오류 코드를 검색할 수 있습니다.

시간 초과, 접근 실패, JSON 파싱 오류와 결과 잘림은 보고서에 표시합니다. 관련 로그가 없다는 결과는 복구 시도가 없었다는 증거가 아닙니다. USB 수집이 실패한 결과도 정상적인 “장치 없음”과 구분합니다.

| 제한 | 기본값 |
|---|---|
| 통합 로그 시간 범위 | 최근 24시간, `--last 30m / 1h / 7d`로 변경, 최대 30일 |
| 수집 제한 시간 | 로그 45초, USB 수집기별 최대 30초, `--timeout`으로 조정 |
| 수동 로그 파일 | 파일당 8 MiB, 초과 시 명시적으로 거절 |
| 통합 로그 출력 | 최대 8 MiB, 초과 시 부분 수집으로 표시 |
| JSON에 남기는 관련 이벤트 | 마지막 2,000개, 생략 여부 표시 |
| HTML / Markdown 표시 | 검색 결과 최근 400개 / 최근 100개 |

일련번호는 장치 레코드에서 제외합니다. 로그의 이메일, 사용자 홈 경로, 계정·일련번호·ECID·UDID 등의 지정 필드, 토큰과 URL 쿼리는 저장 전에 자동으로 가립니다. 원본 통합 로그와 USB 레지스트리 전체를 보고서에 저장하지 않습니다. 자유 형식 메시지의 완전한 익명화는 보장하지 않으므로 외부에 공유할 때에는 보고서 내용을 확인하세요. 새 보고서 디렉터리는 `0700`, 파일은 `0600` 권한으로 생성합니다.

진단 모듈이 사용하는 수집 명령은 읽기 전용인 `system_profiler`, `ioreg`, `log show`뿐입니다. 더블클릭 실행기는 생성된 HTML을 `open`으로 엽니다. 관리자 권한을 요청하지 않습니다. 기본 진단(`scan`/`logs`/`report`/`sources`)은 복원 실행, 펌웨어 변경, 디스크 삭제, 원격제어 설정을 하지 않습니다. 별도의 `t2` 하위 명령만 checkm8 T2 경로를 사용합니다(아래 절).

테스트 및 예시 파일은 실제 복구 기록과 구분합니다.

```sh
python3 -m unittest discover -s tests -v
python3 -m checkm9 logs --file examples/synthetic-recovery.ndjson --json
```

`examples/synthetic-recovery.ndjson`의 모든 메시지에는 `SYNTHETIC` 표시가 있습니다. 연결된 DFU 장치 없이도 예시 데이터로 분류와 마스킹을 확인할 수 있습니다. 실제 DFU 하드웨어의 감지는 실제 장치를 연결한 스냅샷으로 별도 확인해야 합니다.

종료 코드는 정상 수집 `0`, 수집 제한 또는 오류 `2`, 사용자 중단 `130`입니다. `2`여도 부분 결과 보고서가 생성될 수 있습니다. 더블클릭 실행기는 보고서가 생성됐으면 이를 엽니다.

코드는 `devices.py`에 USB 분류, `logs.py`에 수집·분석, `privacy.py`에 마스킹, `runner.py`에 시간·크기 제한, `report.py`에 보고서, `cli.py`에 명령 인터페이스를 나누어 두었습니다. 기존 분석 대상 바이너리를 실행하거나 포함하지 않습니다.

## T2(T8012) checkm8 경로 — `checkm9 t2` (checkm8-real 이식)

checkm8-real/t8012-DTS 의 T2 우회 코드를 `checkm9/t2/` 로 이식했다. 1차 범위는 DFU → checkm8 pwn → image4 서명 검사 우회 패치까지다. 자세한 출처·차이·남은 부분은 [checkm9/t2/README.md](checkm9/t2/README.md)에 있다.

```sh
.venv/bin/python -m pip install 'pyusb>=1.2'
.venv/bin/python -m checkm9 t2 status     # 읽기 전용 DFU 상태 확인
.venv/bin/python -m checkm9 t2 pwn        # checkm8 T8012 exploit
.venv/bin/python -m checkm9 t2 sigcheck   # nop_image4.py 의 image4 서명 검사 패치
.venv/bin/python -m checkm9 t2 run        # [강제] pwn → sigcheck, 매번 read-back 검증·재시도
.venv/bin/python -m checkm9 t2 force      # run 강제 적용 alias
.venv/bin/python -m checkm9 t2 pongo      # PongoOS(05ac:4141) USB 대기 (읽기 전용)
```

`t2` 명령은 pyusb(libusb1)가 필요하며 `pyproject.toml` 의 `[bypass]` extras로 넣는다. 기본 진단 명령은 이 모듈을 import 하지 않는다. T8012(`CPID:8012`)가 아닌 장치·pwned DFU가 아닌 장치에는 패치를 거부한다. 지금은 IPSW 준비·iBoot 패치·ramdisk 전송(`img4.py`/`odts.py` 나머지)을 아직 옮기지 않았다.

## 서명 검증

[`Ed25519Verifier`](checkm9/signatures.py)는 원본 데이터와 별도로 받은 Ed25519 서명을 검증합니다. 진단 CLI와 로그 수집기는 이 모듈을 호출하지 않습니다. 공개키는 검증 대상과 독립된 신뢰할 수 있는 경로에서 미리 확보해야 합니다.

프로젝트 루트에서 가상환경을 만들고 선택 패키지를 설치하면 [서명 테스트](tests/test_signatures.py)를 실행할 수 있습니다. 기존 가상환경은 설치 명령부터 실행하세요. 두 패키지 중 하나라도 없으면 기본 테스트 실행 시 서명 테스트 모듈을 건너뜁니다.

```sh
python3 -m venv .venv
.venv/bin/python -m pip install -e '.[signatures]'
.venv/bin/python -m unittest discover -s tests -p 'test_signatures.py' -v
```

아래 예시에서 `trusted_public_key_pem`은 Ed25519 공개키 하나만 담은 PEM 형식의 바이트입니다. `PUBLIC KEY` 블록이 여러 개이거나 주석 등 다른 내용이 섞여 있으면 초기화가 실패합니다. LF와 CRLF 줄바꿈은 모두 허용합니다. 공개키가 [유효한 Ed25519 곡선점](https://doc.libsodium.org/doc/classical_cryptography/point-arithmetic)인지도 초기화할 때 검사합니다.

`data`에는 서명 당시의 원본 바이트를, `signature`에는 64바이트 서명을 전달합니다. 두 값은 모두 `bytes` 형식이어야 합니다.

```python
from checkm9.signatures import Ed25519Verifier

verifier = Ed25519Verifier(trusted_public_key_pem)
if not verifier.verify(data, signature):
    raise ValueError("서명 검증 실패")
```

서명이 누락되거나 일치하지 않으면 `False`를 반환합니다. 공개키를 읽을 수 없거나 다른 알고리즘의 키를 전달하면 초기화 단계에서 예외가 발생합니다. 암호 라이브러리의 내부 오류도 호출자에게 전달됩니다. 검증이 `True`를 반환한 경우에만 해당 데이터를 사용하세요.
