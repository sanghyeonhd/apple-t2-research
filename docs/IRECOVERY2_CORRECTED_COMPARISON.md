# irecovery2 함수 경계·자료형 보정 후 재비교

후속 조사에서는 공식 libusb 1.0.9 소스와 함수 18개를 대조하고 Checkm8 전체 Mach-O 파일에 대한 지문 검사를 진행했다. 최신 결과는 [libusb 공식 소스 비교 보고서](/Users/deniallee/Desktop/apple-t2-research/LIBUSB_109_COMPARISON.md)에 있다.

**이전에 남았던 제어 흐름 복원 실패와 전역 자료형 중첩 경고를 해소하고, 대상 18개와 Checkm8 6.0의 libirecovery 참조 16개를 다시 분석했다. 이 범위에서 추가 libirecovery 코드 재사용을 확정할 근거는 확보하지 못했다.** 대신 후보 59·60을 libusb 계열 함수로 분류할 강한 근거를 확보했다. 후보 60이 반환하는 데이터에 기록된 버전은 **1.0.9**다.

이는 이전에 제외했던 후보를 경고 때문에 계속 제외한 결과가 아니다. 경고 원인과 함수 경계를 보정한 뒤 같은 후보군을 다시 비교한 결과다. 원본 저장소의 실행 파일, 설치 앱 및 분석용 바이너리 사본의 SHA-256은 기존 기록과 모두 일치한다. 변경한 것은 별도 Ghidra 프로젝트의 분석 정보와 분석 스크립트·보고서다.

## 비교 범위와 최종 검증

| 입력 | 역할 | 재분석한 함수 수 |
|---|---|---:|
| D15 | `checkm8-real/t8012-DTS/resources/bin/irecovery2` | 18 |
| F03 | 설치 앱의 `Contents/Frameworks/libirecovery-1.0.3.dylib` | 8 |
| U05 | 설치 앱의 `Contents/Resources/libs/libirecovery-1.0.3.dylib` | 8 |

참조 함수는 `irecv_set_debug_level`, `irecv_get_mode`, `irecv_get_device_info`, `irecv_strerror`, `irecv_devices_get_all`, `irecv_devices_get_device_by_client`, `irecv_devices_get_device_by_product_type`, `irecv_devices_get_device_by_hardware_model`이다.

| 검사 | 보정 전 | 최종 결과 |
|---|---:|---:|
| 경고가 있는 함수/파일 조합 | 15 | 3 |
| 전역 자료형 중첩 경고 | 14 | 0 |
| 분기표 복원 실패 경고 | 1 | 0 |
| 간접 점프를 호출로 임시 취급한 경고 | 1 | 0 |
| 정상적인 비복귀 호출 안내 | 0 | 3 |
| 최종 디컴파일 완료 | — | 34/34 |
| 함수 본문이 기록된 시작점·종료 범위 안에 있음 | — | 34/34 |

분기표 복원 실패와 간접 점프 경고는 같은 후보 138에서 발생했으므로 경고 줄 수와 함수 수는 다르다. 마지막 범위 검사는 원래 메타데이터와의 일관성 검사이며, 모든 함수의 의미와 경계가 완벽하게 복원됐다는 증명은 아니다. [집계 및 원본 무결성 검증](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/corrections/summary.json)

## 실제 보정 내용

### 후보 138: 인접 임포트 스텁으로 이어지던 잘못된 흐름

기존 분기표 경고 주소는 `0x10000df62`였다. Mach-O의 간접 심볼 테이블을 별도로 읽어 확인한 결과, 이 위치는 `_objc_registerThreadWithCollector`에 대응하는 **6바이트 `__stubs` 항목**이다. 후보 138의 기록된 함수 범위 밖에 있으며, 애플리케이션의 분기표라는 근거가 없었다.

Mach-O 임포트 정보로 외부 함수와 스텁을 연결하고, `stack_chk_fail` 등 표준 비복귀 함수의 속성을 등록했다. 이 보정 뒤 후보 138의 복원 실패 경고가 사라지고, 스택 검사 실패 호출에 대한 `Subroutine does not return` 안내만 남았다. 이것은 후보 138이 실제로 Objective-C 등록 함수를 호출한다는 뜻이 아니다. 잘못 따라간 인접 코드와 정상 종료하지 않는 오류 경로를 구분한 결과다.

