**irecovery2와 Checkm8 6.0 libirecovery의 함수 구조 비교**

후속 조사에서 경고·자료형·꼬리 호출 경계를 보정하고 재비교했다. 최신 결과와 후보 59·60의 libusb 계열 근거는 [보정 후 비교 보고서](/Users/deniallee/Desktop/apple-t2-research/IRECOVERY2_CORRECTED_COMPARISON.md)를 참고한다. 아래 내용은 보정 전 분석 기록이다.

빌드 차이를 고려해 함수 경계·기본 블록·분기 구조·연산 형태·반환값·일부 외부 호출을 추가 비교했다. **이번 범위에서는 irecovery2에 Checkm8의 libirecovery 구현이 재사용됐다고 확정할 추가 근거를 확보하지 못했다.** 일반적인 getter와 오류 문자열 선택기의 유사한 구조는 발견했지만, 짧은 공통 패턴 또는 서로 다른 동작을 하는 후보와 구분해야 했다. 공통 코드의 부재나 독립적인 개발을 증명한 결과도 아니다.

앞서 img4tool과 Checkm8의 libplist 사이에서 확인한 함수 44개의 명령어 일치는 별도 결과로 유지된다. 이번 비교는 irecovery2와 libirecovery에 한정한다.

**입력과 확인된 빌드 차이**

| ID | 파일 | 함수 시작점 | 최소 macOS 기록 | SDK 기록 |
|---|---|---:|---|---|
| D15 | `t8012-DTS/resources/bin/irecovery2` | 139 | 10.9.0 | 10.9.0 |
| F03 | Checkm8 `Contents/Frameworks/libirecovery-1.0.3.dylib` | 68 | 10.15.0 | 10.15.4 |
| U05 | Checkm8 `Contents/Resources/libs/libirecovery-1.0.3.dylib` | 65 | 10.15.6 | 10.15.6 |

이는 Mach-O 로드 명령에서 읽은 값이다. 빌드 메타데이터가 서로 다르다는 근거이며 정확한 소스 릴리스·컴파일러 버전·최적화 옵션·작성 날짜를 확정하지 않는다. 또한 CLI 실행 파일과 라이브러리의 함수 수를 직접 비교해 기능 동일성이나 출처를 판정하지 않았다. [빌드 메타데이터](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/build-metadata.json) · [입력 파일 및 해시](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/inputs.json)

**어떤 구조를 비교했는가**

대상의 함수 시작점 139개에서 기본 블록 수, 내부 분기 연결의 지문, 조건 분기·호출·반환 수, 명령어 종류 및 P-code 연산 분포를 수집했다. 참조 라이브러리에서는 다음 진단·조회 함수 8개씩을 선택했다.

- `irecv_set_debug_level`
- `irecv_get_mode`
- `irecv_get_device_info`
- `irecv_strerror`
- `irecv_devices_get_all`
- `irecv_devices_get_device_by_client`
- `irecv_devices_get_device_by_product_type`
- `irecv_devices_get_device_by_hardware_model`

이름이 제거된 대상 함수는 주소나 기존 이름을 일치 조건으로 쓰지 않고 구조 지문으로 순위를 매겼다. 순위는 조사 우선순위를 위한 휴리스틱이며 코드 동일성의 확률이 아니다. 상위 후보 중 대상 18개와 참조 16개, 총 34개의 함수/파일 조합을 선별 디컴파일해 반환 형태, 메모리 저장 연산, 표준 함수 호출을 추가 확인했다. 원시 C 전체와 장치 명령·펌웨어 변경 흐름은 내보내지 않았다.

같은 이름을 가진 참조 라이브러리 두 파일끼리도 먼저 대조했다. 8쌍 중 6쌍은 기본 블록 연결 지문이 같았지만 `irecv_devices_get_device_by_client`와 `irecv_devices_get_device_by_product_type`은 달랐다. 이는 버전·빌드 차이를 고려할 때 엄격한 구조 일치만으로 모든 대응 함수를 찾을 수 없다는 사례다. API 이름이 같다는 사실 자체가 구현 동등성의 보증은 아니다. [구조 순위 및 참조 파일 간 비교](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/rankings.json)

**높은 순위 후보를 확정 일치로 채택하지 않은 이유**

아래 후보 번호는 현재 입력 파일의 함수 시작점 목록에 따른 내부 식별자다.

