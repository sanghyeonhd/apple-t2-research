# 38  관리자 권한으로 확인한 나머지 9건의 UCRT 참조

2026년 12월 22일 18시 11분 한국 시간 · MacBookPro15,1 · Apple T2 · macOS 15.7.4 (24G517)

**[37번 조사](37_intel_ucrt_indirect.md)에서 읽기 권한이 제한됐던 9건을 모두 확인했다. 추가로 발견된 참조 프로그램은 0개다.** 이 결과는 설치 파일의 Intel 부분에서 확인한 내용이다. 실행 중 동적으로 생성되는 이름이나 실제 간접 호출을 모두 배제할 수는 없다.

## 관리자 인증 후 확인한 범위

일반 사용자 권한에서 다시 확인한 접근 오류는 파일 8개와 디렉터리 1개였다. macOS 관리자 인증을 거친 검사 프로세스의 유효 사용자 ID가 0임을 확인했다. 제한된 디렉터리 `/usr/sbin/authserver`에는 하위 폴더 1개가 있었고, 그 안의 실행 파일 1개까지 확인했다. 탐색 중 링크나 추가 접근 오류는 없었다.

| 확인한 Apple 프로그램 | Intel 부분 크기(바이트) | UCRT_FILENAME | copy_ucrt_path |
| --- | ---: | ---: | ---: |
| `/usr/bin/sudo` | 692,608 | 0 | 0 |
| `/usr/sbin/cupsd` | 452,816 | 0 | 0 |
| `/usr/sbin/visudo` | 288,448 | 0 | 0 |
| `/usr/libexec/security_authtrampoline` | 28,080 | 0 | 0 |
| `/usr/libexec/cups/backend/lpd` | 57,008 | 0 | 0 |
| `/usr/libexec/cups/backend/ipp` | 93,008 | 0 | 0 |
| `/usr/libexec/cups/backend/smb` | 44,192 | 0 | 0 |
| `/usr/libexec/cups/backend/dnssd` | 38,336 | 0 | 0 |
| `/usr/sbin/authserver/tools/weakpass` | 33,920 | 0 | 0 |
| **합계** | **1,728,416** | **0** | **0** |

- **CONFIRMED** · 9개 모두 Apple 서명 검증에 성공했고 각 파일에 x86_64 부분이 하나씩 있었다. 해당 부분의 `__TEXT`와 `__LINKEDIT` 구조를 확인했다. 심벌 표에서 두 이름을 정확히 일치시켰을 때 정의와 미정의 외부 참조가 각각 0건이었다.
- **CONFIRMED** · 같은 부분에서 두 심벌 이름과 `ucrt.pem`, `MobileActivation/ucrt`를 ASCII와 UTF-16LE로 대조했다. 네 이름 모두 0건이었다. 대조용 `mobileactivationd`에서는 두 심벌이 모두 정의돼 있었고, 이름 출현 수가 각각 1회, 5회로 이전 검사와 일치했다. 나머지 두 문자열도 각 1회씩 검출됐다.
- **UNKNOWN** · 이 검사로 실행 중 조합되는 이름, 다른 프로세스에서 중계하는 동작이나 T2 내부 파일 접근을 판정할 수 없다. `copy_ucrt_path`의 실제 외부 호출자와 `UCRT_FILENAME`의 간접 사용자, 이 T2의 인증서 절대경로는 특정하지 못했다.

## 이전 결과와 합산

기존 3,405개와 이번 9개를 더해 **Intel 부분을 확인한 시스템 파일은 3,414개**다. 조사한 네 이름 중 하나라도 발견된 프로그램은 계속 `/usr/libexec/mobileactivationd` 하나다. 기존 공유 캐시 7개는 별도 집계이며 이번에 중복으로 세지 않았다. 범위는 [기존 검사 위치](../data/intel_ucrt_consumer_inventory.json)와 이번 9건에 한정한다.

시스템 프로그램 원본과 설정을 변경하지 않았고 인증서 발급·저장이나 브리지 요청을 수행하지 않았다. 아래 재검증 코드는 저장된 집계를 이전 자료와 대조하고 공개 대조 프로그램의 해시를 확인한다. 관리자 인증을 다시 요구하거나 제한된 파일을 재검사하지 않는다.

[9개 파일별 측정값](../data/intel_ucrt_restricted_review.json) · [집계 검증 코드](../references/verify_intel_ucrt_restricted.py) · [호출 관계](../data/intel_ucrt_indirect.json) · [미확인 항목](09_unverified_items.md) · [목차](../README.md) · [비교 화면](../index.html)
