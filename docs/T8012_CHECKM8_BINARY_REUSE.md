**t8012-DTS와 설치된 Checkm8.info 6.0의 바이너리 코드 대조**

**범용 plist 처리 함수에서 실제로 같은 명령어 바이트를 확인했다.** `t8012-DTS/resources/bin/img4tool`과 Checkm8 설치본의 `libplist.3.dylib` 사이에서 함수 5개의 명령어 구간이 일치한다. 설치본의 다른 libplist 파일에도 그중 한 함수가 일치해 파일 쌍 기준으로는 6건이다. 이는 동일한 범용 코드가 포함됐다는 직접적인 근거지만, Checkm8이 t8012-DTS에서 직접 복사했다는 출처·방향의 증거는 아니다.

19개 파일을 모두 디컴파일한 결과는 아니다. 19개 전체의 파일 형식·해시·동적 의존성을 확인하고, 일반 라이브러리 구현이 식별된 `img4tool`과 설치본의 공개 함수들을 선별 디컴파일했다. 커널·보안 패치·우회·인증 처리의 구현과 제품 간 대응 관계는 분석하지 않았다. 대상 바이너리 실행, 빌드, 서버 접속, 기기 조작도 수행하지 않았다.

**실제로 일치한 구간**

저장소 측 파일은 아래 표 전체에서 `resources/bin/img4tool`이다. 설치본 파일은 `/Applications/Checkm8.info [iCloud Bypass MacOS T2].app/Contents/Resources/libs/` 안에 있다.

| 설치본 파일 | 함수 | 동일 명령어 구간 | 정규화한 디컴파일 본문 |
|---|---|---:|---|
| `libplist.3.dylib` | `plist_get_data_ptr` | 47바이트 / 19개 명령 | 일치 |
| `libplist.3.dylib` | `plist_get_data_val` | 73바이트 / 25개 명령 | 불일치 |
| `libplist.3.dylib` | `plist_get_node_type` | 28바이트 / 11개 명령 | 일치 |
| `libplist.3.dylib` | `plist_get_parent` | 19바이트 / 9개 명령 | 일치 |
| `libplist.3.dylib` | `plist_get_string_ptr` | 45바이트 / 18개 명령 | 일치 |
| `libplist-2.0.3.dylib` | `plist_get_node_type` | 28바이트 / 11개 명령 | 일치 |

검증은 두 방식으로 수행했다. 먼저 Ghidra가 식별한 각 함수의 명령어 바이트를 SHA-256으로 비교했다. 이어 별도 Python 도구가 macOS `nm`의 공개 심볼 주소와 Mach-O 세그먼트 정보를 이용해 원본 사본의 파일 위치를 계산하고, 해당 길이의 바이트를 직접 읽어 비교했다. 6건 모두 원시 바이트 및 Ghidra 지문과 일치했다. 비교 도구는 대상 함수를 호출하지 않는다.

동일 바이트는 표에 적힌 명령어 구간에 대한 결과다. 함수가 참조하는 데이터와 호출 대상의 구현까지 같다고 검증한 것은 아니다. 특히 `plist_get_data_val`은 명령어 구간이 같아도 디컴파일 본문은 달랐다. 심볼·자료형·호출 대상 인식 등 분석 문맥에 따른 차이 가능성이 있어, 두 결과를 구분해 기록했다. 일치한 다섯 함수의 저장소 측 디컴파일 본문에는 이번 검사에서 경고 표식이 없었다.

함수들이 19~73바이트로 짧다는 한계도 있다. 여러 plist 함수의 이름과 코드가 함께 일치하므로 공통 libplist 계열 구현의 포함과 부합하지만, 정확한 업스트림 커밋·릴리스·빌드 환경 또는 복사 방향을 확정하지 않는다. 파일명의 `.3`이나 `2.0.3`만으로 소스 릴리스를 정하지 않았다. [함수별 비교 및 독립 검증 결과](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/comparison.json)

**19개 파일 각각의 처리 범위**

표의 파일명은 저장소 기준이다. 이름에 근거한 역할 추정과 실제 구현 확인을 구분했다. 19개 모두 설치본 Mach-O 파일 14개와 전체 SHA-256이 일치하지 않았다.

