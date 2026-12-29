# 09  미확인 항목과 판정 근거

| 상태 | 항목 | 이유 |
| --- | --- | --- |
| CONFIRMED | [나의 Mac 찾기의 복구 디스크 조회 실패](41_find_my_disk_lookup.md) | [복구 볼륨 및 이미지 확인](40_find_my_recovery_check.md) 이후 로그를 다시 분석했다. 설정 확장 프로그램의 디스크 관리 서비스 접근이 거부됐다. 상세 구간의 20건 모두 XPC 초기화 실패와 빈 조회 결과가 경고 판정에 앞섰다. Apple 계정의 사전 검사는 11건 모두 통과했다. |
| CONFIRMED | [설정 확장 프로그램의 서명 권한 차이와 켜기 결과](42_find_my_registration.md) | 디스크 관리 서비스 조회 허용 항목이 Apple 계정에만 있었다. iCloud의 두 항목은 켬, 기기 정보는 끔, 시스템 정보의 활성화 잠금은 비활성화였다. |
| CONFIRMED | [등록 해제·UCRT 재발급·재등록의 응답 순서](43_find_my_registration_retry.md) | 기기 등록 해제는 200, 이후 UCRT 재발급은 403이었다. 다시 켤 때는 최초 등록과 자동 재시도 3회가 모두 433을 받았다. 18시 56분에도 활성화 잠금은 비활성화였다. |
| UNKNOWN | [433의 구체적인 의미와 UCRT 403과의 인과관계](43_find_my_registration_retry.md) | IANA 미할당 번호다. AuthKit의 재설정 거부는 433 수신 뒤에 나타났다. Apple 서버가 433 또는 403을 반환한 이유는 확인되지 않았다. |
| UNKNOWN | [실행 중인 데몬의 상수 참조와 UCRT 실제 파일 경로](39_intel_ucrt_runtime.md) | 스택과 파일 활동을 관찰할 때 데몬은 대부분 대기 상태였다. 대상 호출은 보이지 않았고 상수 메모리 읽기는 판정할 수 없다. |
| UNKNOWN | [UCRT_FILENAME의 간접 사용과 copy_ucrt_path의 외부 호출](37_intel_ucrt_indirect.md) | [관리자 검사로 남은 9건](38_intel_ucrt_restricted_review.md)도 확인했다. 총 3,414개 시스템 파일에서 외부 참조를 확인하지 못했다. 런타임에 조합한 이름을 통한 사용은 미확인이다. |
| UNKNOWN | [Intel용 mobileactivationd가 ucrt.pem을 실제로 읽거나 쓰는 위치](36_intel_ucrt_filename.md) | UCRT_FILENAME 상수에 대한 직접 코드 참조가 없었다. 별도 함수가 계산한 확장자 없는 캐시 경로는 검사 당시 존재하지 않았다. 동적 호출 여부와 실제 T2의 저장 위치는 확인되지 않았다. |
| UNKNOWN | [macOS 시스템 컨테이너 이름과 ucrt.pem 파일 유무](35_system_container_scope.md) | 관리자 인증 후 이름 목록 조회는 거부됐다. 폴더 자체의 직속 항목 수는 6회 모두 0개였고 macOS 데몬의 절대경로 참조 16건에 일치하는 경로가 없었다. |
| UNKNOWN | [T2 내부의 활성 컨테이너 수와 ucrt.pem 경로](34_visible_container_census.md) | macOS의 사용자 폴더 953개를 집계했고 마지막 측정에서 85개에 열린 참조가 있었다. 실행 중인 T2의 컨테이너 목록은 확인할 수 없었다. |
| UNKNOWN | [실제 T2의 컨테이너 디렉터리 이름과 메타데이터 UUID의 일치 여부](33_bridgeos_directory_name.md) | 메타데이터 UUID와 경로 식별자가 별도 인수임을 확인했다. 이 Mac에서 선택된 이름과 기기 인증서 원문·지문은 확인하지 못했다. |
| UNKNOWN | [실제 T2의 컨테이너 매핑과 절대경로 기록 위치](32_bridgeos_container_identity.md) | 일반 조회에서 서명 식별자를 사용하는 코드와 경로 캐시를 확인했다. 디스크상의 절대경로 문자열, 실제 매핑과 UCRT 지문은 확인하지 못했다. |
| UNKNOWN | [현재 T2의 컨테이너 절대경로 및 기기 UCRT 지문](31_bridgeos_container_resolution.md) | [상대경로와 파일명](30_bridgeos_ucrt_path.md), 실행 중에 시스템에 경로를 조회하는 방식은 확인했다. macOS의 공개 인증서와 기존 로그에서는 해당 말단을 식별할 수 없었다. |
| UNKNOWN | [실행 중인 T2의 실제 응답이 앞서 검증한 기기 인증서와 동일한지](29_bridgeos_ucrt_delivery.md) | 두 배포본에서 저장·조회·응답 코드와 CA 원문을 확인했다. 이 Mac의 실제 응답 지문과 검증 당시 입력을 대조하지 못했다. |
| UNKNOWN | [Intel에서 브리지 응답과 첫 입력의 동일성, 실제 사용된 중간 CA와 루트](28_ucrt_pem_sources.md) | 두 CA 원문이 이 Mac의 프로그램에 내장됐음을 확인했다. 세 객체를 전달하는 직접 호출은 같은 파일의 ARM용 macOS 코드에서만 확인했다. |
| UNKNOWN | [브리지 응답 인증서의 신원과 세 인증서 검증 경로로의 전달](27_bridge_ucrt_identity.md) | 서비스 이름과 응답에서 인증서를 생성하는 코드를 확인했다. 실제 응답의 발급자·확장과 동일 객체의 전달 여부는 확인되지 않았다. |
| UNKNOWN | [간접 호출자와 브리지 응답의 인증서가 실제 검증에 쓰이는지](26_ucrt_indirect_sources.md) | 브리지 응답에서 인증서 한 장을 만드는 코드를 확인했다. 세 장을 받는 함수와의 연결을 찾지 못했다. |
| UNKNOWN | [Intel 코드가 실제로 실행된 시점과 상위 입력 출처](25_ucrt_call_path.md) | CTEvaluateUcrtTestRoot로의 직접 호출 지점과 인증서 객체 3개의 DER 조립은 확인했다. 객체를 처음 공급하는 부분과 실제 T2의 입력은 미확인이다. |
| UNKNOWN | [이 T2의 실제 검증 함수 호출과 원문 유입 경로](24_ucrt_caller.md) | 재발급 요청자는 findmydeviced로 확인됐다. mobileactivationd에 검증 함수와 SEP 루트 공개키가 있으나 실제 호출을 보여 주는 증거는 부족하다. |
| UNKNOWN | [현재 T2 검증 시 두 CA 원문을 공급하는 구성요소](23_ca_sources.md) | 기존 iPhone 7 표본에서는 호출자 입력과 별도로 지정한 루트에서 두 CA를 확인했다. 후속 조사에서 재발급 요청자를 확인했다. 검증을 실행한 호출자와 체인은 미확인이다. |
| UNKNOWN | [이 T2의 실제 체인과 시스템 신뢰 평가의 관계](22_ca_locations.md) | Security.framework에서 SEP Root CA 지문을 직접 확인했다. 두 원문을 28번 조사에서 설치 파일에서도 확인했다. 기본 오프라인 평가에서 빠진 CA는 자동 보충되지 않았다. |
| UNKNOWN | [Keybag 비대칭 클래스 공개키와 T2 UIK 공개키의 동일성](19_t2_class_key_vs_uik.md) | 역할은 구분된다. 이 Mac의 두 키는 공개 인터페이스에서 각각 식별하지 못했다. |
| UNKNOWN | [사용자 Keybag의 T2 활성화 인증서 및 SHA-256 지문 포함 여부](18_t2_user_keybag.md) | 공개 Keybag 형식에 해당 항목이 명시되지 않았다. 이 Mac의 실제 포함 여부를 조회할 공개 기능을 확인하지 못했다. |
| UNKNOWN | [NIST의 플래시와 T2 EEPROM의 동일성 및 플래시의 인증서·지문 저장 여부](17_t2_flash_comparison.md) | 공통 도면과 로컬 시스템 정보에서 두 저장 장치를 동일한 부품으로 연결하거나, 대상 인증서와 지문의 보관 위치를 특정할 근거가 없었다. |
| UNKNOWN | [T2 EEPROM에 인증서 원문 또는 지문을 저장하는지](16_t2_eeprom_evidence.md) | 보안 저장 장치의 종류는 확인했다. 공개 자료와 Mac의 기존 진단 출력으로 원문·지문 각각의 저장 여부는 확인할 수 없었다. |
| UNKNOWN | [T2 시동 전 활성화 인증서의 저장 위치·원문·SHA-256](15_t2_activation_storage.md) | T2 보안 저장 장치의 종류는 확인했으나 인증서가 거기에 저장된다는 근거는 없었다. 공개 인증서 211건에서 식별할 수 없었다. |
| UNKNOWN | [시동 전 T2 활성화 인증서와 UCRT의 동일성](14_t2_activation_identity.md) | T2 문서는 명칭과 발급자를 특정하지 않고, 이 Mac에서는 양쪽 인증서의 지문을 확보하지 못했다. |
| UNKNOWN | 현재 Mac에 대응하는 UCRT의 원문과 발급기관, 일련번호, 유효기간 및 체인 | 공개 키체인과 시스템 정보에서 말단을 식별하지 못했고, 별도 공식 조회 기능도 확인하지 못했다. |
| UNKNOWN | [이 Mac의 UIK 공개키 곡선, 인코딩 길이 및 SPKI](20_t2_uik_curve.md) | 공개 키체인에서 P-256 비압축 65바이트로 확인된 3장은 모두 CA였다. 발급 대상이 이 Mac인 UCRT를 식별하지 못했다. |
| UNKNOWN | T2 UCRT의 하드웨어 코드와 OS 확장, 자료형 및 critical 플래그 | 분석할 T2 DER이 없어 필드 부재도 판정할 수 없다. |
| UNKNOWN | 두 컨트롤러 빌드 중 현재 실행 중인 bridgeOS와 두 항목이 표시되는 이유 | 시스템 정보에 서로 다른 두 항목이 반복 표시되며 활성 표시가 없다. |
| UNKNOWN | Library JSON·HTML 원본의 실제 바이트 수와 SHA-256 | Chrome의 두 다운로드가 차단됐다. 표시된 내용으로 원본 파일 전체의 무결성을 검증할 수 없다. |
| UNKNOWN | 대학 서버 PDF와 10월 17일 저자 공개본 사이의 차이 | 대학 서버 연결에 실패했다. 검토한 판본은 저자 GitHub의 고정 커밋이다. |
| UNKNOWN | iPhone 7 표본의 원 기기 소유 관계 및 Apple의 현재 신뢰·폐지 판정 | 서명 검증은 제공된 공개키와 서명의 일치만 입증한다. 원 기기 대조 및 온라인 폐지 조회는 하지 않았다. |

