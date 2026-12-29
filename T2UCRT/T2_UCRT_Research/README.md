# Intel T2 Mac의 UCRT와 UIK 공개키 조사

**2026년 12월 22일 · 한국 시간**  [비교 화면 열기](index.html) · [무결성 보고서](references/integrity_report.md) · [출처 목록](references/source_manifest.json)

이 Mac은 MacBookPro15,1이며 Apple T2가 확인됐다. 2019년 15형 사양과 일치한다. 공개 키체인 3곳의 인증서 211건 중 관련 후보는 0건이다. **이 Mac의 UCRT 및 UIK 공개키는 UNKNOWN**이다.

| 대상 | 검증 결과 |
| --- | --- |
| A · iPhone 7 | Library PEM 해시 일치 · DER 805 B · P-256 점 65 B · 확장 5개 |
| B · Apple 테스트 | Apple Security 표본 · DER 839 B · P-256 점 65 B · 확장 3개 |
| C · Intel T2 | 공개 인터페이스에서 말단 미확인 · 필드별 비교 불가 |

기존 연구 대화를 직접 확인했다. Library 3개 중 PEM 1개만 파일로 확보했다. JSON·HTML은 Chrome에서 다운로드가 차단돼 원본 해시는 미검증이다. 이 폴더의 비교 데이터와 화면은 새로 생성했다.

**보관 주의**  references/originals의 PEM은 기기 식별값을 포함한 원본이다. 보고서와 비교 데이터에서는 식별값을 가렸다. 원본을 외부에 게시하지 않는 것이 좋다. 화면은 파일을 직접 열어 오프라인에서 사용할 수 있고 외부 출처는 링크를 선택할 때만 열린다.

## 조사 보고서

1. [이전 조사와 이번 검증의 경계](reports/01_previous_research.md)
2. [로컬 Mac과 T2 시스템 정보](reports/02_system_environment.md)
3. [공개 키체인에서 확인된 범위](reports/03_public_certificates.md)
4. [X.509 구조 및 서명 검증](reports/04_x509_analysis.md)
5. [UIK와 공개키 인코딩](reports/05_public_key_analysis.md)
6. [확장 OID와 하드웨어 필드](reports/06_extension_analysis.md)
7. [iPhone 7·Apple 테스트·Intel T2 비교](reports/07_iphone7_vs_t2.md)
8. [Apple Silicon 자료를 Intel T2에 적용할 수 있는 범위](reports/08_apple_silicon_comparison.md)
9. [미확인 항목과 판정 근거](reports/09_unverified_items.md)
10. [키체인 외 Apple 공식 인터페이스 점검](reports/10_official_interfaces.md)

## 추가 실측

[11. 현재 Mac의 공개 인증서와 오프라인 신뢰 검증](reports/11_local_followup.md) · [실측 데이터](data/local_followup.json)

[12. Apple 내부 UCRT 검증 정책과 현재 Mac의 실측](reports/12_ucrt_policy.md) · [정책별 검사 결과](data/ucrt_policy_observations.json)

[13. CTEvaluateUcrt에 전달되는 인증서의 출처](reports/13_ucrt_input_provenance.md) · [소스 및 로컬 대조 결과](data/ucrt_input_provenance.json)

T2 펌웨어가 시동 전에 활성화 인증서를 확인한다는 Apple 문서를 찾았다. 이 Mac에서 해당 인증서를 CTEvaluateUcrt에 전달하는지는 미확인이다. 연구 폴더의 ucrt.cer는 Apple 회귀 테스트 표본과 일치했다.

[14. T2의 시동 전 활성화 인증서와 UCRT는 같은가?](reports/14_t2_activation_identity.md) · [인증서 대조 결과](data/t2_activation_identity.json)

**UNKNOWN** · Apple Silicon 문서에서 활성화 잠금과 UCRT의 관계를 확인했다. Intel T2에 대해 두 인증서가 같은 종류인지, 이 Mac에서 실제로 같은 한 장인지는 확인할 수 없었다.

[15. T2 활성화 인증서의 저장 위치와 SHA-256 조회](reports/15_t2_activation_storage.md) · [검증 집계](data/t2_activation_storage.json)