| ID | 파일 | 확인한 내용 및 분석 범위 |
|---|---|---|
| D01 | `resources/StagedFiles/kernel.patched` | ARM64 Mach-O 커널 자료로 명명됨. 헤더·해시 확인, 패치 차이와 구현 미분석 |
| D02 | `resources/StagedFiles/kernel.raw` | ARM64 Mach-O 커널 자료로 명명됨. 헤더·해시 확인, 커널 구현 미분석 |
| D03 | `resources/bin/Kernel64Patcher` | x86_64, 패치 도구 명칭. 파일·동적 의존성만 확인 |
| D04 | `resources/bin/dtree_patcher` | x86_64, 패치 도구 명칭. 파일·동적 의존성만 확인 |
| D05 | `resources/bin/eclipsa7000` | x86_64, IOKit·CoreFoundation 의존성. 기기 제어 구현 미분석 |
| D06 | `resources/bin/eclipsa7001` | x86_64, IOKit·CoreFoundation 의존성. 기기 제어 구현 미분석 |
| D07 | `resources/bin/eclipsa8000` | x86_64, IOKit·CoreFoundation 의존성. 기기 제어 구현 미분석 |
| D08 | `resources/bin/eclipsa8003` | x86_64, IOKit·CoreFoundation 의존성. 기기 제어 구현 미분석 |
| D09 | `resources/bin/iBoot64Patcher` | x86_64, 패치 도구 명칭. 파일·동적 의존성만 확인 |
| D10 | `resources/bin/iPwnder32` | x86_64+ARM64 범용 바이너리. 파일·동적 의존성만 확인 |
| D11 | `resources/bin/ibootim` | 외부 `libpng16.16.dylib` 의존성과 PNG 정보 조회 함수 import 확인. 해당 libpng 구현이 파일 안에 있다는 증거로 사용하지 않음 |
| D12 | `resources/bin/img4` | 외부 `libcrypto.35.dylib` 의존성. 선택한 일반 함수 이름 목록에서 내부 비교 후보를 찾지 못함. 형식 변환·서명 처리 구현 미분석 |
| D13 | `resources/bin/img4tool` | 내부에 정의된 MD5·SHA1·SHA256 및 plist 함수 35개 선별 디컴파일. 표의 plist 일치 확인. 프로그램 주 제어·인증 처리 미분석 |
| D14 | `resources/bin/irecovery` | 외부 `libirecovery.3.dylib` 의존성. `irecv_get_device_info`, `irecv_get_mode`, `irecv_set_debug_level`, `irecv_strerror` import 확인. 설치본에도 같은 API 이름이 있으나 import는 구현 코드 복사의 증거가 아님 |
| D15 | `resources/bin/irecovery2` | IOKit·CoreFoundation 등 의존성. 선택한 공개 일반 함수 이름으로 내부 비교 대상을 식별하지 못함. 코드가 없다는 뜻은 아니며 제어 흐름 미복원 |
| D16 | `resources/bin/kairos` | x86_64. 파일·동적 의존성 확인, 펌웨어 변경 구현 미분석 |
| D17 | `resources/bin/kairos.old` | x86_64. 파일·동적 의존성 확인, 펌웨어 변경 구현 미분석 |
| D18 | `resources/bin/pzb` | 외부 `libcurl.4.dylib` 의존성 및 curl 초기화·정리 등의 import 확인. Checkm8의 curl 코드와 동일 구현이라는 판단은 하지 않음 |
| D19 | `resources/bin/tsschecker` | x86_64, libcurl·IOKit 등의 동적 의존성. 인증·서명 조회 흐름과 구현 미분석 |

Mach-O 19개에는 호스트 도구뿐 아니라 커널 이미지도 포함돼 있으므로 모두 같은 종류의 실행 프로그램은 아니다. 파일별 SHA-256·크기·형식과 설치본 동일 파일 유무는 [전체 목록](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/inventory.json), 동적 의존성 및 제한된 일반 심볼 검사는 [라이브러리·심볼 목록](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/generic-symbols.json)에 있다. 전체 파일 해시 불일치는 부분 코드 재사용이 없다는 뜻이 아니다.

**디컴파일 범위와 불확실성**

Ghidra 12.2에서 저장소 파일 1개와 설치본 파일 6개의 선별 함수 122개에 대해 C 형태의 결과를 받았다. 저장소 측 35개, 설치본 측 87개다. 설치본은 NMSSH, 주 실행 파일, libcrypto, libirecovery 및 libplist 두 파일이다. 같은 이름으로 직접 대조할 수 있었던 쌍은 해시 함수 36쌍과 plist 함수 46쌍, 총 82쌍이다. libirecovery 진단 보조 함수 5개는 저장소 측 대응 구현을 식별하지 못해 같은 이름의 구현 비교에는 포함하지 않았다.

MD5·SHA1·SHA256은 공개 함수 이름이 겹쳤지만 선택한 함수의 명령어 바이트 및 정규화 본문 일치를 찾지 못했다. 이것이 서로 다른 원천 코드라는 증명은 아니다. 버전·컴파일러·최적화·분석 상태가 다를 수 있으며, 이번 비교는 의미 동등성을 증명하는 분석이 아니다.

저장소의 선별 함수 35개 중 13개 결과에 Ghidra의 `WARNING` 표식이 있었다. 특히 `plist_copy`에는 잘못 해석한 명령을 나타내는 표식과 `halt_baddata`가 포함돼 해당 결과를 신뢰할 수 있는 전체 함수 복원으로 취급하지 않았다. C 결과를 받았다는 사실과 정확한 디컴파일 성공은 다르다. 다른 설치본 파일의 기존 자동 분석에도 시간 제한이 있었으며, 이번에는 전체 자동 분석을 다시 실행하지 않았다. [저장소 측 선별 결과와 경고](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/results/D13.json)

정규화 본문 지문은 주석·공백·일부 자동 생성 이름을 정리한 결과다. 명령어 이름만 비교하는 별도 지문도 수집했지만, 그 일치만으로 코드 재사용을 판정하지 않았다. 원시 C 전체나 제품의 제어 흐름은 내보내지 않았다. [선별 디컴파일 스크립트](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/scripts/GenericLibraryFingerprint.java) · [독립 파일 바이트 검증 도구](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/compare_results.py)

이번 결과로 확인되는 것은 일부 범용 plist 코드의 동일성이다. t8012-DTS와 Checkm8의 전체 기능 동일성, 직접적인 코드 복사 관계, 잠금 우회 구현의 공통점, A2141에서의 실제 작동 또는 개인정보 전송 여부는 입증되지 않았다.

분석 후 저장소 원본 19개와 분석 사본, 설치본 Mach-O 14개와 기존 분석 입력의 해시가 모두 기록과 일치하는지 확인했다. 원본 저장소·설치 앱·대상 기기를 변경하지 않았다. [입력 무결성 확인](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/integrity.json)
