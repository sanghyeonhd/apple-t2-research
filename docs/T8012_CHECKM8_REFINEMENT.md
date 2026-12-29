**디컴파일 경고 보정 및 이름에 의존하지 않는 라이브러리 코드 비교**

기존에 경고가 있었던 일반 라이브러리 함수 13개는 분석 정보를 보정한 뒤 모두 경고 없이 C 결과를 반환했다. 추가 함수 대조에서는 t8012-DTS의 `img4tool`과 설치된 Checkm8.info 6.0의 `libplist.3.dylib` 사이에서 **함수 44개의 명령어 구간 일치**를 확인했다. 이전에 확인한 5개를 포함하며 새로 확인한 것은 39개다. 다른 libplist 파일에서도 한 함수가 겹쳐, 파일 쌍 기준 검증은 45건이다.

심볼 이름이 대부분 제거된 `irecovery2`에서는 함수 시작점 139개를 대상으로 비교했지만, 선택한 범용 라이브러리 지문 217개와 일치하는 후보를 찾지 못했다. 이는 조사 범위 안에서의 음성 결과이며 코드 재사용이 없다는 증명은 아니다.

분석 범위는 plist·자료구조·해시 및 일부 진단 보조 함수다. 커널·보안 패치·잠금 우회·인증 처리 구현의 복원과 제품 간 대응은 포함하지 않았다. 원본 바이너리 대신 사본과 별도 Ghidra 분석 프로젝트를 사용했고, 대상 프로그램·기기·제품 서버를 실행하거나 접속하지 않았다.

**기존 경고 13개의 원인과 보정**

| 원인 | 확인 근거 | 적용한 분석 보정 |
|---|---|---|
| 함수 경계와 꼬리 호출 인식 부족 | Mach-O의 `LC_FUNCTION_STARTS`와 실제 명령어를 보면 `plist_copy`는 짧은 래퍼이며 별도 보조 함수로 점프한다. SHA1·SHA256 Transform도 보조 구현으로 넘어간다. | 컴파일러가 기록한 함수 경계를 선언하고, 다른 함수 시작점으로 향하는 직접 꼬리 점프를 호출 후 반환으로 표시 |
| 반환하지 않는 오류 처리의 정보 부족 | `plist_copy_node.cold.4`는 표준 `__assert_rtn` 호출로 끝난다. 이 호출을 반환하는 것으로 취급하면 뒤의 데이터를 명령어로 해석할 수 있다. | 표준 비반환 함수와 조건 분기·반환 없이 assertion을 호출하는 오류 처리 보조 함수에 비반환 속성 부여 |
| 읽기 전용 상수의 자료형 누락 | `plist_new_date`의 `DIVSD`는 8바이트 값을 읽으며 실제 IEEE-754 값은 `1000000.0`이다. | 분석 프로젝트에서 해당 상수를 `double`로 정의 |

이것은 Ghidra의 함수·흐름·자료형 정보 보정이다. 명령어 바이트를 고치거나 경고 출력 옵션을 끄지 않았다. 함수 시작점 선언 자체는 다른 함수의 구현 분석을 뜻하지 않으며, 명령어 분석은 허용 목록에 있는 일반 라이브러리 함수로 제한했다.

기존 경고 대상은 `plist_new_dict`, `plist_new_array`, `plist_new_string`, `plist_new_bool`, `plist_new_uint`, `plist_new_uid`, `plist_new_real`, `plist_new_data`, `plist_new_date`, `plist_free`, `plist_copy`, `SHA1_Transform`, `SHA256_Transform`이다. 이 13개 모두 최종 결과에서 기존 경고 표식이 없어졌다. [보정 전 경고](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/refinement/warnings-before.json) · [보정 후 경고](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/refinement/warnings-final.json) · [상수 자료형 근거](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/refinement/constant-types.json)