공개 키체인 211건의 DER로 계산한 SHA-256이 macOS 출력과 모두 일치했다. 중복을 제외한 209장 중 이 Mac의 활성화 인증서로 식별할 수 있는 항목은 없었다. 저장 위치, 원문, 지문은 **UNKNOWN**이다.

[16. T2 EEPROM에 활성화 인증서나 지문이 있는가?](reports/16_t2_eeprom_evidence.md) · [Apple 및 NIST 자료 대조](data/t2_eeprom_evidence.json)

활성화 인증서 원문과 SHA-256 지문의 EEPROM 저장 여부는 각각 **UNKNOWN**이다. Apple의 T2 보안 키 저장소 검증 자료와 이 Mac의 공개 진단 항목에서 저장 위치를 판정할 근거를 찾지 못했다.

[17. NIST의 비휘발성 플래시와 T2 EEPROM은 같은 장치인가?](reports/17_t2_flash_comparison.md) · [도면·저장 정보 대조](data/t2_flash_comparison.json)

NIST 5303의 공통 블록도는 T2와 A12를 포함하며 Apple은 두 칩의 보안 저장 장치를 다르게 명시한다. 해당 플래시와 T2 EEPROM의 동일성, 플래시의 활성화 인증서 원문 및 지문 보관 여부는 **UNKNOWN**이다.

[18. 사용자 Keybag에 T2 활성화 인증서나 지문이 있는가?](reports/18_t2_user_keybag.md) · [실측 데이터](data/t2_user_keybag.json)

Apple의 Keybag 형식과 NIST 5303에는 T2 활성화 인증서 원문이나 SHA-256 지문을 저장하는 필드가 명시되지 않았다. 이 Mac의 Keybag은 열지 않았고 실제 포함 여부는 **UNKNOWN**이다.

[19. Keybag 비대칭 클래스 공개키와 T2 UIK 비교](reports/19_t2_class_key_vs_uik.md) · [기기 실측 및 표본 대조](data/t2_key_roles.json)

Apple은 클래스 키를 데이터 보호에, UIK를 기기 증명 서명에 사용하는 것으로 설명한다. 실제 이 Mac에서 두 공개키 값이 같은지는 **UNKNOWN**이다.

[20. T2 UIK의 P-256 곡선과 65바이트 여부](reports/20_t2_uik_curve.md) · [공개키 실측 집계](data/t2_uik_curve.json)

공개 인증서 211건에서 P-256 비압축 65바이트인 3장은 모두 시스템 루트 키체인의 CA 인증서였다. 이 Mac의 UIK 공개키 곡선과 실제 길이는 **UNKNOWN**이다.

[21. 시스템 루트 CA 3장과 UCRT 발급 체인의 관계](reports/21_p256_root_ca_review.md) · [전체 지문과 서명 검증 결과](data/p256_root_ca_review.json)

Amazon Root CA 3, GlobalSign ECC Root CA - R4, Trustwave Global ECC P256 Certification Authority는 모두 Apple의 macOS 15 공개 루트 목록과 일치했다. 세 장 중 공개 UCRT 정책의 SEP 루트와 일치하거나 기존 UCRT 중간 CA를 직접 서명한 인증서는 없었다.

[22. SEP Root CA와 FDRDC-UCRT-SUBCA의 확인 위치](reports/22_ca_locations.md) · [검색과 오프라인 검사 결과](data/ca_locations.json)

이 Mac의 Security.framework에서 SEP Root CA의 32바이트 SHA-256을 확인했다. 두 CA 원문은 공개 아카이브의 연구용 사본에서 검증했다. 28번 조사에서 두 CA 원문을 이 Mac의 mobileactivationd에서도 확인했다. 실제 T2의 체인은 **UNKNOWN**이다.

[23. UCRT 검증에 쓰인 두 CA 원문의 출처](reports/23_ca_sources.md) · [검사별 입력과 반환 체인](data/ca_sources.json)

기존 iPhone 7 UCRT를 이 Mac에서 검증할 때 호출자가 중간 CA를 전달하고 SEP 루트를 검사 객체의 신뢰 기준으로 지정한 조건에서 통과했다. 키체인 검색 설정에 따른 차이는 없었다. 현재 T2의 실제 공급 경로는 **UNKNOWN**이다.