임포트 연결은 D15 97개, F03 65개, U05 65개로 총 227개다. Objective-C 함수의 `void (void)` 선언은 로컬 [Apple SDK 헤더](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/usr/include/objc/objc-auto.h:113)로 확인했다. 현재 SDK의 선언을 자료형 근거로 사용했으며, 과거 런타임의 내부 구현까지 동일하다고 가정하지 않았다.

[독립 임포트 표](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/corrections/import-stubs.json) · [보정 전 D15 경고](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/corrections/results/before/D15-warnings.json) · [최종 D15 분석](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/corrections/results/rechecked/D15-semantic.json)

### 전역 데이터 11곳: 접근 폭에 근거한 자료형 보정

기본 1바이트 자료형으로 취급되던 데이터에 대해 실제 명령어의 읽기·쓰기 폭을 확인했다. 직접 접근으로 7곳을 확인했고, 나머지 4곳은 테이블 기준 주소와 상수 오프셋을 계산해 8바이트 읽기를 확인했다.

- D15: 8바이트 데이터 5곳.
- F03: 8바이트 데이터 2곳과 4바이트 데이터 1곳.
- U05: 8바이트 데이터 2곳과 4바이트 데이터 1곳.

분석 정보에는 `undefined8` 또는 `undefined4`를 적용했다. 폭만 확인됐으므로 구조체 필드 이름이나 콜백의 상세 인자형까지 추측해서 지정하지 않았다. 이를 통해 기존 자료형 중첩 경고 14개가 사라졌다.

[D15 직접 접근 근거](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/corrections/results/D15-annotations.json) · [D15 인덱스 접근 근거](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/corrections/results/D15-indexed-widths.json) · [F03](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/corrections/results/F03-annotations.json) · [U05](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/corrections/results/U05-annotations.json)

### 후보 51·52·53: 간접 꼬리 호출의 함수 경계

세 후보는 기록된 범위가 각각 48바이트인 짧은 래퍼다. 스택 프레임 설정 후 `POP RBP`로 프레임을 복구하고 곧바로 레지스터를 통해 점프하는 명령어 패턴을 확인했다. 해당 점프를 간접 꼬리 호출로 지정해 호출 대상의 본문을 래퍼 내부처럼 펼치지 않도록 했다.

최종 결과는 세 함수 모두 기본 블록 3개, 간접 호출 1개, 호출 결과 또는 상수 반환 형태다. 보정 도중 후보 51이 호출 대상의 내부 흐름까지 포함해 44개 블록으로 나타났던 문제도 해소됐다. 이들의 호출 대상 역할이나 인자 구조는 확정하지 않았다.

따라서 앞선 보고서에서 후보 51에 관찰됐던 속성 조회 호출은 **래퍼 자체의 기능을 확정하는 근거로 사용하지 않는다.** 경계 보정 후에는 일반적인 간접 호출 래퍼로 해석해야 한다. [꼬리 호출 보정 근거](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/corrections/results/D15-wrapper-tails.json)

## 새로 확인한 libusb 계열 근거