추가로 보조 함수를 포함한 11개 함수 쌍을 양쪽 파일에서 디컴파일했다. `plist_copy_node`에는 비반환 오류 처리에 대한 주석이, `plist_from_xml`에는 비반환 호출 및 도달 불가능한 블록을 제거했다는 주석이 남는다. 양쪽 파일에서 관찰되는 이 진단을 숨기지 않았다. 추가 대상에서 잘못된 명령어나 `halt_baddata` 표식은 확인되지 않았다. 따라서 **기존 13개의 경고 해소**와 **모든 보조 구현에 진단 메시지가 전혀 없음**은 구분해야 한다.

**더 강해진 코드 일치 근거**

단순 이름 검색으로만 비교하지 않았다. 설치본의 일반 라이브러리 함수에서 명령어 지문을 만들고, 저장소 파일의 함수 시작점에서 이름을 조건으로 사용하지 않고 비교했다. 그 뒤 이름·경계가 함께 일치하는 범용 함수들을 따로 검증했다.

검증된 44개는 모두 `img4tool`과 `libplist.3.dylib` 사이의 결과다. `plist_get_node_type`은 설치본의 `libplist-2.0.3.dylib`에도 일치한다. 원본 저장소 파일과 현재 설치된 앱 파일을 직접 읽고, macOS `nm`의 전역·로컬 심볼 주소와 Mach-O 세그먼트 위치로 파일 오프셋을 별도 계산해 45건의 바이트 일치를 다시 확인했다. 이전의 다섯 함수도 모두 유지됐다.

다음 일곱 함수는 명령어 구간뿐 아니라 정규화한 디컴파일 본문도 일치했다.

| 함수 | 동일 명령어 구간 |
|---|---:|
| `plist_from_bin` | 248바이트 |
| `plist_data_hash` | 116바이트 |
| `plist_free_node` | 118바이트 |
| `plist_array_post_insert` | 126바이트 |
| `plist_access_pathv` | 185바이트 |
| `node_list_insert` | 140바이트 |
| `node_list_remove` | 115바이트 |

이 결과는 단일한 짧은 getter보다 공통 libplist 계열 구현의 포함을 뒷받침하는 근거가 강하다. 다만 정확한 업스트림 릴리스, 직접 복사 방향, 동일 빌드 환경, 전체 제품 구현의 동일성은 확정하지 않는다. 같은 함수의 명령어 바이트라도 참조 데이터와 호출 대상까지 모두 동일하다고 검증한 것은 아니다. 정규화한 C 본문 역시 의미 동등성의 수학적 증명이 아니다. [검증 결과 및 함수별 목록](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/refinement/verified-findings.json)

**심볼이 제거된 파일을 포함한 비교 범위**

아래 여섯 파일의 함수 시작점에서 일반 라이브러리 지문을 대조했다. 기준 파일은 설치본의 주 실행 파일, NMSSH, libcrypto, libplist 두 파일, libirecovery 두 파일이다. 사용한 지문은 연속된 명령어 구간, 최소 크기·명령 수 등 조건을 통과한 217개이며, 다른 구현의 같은 함수도 별도 지문으로 포함된다.

| 저장소 파일 | 메타데이터에 남은 함수 시작점 | 결과 |
|---|---:|---|
| `ibootim` | 37 | 선택한 지문과 일치 없음 |
| `img4` | 134 | 선택한 지문과 일치 없음 |
| `img4tool` | 5,861 | 검증된 일반 라이브러리 함수 44개 |
| `irecovery` | 9 | 선택한 내부 구현 지문과 일치 없음. 외부 라이브러리 import와 구분 |
| `irecovery2` | 139 | 텍스트 영역의 정의 심볼은 1개만 남지만 함수 시작점은 139개. 선택한 지문과 일치 없음 |
| `pzb` | 2,105 | 선택한 지문과 일치 없음 |

217개 지문은 모든 라이브러리 함수나 모든 빌드를 대표하지 않는다. 다른 컴파일러, 최적화, 코드 배치, 인라인화, 누락된 함수 시작점, 짧거나 비연속적인 함수는 일치를 놓칠 수 있다. 특히 `irecovery2`의 결과는 전수 의미 분석이나 전체 libirecovery 구현 비교가 아니다. [함수 경계·일반 심볼 메타데이터](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/refinement/macho-metadata.json) · [이름에 의존하지 않은 비교 결과](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/refinement/stripped-candidates.json)