[24. 실제 UCRT 재발급 요청자와 검증 프로그램](reports/24_ucrt_caller.md) · [프로그램·공개키 및 로그 집계](data/ucrt_caller.json)

이 Mac에서 findmydeviced가 mobileactivationd에 보낸 UCRT 재발급 요청 7건을 확인했다. mobileactivationd의 Intel용 코드에서 CTEvaluateUcrt 구현과 SEP 루트 공개키를 확인했다. 실제 함수 호출과 세 인증서 원문을 처음 받은 경로는 미확인이다.

[25. mobileactivationd의 UCRT 직접 호출과 원문 출처](reports/25_ucrt_call_path.md) · [설치본과 DER 조립 결과](data/ucrt_call_path.json)

Intel용 코드에서 CTEvaluateUcrtTestRoot로 직접 연결되는 호출 1곳과 인증서 객체 3개의 DER를 연결하는 처리를 확인했다. CTEvaluateUcrt 자체로의 직접 호출은 0곳이었다. 이 Mac의 실제 실행 및 원문 최초 출처는 미확인이다.

[26. UCRT 간접 호출과 인증서 객체의 출처](reports/26_ucrt_indirect_sources.md) · [코드와 로그 대조 결과](data/ucrt_indirect_sources.json)

별도 UCRT 경로에서 브리지 응답 데이터로 인증서 한 장을 만드는 코드를 확인했다. 이 객체에서 세 인증서 검증 함수로 이어지는 경로와 실제 간접 호출자는 미확인이다.

[27. 브리지 서비스와 UCRT 응답 인증서의 식별](reports/27_bridge_ucrt_identity.md) · [검증 결과 및 로그 집계](data/bridge_ucrt_identity.json)

설치된 코드와 원격 서비스 검색 기록에서 `com.apple.mobileactivationd.bridge` 이름을 확인했다. UCRT 관련 코드에서 응답 데이터로 인증서를 생성한다. 실제 인증서의 신원과 세 장을 검증하는 함수로의 전달은 미확인이다.

[28. 브리지 응답과 세 인증서의 출처](reports/28_ucrt_pem_sources.md) · [내장 인증서와 호출 관계 대조](data/ucrt_pem_sources.json)

이 Mac의 Apple 서명 프로그램 `mobileactivationd`에서 FDRDC-UCRT-SUBCA와 SEP Root CA 원문을 확인했다. ARM용 macOS 코드에서는 저장 요청의 PEM에서 말단과 선택적인 중간 인증서를 읽고, 필요한 중간 CA와 루트를 내장 데이터에서 가져온다. Intel용 코드에서 브리지 응답과 검증 입력의 연결은 **UNKNOWN**이다.

[29. Intel T2용 bridgeOS의 UCRT 검증과 Mac으로의 반환](reports/29_bridgeos_ucrt_delivery.md) · [배포본 검사와 로컬 대조](data/bridgeos_ucrt_delivery.json)

Apple이 배포한 bridgeOS 23P3120과 24P6005의 mobileactivationd에서 verify_ucrt와 두 CA 원문을 확인했다. 저장 시 검증한 PEM의 첫 인증서를 조회해 보내는 구조다. 이 맥북의 실제 응답 원문과 검증 당시 입력의 일치 여부는 UNKNOWN이다.

[30. bridgeOS의 UCRT 파일명과 기기 지문 확인 범위](reports/30_bridgeos_ucrt_path.md) · [경로와 로컬 대조 결과](data/bridgeos_ucrt_path.json)

bridgeOS의 mobileactivationd 시스템 컨테이너 안에서 두 배포본 모두 `Library/activation_records/ucrt.pem`을 사용한다. 실제 컨테이너의 절대경로와 이 Mac의 UCRT 원문·지문은 미확인이다.

[31. bridgeOS 시스템 컨테이너의 기준 경로 결정](reports/31_bridgeos_container_resolution.md) · [실측 결과](data/bridgeos_container_resolution.json)

두 빌드에서 컨테이너를 조회해 경로를 받아 프로세스 안에서 재사용하는 흐름을 확인했다. 현재 T2의 실제 절대경로와 인증서 원문·지문은 미확인이다.

