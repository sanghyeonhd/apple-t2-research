# 24  Intel T2 Mac에서 UCRT 재발급 요청과 검증을 담당하는 프로그램

2026년 12월 22일 · MacBookPro15,1 · x86_64 · Apple T2 · macOS 15.7.4 (24G517)

> [28번 후속 조사](28_ucrt_pem_sources.md)에서 이 Mac의 `mobileactivationd`에 중간 CA와 루트 인증서 원문이 PEM으로 들어 있음을 확인했다. 세 인증서의 직접 호출자는 ARM용 macOS 코드에서 확인됐다. 아래 Intel용 검사에서는 실제 호출이 확인되지 않았다.

**이 Mac의 기록에서 나의 Mac 찾기 서비스인 `findmydeviced`가 `mobileactivationd`에 UCRT 재발급을 요청한 사실을 확인했다. 검증을 수행할 가능성이 가장 높은 macOS 프로그램은 `mobileactivationd`다.** 이 프로그램 안에서 SEP Root CA와 같은 공개키를 확인했다. 실제 검증 함수가 호출된 순간이나 세 인증서 원문이 처음 전달된 위치는 확인하지 못했다.

## 프로그램별 근거

| 단계 | 판정 | 이 Mac에서 직접 확인한 사실 |
| --- | --- | --- |
| 재발급 요청 | CONFIRMED | `mobileactivationd`의 UCRT 재발급 요청 기록 7건 모두 요청자가 `findmydeviced`였다. 이 값은 요청 기록 수다. 재발급 성공 횟수는 알 수 없다. |
| 요청 수신 및 검증 기능 보유 | CONFIRMED | `/usr/libexec/mobileactivationd`의 Intel용 코드에 `CTEvaluateUcrt`와 테스트용 함수의 정의가 있다. 기기 인증서 명칭과 말단 OID, 검증·저장 관련 진단 문구도 포함돼 있다. |
| 이 기기의 실제 UCRT 검증 주체 | INFERRED | 위 기록과 프로그램에 포함된 SEP 루트 공개키를 함께 보면 `mobileactivationd`가 가장 유력하다. 실행 파일 안에 함수가 있다는 사실만으로 실제 호출과 호출 시점까지 입증할 수 없다. |
| 일반 신뢰 평가 | DOCUMENTED | `trustd`는 macOS 전반의 인증서 신뢰 평가 서비스다. 이 Mac에서 실제 UCRT를 처리한 기록을 특정하지 못했다. |
| 시동 전 확인 | DOCUMENTED | [Apple의 T2 시동 설명](https://support.apple.com/ko-kr/guide/security/sec0f8dfd030/web)에 따르면 T2 펌웨어가 활성화 인증서를 확인하고 UEFI는 상태를 질의한다. 이 확인을 macOS 실행 중 재발급과 동일시할 근거는 없다. |

세 프로그램의 설치 파일, 서비스 등록 정보와 Apple 서명을 확인했다. 로컬 설명서 `findmydeviced(8)` 및 `trustd(8)`에서 서비스 역할을 대조했다. [Apple의 나의 찾기와 활성화 잠금 설명](https://support.apple.com/ko-kr/102541)도 참고했다.

## 인증서 원문을 처음 가져오는 위치

| 대상 | 직접 확인한 자료 | 아직 확인할 수 없는 부분 |
| --- | --- | --- |
| Mac의 UCRT 말단 | 재발급 요청 및 상태 관련 기록이 있다. [Apple 증명 서비스](https://support.apple.com/ko-kr/guide/security/sec97eb9e2f2/web)는 UIK 공개키에 대응하는 ucrt를 서버의 활성화 기록에서 찾는다고 설명한다. | 이 Mac에 발급된 실제 말단의 원문, 최초 수신 경로, 로컬 파일 위치 |
| [FDRDC-UCRT-SUBCA](../references/public/FDRDC-UCRT-SUBCA.der) | 기존 iPhone 7의 중간 CA 서명을 이 Mac의 프로그램에 있는 루트 공개키로 검증했다. 프로그램의 Intel용 부분에서 같은 중간 CA의 전체 DER·DER 지문·SPKI와 일치하는 연속 바이트는 없었다. | 이 Mac이 동일한 중간 CA를 사용하는지, 검증 시 중간 CA를 어디서 받는지 |
| [SEP Root CA](../references/public/SEP-Root-CA.der) | `mobileactivationd`의 Intel용 부분에 동일한 공개키가 있다. [Security.framework에서도 이전에 인증서의 SHA-256을 확인했다.](22_ca_locations.md) | 이 프로그램이 루트 DER 원문까지 읽는지, 읽는다면 그 출처가 어디인지 |

**가능한 해석** · 실행 파일에 루트 공개키가 포함돼 있으므로 중간 CA의 서명 자체는 루트 인증서 원문을 별도로 읽지 않고도 확인할 수 있다. 실제로 이 키를 사용해 해당 서명 검사를 재현했다. 신뢰 정책 전체의 평가 방식은 별개의 문제다. [CoreTrust의 입력 선언](https://github.com/apple-oss-distributions/xnu/blob/43a90889846e00bfb5cf1d255cdc0a701a1e05a4/EXTERNAL_HEADERS/CoreTrust/CTEvaluate.h#L162-L171)은 말단부터 시작하는 DER 자료를 명시하며 그 자료를 가져오는 위치는 정하지 않는다.

[앞선 SecTrust 실험](23_ca_sources.md)은 조사 프로그램이 체인을 제공한 경우다. 이번에 확인한 `mobileactivationd`의 CoreTrust 함수가 같은 방식으로 입력과 신뢰 기준을 받는다고 단정할 수 없다. [Apple Silicon LocalPolicy 설명](https://support.apple.com/ko-kr/guide/security/sec1f90fbad1/web)의 서버 발급 및 기기 반환 절차도 Intel T2에 그대로 적용하지 않았다.

## SEP 루트 공개키 검증

- Intel용 `mobileactivationd`에서 **P-384 공개키의 SubjectPublicKeyInfo(SPKI) 120바이트 전체**가 기존 SEP 루트와 일치하는 지점을 한 곳 확인했다. 이 공개키는 공통 CA의 키다. 이 기기의 UIK 공개키는 여전히 미확인이다.
- 공개키의 SPKI SHA-256은 `5b698e1234f24400a4205c6435d11bc3aa79d42c7e4f5d9af8a0092cef2ecf37`이다.
- 비교용 SEP 루트 인증서 전체의 DER SHA-256은 `d1df8200f3894ee996f377df763b0a168fd96c58c03ec9b05fa56479c0e8c9e7`이다. 이 값과 전체 DER는 `mobileactivationd`의 Intel용 부분에서 발견되지 않았다.
- 일치한 120바이트를 공개키로 다시 읽고 기존 SEP 루트 키와 동일성을 확인한 뒤 기존 중간 CA의 서명을 검증했다. 같은 SPKI를 감싸는 다른 연속 DER X.509도 조사한 형식과 길이 범위에서 확인되지 않았다. 다른 인코딩이나 외부 입력의 존재 여부는 판정할 수 없다.

## 로그 및 검사 범위

- 일반 사용자에게 보이는 통합 로그에서 두 프로그램에 각각 30일 범위를 요청했다. `mobileactivationd`의 UCRT 관련 12건은 표시 날짜 기준 12월 18일·21일·22일에 분포했다. 재발급 요청 7건, 등록 상태와 버전 정보 요청 각 1건, 그 밖의 관련 기록 3건이었다. 7일 범위의 독립 집계도 12건이었다.
- `findmydeviced`의 관련 43건은 모두 상태 관련 문구를 포함했다. 이 가운데 36건이 기존 연구 시간대와 겹쳐 독립적인 재발급 또는 검증 횟수로 계산하지 않았다. `trustd`는 1일 범위와 추가 30분 범위에서 지정한 UCRT 식별 문구가 각각 0건이었다.
- 시계가 조정되었다는 경고가 있어 시간순 인과관계는 추정하지 않았다. 요청자 판정은 `mobileactivationd`의 동일 이벤트에 명시된 요청자 이름을 사용했다. 30일 전 기간의 로그가 보존됐다는 보장은 없다. 넓은 범위의 통계 및 다중 프로세스 검색은 중단하고 완료된 프로그램별 집계만 사용했다.
- 원문 로그, 잠금 상태값, 계정 정보 및 기기 식별값은 저장하지 않았다. 기존 공개 인증서와 설치된 프로그램을 읽었다. 인증서 재발급·활성화 요청, 프로세스 연결이나 실시간 인자 관찰, 개인키 및 활성화 레코드 조회, 시스템 설정 변경은 하지 않았다.

## 재검증

프로젝트 폴더에서 다음 두 명령으로 설치 파일의 Apple 서명과 검증 기능, 공개키 및 서명 일치를 다시 확인할 수 있다. 보존 기간에 따라 달라지는 로그 집계는 조사 당시 결과로 남겼다.

```sh
python3 -B references/check_ucrt_programs.py
node references/check_ucrt_public_ca.mjs
```

[실측 결과](../data/ucrt_caller.json) · [프로그램 확인 코드](../references/check_ucrt_programs.py) · [공개키 대조 코드](../references/check_ucrt_public_ca.mjs) · [미확인 사항](09_unverified_items.md) · [목차](../README.md) · [비교 화면](../index.html)