| 비교 대상 | 후보에서 관찰한 내용 | 판단 |
|---|---|---|
| 디버그 설정 / 기기 목록 반환 | D15 후보 60·123·124는 5개 명령, 한 기본 블록으로 단순 구조 순위가 매우 높았다. 추가 분석에서 포인터·상수 반환 형태가 관찰돼 전역 상태를 쓰는 디버그 설정 함수와 구분됐다. | 단순 구조의 충돌. 디버그 설정 코드 재사용으로 판정하지 않음 |
| 기기 목록 반환 | 후보 60은 정적 데이터 주소를 반환하는 형태다. 반환 대상으로 분류된 구역은 D15의 `__const`, 참조 함수는 `__data`였다. | 일반적인 포인터 반환 방식의 공통점. 데이터 내용과 자료구조 동일성은 미확인 |
| 기기 모드 조회 | 후보 128은 분기 모양이 비슷했지만 `free` 호출 및 메모리 저장이 관찰됐다. 참조 모드 조회 함수에는 함수 호출이 없다. | 단순 구조 유사성만으로 같은 조회 함수라고 볼 수 없음 |
| 기기 정보 조회 | 후보 51·52·53이 비슷한 짧은 분기 구조를 보였으나, 추가 분석에서 속성 조회 호출 또는 상수 반환 등 차이가 드러났다. | 같은 기기 정보 포인터 반환 구현이라고 확정하지 않음 |
| 오류 문자열 반환 | 후보 59는 여러 상수 문자열 중 하나를 반환하는 형태다. 반환 문자열 집합은 참조 라이브러리와 달랐다. | 역할 수준의 유사성만 확인 |
| 모델·제품 식별자 검색 | 후보들의 호출·분기·반환 조합에서 충분한 대응 근거를 확보하지 못했다. 일부 후보에는 `free` 호출 등이 있었으며 후보 138은 제어 흐름 복원 경고도 있었다. | 미확인. 같은 구현 또는 서로 다른 구현으로 단정하지 않음 |

이 표는 정확한 구현 이름을 대상에 부여한 결과가 아니다. 모델링된 반환·메모리 연산은 Ghidra의 자료형과 호출 규약 추론에도 영향을 받으므로, 경고가 있는 결과를 단독 증거로 사용하지 않았다. [대상 후보의 선별 의미 분석](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/results/D15-semantic.json) · [참조 F03](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/results/F03-semantic.json) · [참조 U05](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/results/U05-semantic.json)

**오류 문자열과 정적 자료의 보조 근거**

참조 두 파일의 `irecv_strerror`에서는 각각 14개의 상수 반환 문자열을 확인했고 두 집합은 모두 일치했다. D15 후보 59에서는 15개를 확인했으며 참조 집합과 해시가 일치한 문자열은 0개였다. 프로그램 전체의 임의 문자열 검색 결과와 실제 후보 함수의 반환 문자열 분석을 구분했다.

문자열 집합이 다르다는 사실은 후보 대응을 신중히 해야 한다는 근거다. 과거 버전에서 메시지가 바뀌었거나 다른 구현이 같은 형태의 선택기를 가질 수 있으므로, 이 차이만으로 공통 조상을 배제하지 않았다. [반환 객체 분류: D15](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/results/D15-return-anchors.json) · [F03](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/results/F03-return-anchors.json) · [U05](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/results/U05-return-anchors.json)

보조적인 정적 문자열 검사에서 D15에는 형식에 맞는 Apple 제품 식별자 3개, 참조 두 파일에는 각각 117개가 나타났다. 이는 내장 자료 구성의 차이일 뿐 지원 기종의 전체 목록이나 A2141 호환성 판정이 아니다. [정적 제품 식별자 검사](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/static-product-markers.json)

**분석 한계와 검증**

대상 18개와 참조 16개 모두 디컴파일 결과를 반환했지만 대상 7개·참조 각 4개에 경고 표식이 있었다. 특히 대상 후보 138에는 잘못된 명령어 또는 복원되지 않은 분기표를 뜻하는 검사 표식이 있어 확정 판단에 사용하지 않았다. 계산된 간접 분기는 초기 기본 블록 지문에 일부 연결이 빠질 수 있으며, 디컴파일 결과를 받았다는 사실이 정확한 의미 복원을 보증하지 않는다.

이번 참조 범위는 라이브러리별 진단·조회 함수 8개다. libirecovery 전체, 인라인된 모든 코드, 다른 버전에서 크게 재작성된 함수까지 전수 비교한 것은 아니다. 따라서 새롭게 귀속을 확정한 공통 libirecovery 구현은 0개이지만, 이를 재사용 코드가 전혀 없다는 결론으로 확대할 수 없다.

원본 저장소의 irecovery2, 현재 설치된 두 libirecovery, 이전 분석 사본 및 이번 분석 사본의 SHA-256이 모두 일치함을 확인했다. 원본·설치 앱·대상 장치에는 변경을 가하지 않았다. [최종 집계와 원본 무결성 확인](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/summary.json)

재현용 도구는 [구조 수집 스크립트](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/scripts/IRecoveryStructure.java), [선별 의미 분석 스크립트](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/scripts/IRecoverySemanticCheck.java), [순위 계산](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/rank_structures.py), [결과 검증](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/summarize_analysis.py)에 있다.