[32. bridgeOS 컨테이너 식별자와 경로 기록](reports/32_bridgeos_container_identity.md) · [실측 결과](data/bridgeos_container_identity.json)

두 빌드에서 일반 자기 조회 규칙과 서명 식별자 `com.apple.mobileactivationd`를 확인했다. 컨테이너 메타데이터와 경로 캐시의 역할을 구분했다. 이 Mac의 실제 절대경로와 UCRT 원문·지문은 미확인이다.

[33. bridgeOS의 시스템 컨테이너 디렉터리 이름](reports/33_bridgeos_directory_name.md) · [빌드별 코드·설정 및 현재 Mac 재검사](data/bridgeos_directory_name.json)

두 배포본에서 컨테이너 자체의 UUID와 경로 식별자를 별도 인수로 전달한다. 기본 생성 경로에서는 이름용 UUID를 따로 만든다. 이 T2에 실제 할당된 이름과 인증서 지문은 미확인이다.

[34. 사용 중인 컨테이너와 UCRT 경로 확인](reports/34_visible_container_census.md) · [9회 측정](data/visible_container_census.json) · [마지막 측정의 사용자 폴더 85개](data/visible_container_paths.local.txt)

현재 계정에서 일반 폴더 952개와 숨김 폴더 1개를 조사했다. 마지막 측정에서 85개에 열린 참조가 있었다. T2 내부의 활성 컨테이너 개수와 기기 인증서 절대경로는 미확인이다. 경로 목록에는 앱 이름이 포함될 수 있다.

[35. 관리자 권한으로 확인한 시스템 컨테이너](reports/35_system_container_scope.md) · [실측 데이터](data/system_container_scope.json)

관리자 인증 후에도 macOS 시스템 컨테이너 목록 조회는 거부됐다. 별도 속성으로 읽은 직속 항목 수는 6회 모두 0개였다. macOS의 mobileactivationd가 참조한 절대경로 16건에서도 해당 위치나 ucrt.pem이 보이지 않았다.

[36. Intel용 mobileactivationd의 ucrt.pem 참조와 실제 경로](reports/36_intel_ucrt_filename.md) · [코드와 경로 대조 결과](data/intel_ucrt_filename.json)

ucrt.pem은 UCRT_FILENAME 상수에 연결된다. Intel 코드에서 이 값을 직접 읽는 함수는 찾지 못했다. copy_ucrt_path가 만드는 이름은 확장자가 없는 ucrt다. 계산한 캐시 경로는 현재 없고, copyUCRT와 storeUCRT는 브리지를 호출한다.

[37. Intel용 mobileactivationd의 간접 참조와 UCRT 읽기·저장 위치](reports/37_intel_ucrt_indirect.md) · [호출 관계](data/intel_ucrt_indirect.json) · [검색 범위](data/intel_ucrt_consumer_inventory.json)

대상 함수의 초기화 블록 포인터는 내부에서 사용한다. 두 이름을 조회하는 외부 호출자는 확인되지 않았다. 3,405개 시스템 파일과 공유 캐시 7개에서 관련 이름이 확인된 프로그램은 mobileactivationd 하나였다. T2 내부의 실제 절대경로는 미확인이다.

[38. 관리자 권한으로 확인한 나머지 9건](reports/38_intel_ucrt_restricted_review.md) · [프로그램별 검사 결과](data/intel_ucrt_restricted_review.json)

37번에서 읽지 못한 9건을 모두 확인했다. 새로 일치한 프로그램은 없었다. 검사 범위는 Intel용 시스템 파일 3,414개와 별도로 조사한 공유 캐시 7개다.

[39. 실행 중인 Intel용 mobileactivationd의 스택과 파일 활동](reports/39_intel_ucrt_runtime.md) · [실시간 측정과 기존 로그의 집계](data/intel_ucrt_runtime.json)

30초간의 스택 표본, 90초간의 파일 활동, 열린 경로 15회, 실시간 로그 210초에서 대상 경로나 함수 호출을 관찰하지 못했다. 그 시간에 데몬의 활동이 거의 없었다. 기존 UCRT 관련 로그 12건 중 현재 부팅 세션과 프로세스 번호에 해당하는 항목은 7건이다.

