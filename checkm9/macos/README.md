# Checkm9 · macOS 진단 앱

Finder에서 [Checkm9.app](../dist/Checkm9.app)을 더블클릭합니다. 이 Mac에서 만든 Intel용 앱은 Python과 서명 검증 라이브러리를 포함합니다. [ZIP](../dist/Checkm9-macOS-x86_64.zip)에는 같은 앱을 담았습니다. 로컬 빌드에 임시 서명을 적용했으며 Apple 공증은 받지 않았습니다.

1. **진단 개요**에서 자동으로 읽은 현재 USB 장치를 확인합니다. 기간을 선택하고 **전체 진단 시작**을 누르면 USB를 다시 확인한 뒤 macOS 복구 로그를 수집합니다. 중단하면 직전 결과를 유지합니다.
2. **USB 장치**에서 Mac 내부 장치와 외부 또는 미확인 장치를 구분합니다. 하단에 수집 도구별 상태와 추가 메시지가 표시됩니다.
3. **복구 로그**에서 통합 로그 수집, 텍스트·JSON·NDJSON 가져오기, Console의 `.logarchive` 열기 중 하나를 선택합니다. 파일은 한 번에 8개, 각 8 MiB까지 가져옵니다. 시간 범위는 통합 로그와 아카이브에 적용합니다. **예시 로그**는 합성 데이터로 표시되며, 새로 수집하면 기존 로그 목록을 교체합니다. 검색과 필터는 화면에만 적용됩니다.
4. **파일 검증**에서 파일을 선택해 SHA-256을 계산합니다. 신뢰하는 해시를 입력한 경우에만 일치 여부가 표시됩니다. Ed25519 검증에는 PEM 공개키와 64바이트 원본 서명 파일을 함께 지정합니다. 서명 검사는 64 MiB까지 지원하고, SHA-256만 계산할 때는 파일을 나눠 읽습니다.
5. **보고서**에서 포함할 현재 결과를 확인한 뒤 **보고서 저장**으로 상위 폴더를 선택합니다. 새 하위 폴더에 HTML, JSON, Markdown 파일이 생성됩니다. 파일 검증 결과는 SHA-256과 검사 시각, 크기 및 일치 여부를 포함합니다.

## 앱 다시 빌드하기

macOS에서 Xcode 명령줄 도구와 Python 3.13을 사용합니다. 프로젝트 루트에서 다음 명령으로 현재 Mac의 아키텍처에 맞는 앱과 ZIP을 만듭니다.

```sh
python3 -m venv .venv
.venv/bin/python -m pip install -r macos/requirements.txt
.venv/bin/python -B -m unittest tests.test_diagnostics tests.test_signatures tests.test_integrity tests.test_desktop -v
.venv/bin/python -B macos/build.py
```

## 검증 결과

Intel Mac과 macOS 15.7.4에서 진단 27개, 서명 14개, 무결성 및 내보내기 6개, 앱 통합 2개가 통과했습니다. 패키징한 앱에서 수집과 중단, 예시 로그 검색, 공개키와 서명 선택, SHA-256 일치 확인, 세 형식 저장을 확인했습니다. 실제 외부 복구 기기와 별도의 Console 아카이브는 이 테스트에 사용하지 않았습니다.

검사한 ZIP의 SHA-256은 `2524faa71e8611fdbe83b35aa295cf9b0ee4fbb1ba5195822bfaa9a3442ec953`입니다. 재빌드하면 값이 달라질 수 있습니다.