원시 검사에서는 추가로 매우 짧은 getter와 같은 바이트가 다른 위치에서도 14건 발견됐다. 이들은 라이브러리 출처를 특정할 수 없어 위 44개에 포함하지 않았다. 재배치에 따라 달라질 수 있는 주소 피연산자 등을 가린 지문이 맞는 후보 55쌍도 발견했으나, 해당 호출 대상·참조 데이터의 의미까지 검증하지 않아 확정 일치 수에는 포함하지 않았다. 후보 수를 코드 재사용 확정 수로 합산하지 않았다.

**검증과 보존**

저장소 입력 19개와 설치본 Mach-O 14개, 각각의 분석 사본이 기존 SHA-256 기록과 일치하는지 다시 확인했다. 모두 일치했다. 별도 분석 프로젝트 외에 원본 저장소·설치 앱·대상 장치는 변경하지 않았다.

분석·검증 도구와 결과는 [refinement 폴더](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/refinement), [함수 경계 보정 스크립트](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/scripts/RefineLibraryBoundaries.java), [흐름 보정 스크립트](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/scripts/RefineLibraryFlows.java), [원본 바이트 독립 검증 도구](/Users/deniallee/Desktop/apple-t2-research/t8012-binary-audit/refinement/verify_findings.py)에 있다. 이전 결과는 [첫 바이너리 비교 보고서](/Users/deniallee/Desktop/apple-t2-research/T8012_CHECKM8_BINARY_REUSE.md)에 보존했다.

아래 목록의 함수 이름은 비교를 위해 선행 밑줄을 정리한 표기다. 로컬 내부 함수도 포함되므로 모두 공개 API라는 뜻은 아니다.

| 확인된 함수 | 동일 명령어 구간 |
|---|---:|
| `node_attach` | 77바이트 |
| `node_child_position` | 59바이트 |
| `node_detach` | 47바이트 |
| `node_first_child` | 27바이트 |
| `node_insert` | 92바이트 |
| `node_list_add` | 51바이트 |
| `node_list_insert` | 140바이트 |
| `node_list_remove` | 115바이트 |
| `node_n_children` | 18바이트 |
| `node_next_sibling` | 18바이트 |
| `node_nth_child` | 44바이트 |
| `node_prev_sibling` | 19바이트 |
| `plist_access_pathv` | 185바이트 |
| `plist_array_append_item` | 68바이트 |
| `plist_array_get_item` | 61바이트 |
| `plist_array_get_item_index` | 49바이트 |
| `plist_array_get_size` | 34바이트 |
| `plist_array_insert_item` | 96바이트 |
| `plist_array_item_remove` | 91바이트 |
| `plist_array_next_item` | 75바이트 |
| `plist_array_post_insert` | 126바이트 |
| `plist_array_remove_item` | 112바이트 |
| `plist_data_hash` | 116바이트 |
| `plist_dict_get_item_key` | 61바이트 |
| `plist_dict_get_size` | 35바이트 |
| `plist_dict_item_get_key` | 43바이트 |
| `plist_dict_next_item` | 116바이트 |
| `plist_dict_remove_item` | 125바이트 |
| `plist_free` | 17바이트 |
| `plist_free_node` | 118바이트 |
| `plist_from_bin` | 248바이트 |
| `plist_from_memory` | 45바이트 |
| `plist_get_data` | 19바이트 |
| `plist_get_data_ptr` | 47바이트 |
| `plist_get_data_val` | 73바이트 |
| `plist_get_node_type` | 28바이트 |
| `plist_get_parent` | 19바이트 |
| `plist_get_string_ptr` | 45바이트 |
| `plist_is_binary` | 31바이트 |
| `plist_set_bool_val` | 33바이트 |
| `plist_set_data_val` | 21바이트 |
| `plist_set_real_val` | 37바이트 |
| `plist_set_uid_val` | 36바이트 |
| `plist_set_uint_val` | 36바이트 |