[40. 나의 Mac 찾기 재활성화 오류와 T2 UCRT 요청](reports/40_find_my_recovery_check.md) · [디스크와 실시간 검사 결과](data/find_my_recovery_check.json)

시동 디스크에서 복구 볼륨과 15.7.4 복구 파일을 확인했다. 복구 볼륨은 파일 시스템 검사를 통과했다.

[41. 복구 파티션 경고의 직접 원인과 UCRT 재발급 403의 시간 순서](reports/41_find_my_disk_lookup.md) · [시각별 측정값](data/find_my_disk_lookup.json) · [로컬 검증 코드](references/check_find_my_disk_lookup.py)

설정 확장 프로그램의 디스크 관리 서비스 조회를 샌드박스가 거부했다. 연결에 실패해 빈 복구 디스크 결과를 받은 뒤 나의 Mac 찾기가 사용 불가로 판단했다. 상세 구간의 20건은 모두 이번 403 응답보다 먼저 나왔다. [30분간 두 설정 화면을 비교](data/find_my_settings_comparison.json)하면 인터넷 계정은 22건 모두 실패했고 Apple 계정은 응답 이후 2건을 포함해 11건 모두 통과했다. 서버가 요청을 거절한 구체적인 원인은 확인되지 않았다.

[42. Apple 계정에서 나의 Mac 찾기를 켠 결과와 등록 상태](reports/42_find_my_registration.md) · [서명 권한과 등록 응답](data/find_my_registration.json) · [읽기 전용 검증](references/check_find_my_registration.py)

Apple 계정 설정에만 디스크 관리 서비스 조회가 명시적으로 허용돼 있었다. 이 경로로 나의 Mac 찾기를 켠 뒤 네트워크도 켬으로 표시됐다. 기기 정보는 끔이고 시스템 정보의 활성화 잠금은 비활성화였다. 등록 응답 433을 세 번 확인했다. 원격 찾기 작동 여부는 미확인이다.

[43. 나의 Mac 찾기 등록 433과 UCRT 재발급 403](reports/43_find_my_registration_retry.md) · [응답별 시각](data/find_my_registration_retry.json) · [읽기 전용 검증](references/check_find_my_retry.py)

기기 등록 해제는 200, 이후 UCRT 재발급은 403이었다. 다시 켤 때는 최초 등록과 자동 재시도 3회가 모두 433을 받았다. 18시 56분에도 활성화 잠금은 비활성화였다.

## 키체인 외 추가 확인

이 Mac에서 Secure Enclave 지원은 확인됐고 App Attest 지원 값은 false였다. Apple 공식 지원표는 Intel Mac을 관리형 기기 증명 대상에서 제외한다. 시스템 정보·IOKit·공개 SDK에서 이 Mac의 기존 UCRT나 UIK 공개키를 직접 읽는 기능을 확인하지 못했다. 두 비교 인증서에서만 Apple Security API로 기존 공개키와 확장을 재확인했다.

[추가 실측 데이터](data/official_interfaces.json) · [공개 API 검증 코드](references/check_official_interfaces.swift)

## 데이터와 재검증

- [비교 데이터](data/comparison.json)에는 7개 인증서의 메타데이터, ASN.1 위치, C의 미확인 상태, 키체인 집계 및 서명 검증 결과가 있다.
- [OID 사전](data/oid_dictionary.json)은 확장과 키·서명·정책 OID를 구별한다.
- [재검증 스크립트](references/verify.mjs)는 Node.js 내장 모듈만 사용한다. 이 폴더에서 node references/verify.mjs로 실행한다.
- [원본 및 출처](references/source_manifest.json)에서 출처별 사용 범위와 고정 커밋을 확인할 수 있다.

## 상태 기준

- **CONFIRMED**  파일 또는 로컬 출력에서 직접 검증
- **DOCUMENTED**  공식 문서 또는 소스에서 확인
- **INFERRED**  간접 근거로 추정
- **UNKNOWN**  판정할 근거 부족
- **NOT PRESENT**  직접 분석한 표본에 해당 필드 없음
- **RECONSTRUCTED**  기존 조사 기록에서 재구성