[키체인 외 추가 검사](10_official_interfaces.md)에서 Secure Enclave 지원은 확인했지만 이 Mac의 UCRT와 UIK 대응 공개키는 계속 UNKNOWN이다.

## 추가 확인

[로컬 실측 후속 보고서](11_local_followup.md)에서 공개 자료 216개를 추가 대조했다. 이 Mac에서 비교 표본의 기본 X.509 신뢰 결과는 직접 검증했다. Apple 서비스의 승인·폐지 상태는 여전히 미확인이다. 대학 판본의 4·6·7쪽은 웹 색인에서 핵심 서술을 대조했고 파일 전체 비교는 미완료다.

[UCRT 전용 정책을 별도로 검사](12_ucrt_policy.md)해 macOS가 해당 정책을 인식함을 확인했다. 이 검증에는 호출자가 제공하는 인증서가 필요하며 현재 T2 기기의 표본은 미확보다.

[CTEvaluateUcrt 입력 출처 조사](13_ucrt_input_provenance.md)에서 T2의 시동 전 확인 절차와 Apple 테스트 파일의 출처를 확인했다. 이 Mac의 실제 호출 주체와 인증서 전달 경로는 **UNKNOWN**이다.

[P-256 루트 CA 3장 검증](21_p256_root_ca_review.md)에서 세 루트의 신원을 확인했다. 기존 표본 두 체인의 발급자는 아니었으며 이 Mac의 T2 말단은 계속 미확인이다.

## 해석 기준

- **CONFIRMED**  파일 또는 로컬 출력에서 직접 검증
- **DOCUMENTED**  공식 문서 또는 소스에서 확인
- **INFERRED**  간접 근거로 추정
- **UNKNOWN**  판정할 근거 부족
- **NOT PRESENT**  직접 분석한 표본에 해당 필드 없음
- **RECONSTRUCTED**  기존 조사 기록에서 재구성

T2 인증서를 찾지 못한 결과는 공개 인터페이스에서의 관측 한계다. 비공개 저장소나 키의 실재 여부에 대한 결론을 내리지 않는다. 시스템 설정·키체인·보안 정책을 변경하지 않았고 관리자 권한, DFU, 개인키 추출, 활성화 기록 수집, 인증 요청 재현 또는 기기 식별값을 이용한 외부 조회는 사용하지 않았다.

[인증서 조회 범위](03_public_certificates.md) · [원본 검증](../references/integrity_report.md)

[비교 화면](../index.html) · [전체 목차](../README.md)