후보 59가 실제로 반환하는 상수 문자열의 해시를 대조했다. `LIBUSB_SUCCESS`와 `LIBUSB_ERROR_*` 이름 14개, 기본 응답 `**UNKNOWN**`가 확인됐으며, 후보에서 수집한 반환 문자열 15개 전체를 설명한다. 프로그램 안에 문자열이 존재한다는 사실만으로 귀속한 것이 아니라, 해당 함수의 반환 객체와 대조했다. 오류 코드의 이름을 돌려주는 역할은 공식 문서의 `libusb_error_name`과 부합한다. [libusb API 문서](https://libusb.sourceforge.io/api-1.0/group__libusb__misc.html)

인접한 후보 60은 정적 데이터 주소를 반환한다. 해당 데이터를 공개된 `libusb_version` 구조의 x86_64 배치로 읽으면 `major=1`, `minor=0`, `micro=9`, `nano=0`, `rc=""`, `describe=""`가 나온다. 따라서 버전 구조체를 반환하는 `libusb_get_version` 계열이라는 해석을 뒷받침한다. [공식 구조체 정의](https://libusb.sourceforge.io/api-1.0/structlibusb__version.html)

**내장된 버전 값 1.0.9를 확인한 것이며, 수정되지 않은 공식 libusb 1.0.9 바이너리 또는 특정 소스 커밋과의 완전 일치를 증명한 것은 아니다.** 함수 이름은 제거돼 있으므로 이 귀속은 반환 문자열·자료구조·함수 형태를 종합한 판단이다. 두 후보의 귀속을 irecovery2 전체의 출처로 확대하지 않는다.

[libusb 계열 증거](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/corrections/libusb-family-evidence.json) · [바이너리를 실행하지 않는 재현 스크립트](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/corrections/identify_libusb_family.py)

## 다시 대조한 결과

보정된 P-code 연산 분포, 반환 형태, 기본 블록 수, 인식된 표준 호출 및 모델링된 전역 출력 특징을 함께 비교했다. 이 특징들이 모두 일치한 조합은 후보 60과 두 참조 파일의 `irecv_devices_get_all`뿐이었다. 그러나 후보 60이 가리키는 것은 위에서 확인한 버전 데이터다. 짧은 정적 주소 반환 함수의 구조가 같다는 사실만으로 기기 목록 반환 구현의 재사용이라고 볼 수 없다.

| 후보 | 보정 후 판단 |
|---|---|
| 138 | 복원 실패로 인한 제외 사유 해소. 재분석 후에도 선택한 libirecovery 조회 API와의 대응 근거 부족 |
| 51·52·53 | 간접 호출 래퍼 경계 확인. 단순 기기 정보 포인터 반환 함수와 구분 |
| 59 | libusb 오류 이름 반환 함수 계열이라는 강한 근거. `irecv_strerror` 대응 후보로 채택하지 않음 |
| 60 | libusb 버전 구조체 반환 계열이라는 강한 근거. `irecv_devices_get_all`과의 단순 구조 충돌 |
| 128 | `free` 호출 등을 포함해 선택한 모드 조회 함수와 차이가 있음 |
| 123·124 | 상수 반환 형태. 전역 상태를 쓰는 디버그 설정 함수와 구분 |

같은 이름을 가진 F03·U05 참조 함수 8쌍 중에서도 위 특징이 모두 같은 것은 6쌍이었다. 나머지 2쌍은 `irecv_devices_get_device_by_client`와 `irecv_devices_get_device_by_product_type`이다. 이 교차 확인은 버전·빌드 차이가 있으면 특징의 완전 일치만으로 대응 함수를 모두 찾을 수 없다는 한계를 보여준다. 특징 일치는 의미 동등성 증명이 아니며, 특징 불일치도 공통 소스 계보의 부재를 증명하지 않는다.

이번 결과는 **선택한 대상 후보 18개와 참조 API 8종의 범위**에 한정한다. libirecovery 전체나 인라인·재작성된 모든 코드를 전수 대조한 결과가 아니다. 기존에 별도 확인했던 img4tool–libplist 함수 44개의 명령어 일치 결과도 이번 재비교와 별개다.

## 남은 안내와 재현 자료

최종 결과에 남은 `Subroutine does not return` 안내는 D15 후보 138, F03 후보 43, U05 후보 41의 세 곳이다. 모두 `stack_chk_fail` 호출이 확인된 경로이며, 실패하면 정상 반환하지 않는다는 정보를 표현한다. 경고를 문자열에서 삭제하거나 무시하도록 설정하지 않았다.

최종 실행은 [재분석 로그](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/corrections/logs/recompare-boundaries.log)에, 최종 산출물은 [D15](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/corrections/results/rechecked/D15-semantic.json), [F03](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/corrections/results/rechecked/F03-semantic.json), [U05](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/corrections/results/rechecked/U05-semantic.json)에 있다. 중간 `results/after/*-warnings.json`은 자료형 보정 직후 기록이며, 최종 판단에는 꼬리 호출 보정까지 반영한 `results/rechecked/`를 사용했다.

재현용 분석 도구는 [임포트·자료형 보정](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/scripts/IRecoveryRepairAnnotations.java), [상수 주소 전파와 접근 폭 확인](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/scripts/IRecoveryIndexedDataWidths.java), [래퍼 꼬리 호출 보정](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/scripts/IRecoveryWrapperTailCalls.java), [선별 재분석](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/scripts/IRecoverySemanticRecheck.java), [집계·해시 검증](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/corrections/summarize_corrections.py)이다. 수정된 분석 프로젝트는 [별도 Ghidra 프로젝트](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/irecovery-cfg/corrections/projects/IRecoveryStructure.gpr)에 보관했다.

대상 실행 파일이나 설치 앱을 실행하지 않았고, 제품 서버에 접속하거나 연결된 Mac의 상태를 변경하지 않았다. 분석용 Java·Python 도구만 실행했다.
