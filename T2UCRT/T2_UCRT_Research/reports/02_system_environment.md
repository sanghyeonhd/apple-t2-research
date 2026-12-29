# 02  로컬 Mac과 T2 시스템 정보

> [29번 후속 조사](29_bridgeos_ucrt_delivery.md)에서 두 bridgeOS 배포본의 검증 함수와 응답 경로를 확인했다. 이 Mac의 진단 메타데이터는 23P3120을 가리킨다. 실제 반환 인증서의 지문은 미확인이다.

**CONFIRMED**  Codex가 로컬로 표시하는 호스트에서 일반 사용자로 실행했다. Darwin x86_64, 실기기 모델, 내장 디스플레이 및 T2 컨트롤러가 함께 나타났고 kern.hv_vmm_present는 0이었다. 가상화 플래그 하나만으로 물리 장비임을 판정하지 않았다.

| 항목 | 관측 또는 판단 | 상태 |
| --- | --- | --- |
| 제품 및 모델 식별자 | MacBook Pro · MacBookPro15,1 | CONFIRMED |
| CPU 및 아키텍처 | Intel Core i9-9880H 2.30 GHz · 8코어 · x86_64 | CONFIRMED |
| 내장 디스플레이와 그래픽 | 2880 × 1800 Retina · Intel UHD Graphics 630 · Radeon Pro 560X | CONFIRMED |
| macOS | 15.7.4 · 24G517 | CONFIRMED |
| 시스템 펌웨어 | 2094.80.5.0.0 | CONFIRMED |
| iBridge 표기 | 23.16.13120.0.0,0 | CONFIRMED |
| 컨트롤러 | Apple T2 보안 칩 | CONFIRMED |
| 컨트롤러 펌웨어 항목 | 23P3120 및 24P6005 | CONFIRMED |
| 판매 모델 | MacBook Pro 15형 2019년 | INFERRED |
| 칩 코드명 | T8012 | INFERRED |
| 실행 중인 bridgeOS | 한 버전으로 특정 불가 | UNKNOWN |

## 모델과 빌드 해석

Apple 모델 목록에서 MacBookPro15,1은 2018년과 2019년 15형에 모두 쓰인다. 2.3 GHz 8코어 i9와 Radeon Pro 560X, 내장 화면 사양을 함께 대조하면 2019년형과 일치한다. T8012는 공개 자료상 T2에 대응하는 명칭이며 이 장비의 인증서에서 읽은 CHIP 값은 없다.

SPiBridgeDataType은 JSON, 일반 출력 및 간략 출력에서 모두 두 빌드를 표시했다. 제3자 빌드 목록은 각각 bridgeOS 10.3 및 11.0으로 분류한다(**INFERRED**). 항목 순서, iBridge 숫자 또는 더 큰 버전 번호만으로 활성 빌드나 물리 칩 수를 단정할 수 없다. 펌웨어는 다운로드하지 않았다.

## 관측 범위

uname, sw_vers, sysctl의 모델·CPU·가상화 항목 및 system_profiler의 하드웨어·그래픽·컨트롤러 항목을 읽었다. 일련번호, UUID, 계정 및 네트워크 주소는 기록하지 않았다. 시스템 설정과 보안 상태는 변경하지 않았다.


[비교 화면](../index.html) · [전체 목차](../README.md)

## 근거

- [Apple · MacBook Pro 모델 식별하기](https://support.apple.com/ko-kr/108052) — 2018년 및 2019년의 모델 식별자 중복
- [Apple · MacBook Pro 15형 2019 제품 사양](https://support.apple.com/ko-kr/111941) — CPU·내장 디스플레이·그래픽 사양 교차 확인
- [Apple · Apple T2 보안 칩이 탑재된 Mac](https://support.apple.com/ko-kr/103265) — 대상 모델과 시스템 정보 확인 기준
- [The Apple Wiki · T2](https://theapplewiki.com/wiki/T2) — 보조 자료 · T2와 T8012 명칭 대응
- [IPSW Downloads · 23P3120](https://ipsw.me/download/iBridge2%2C3/23P3120/) — 공개 빌드 목록의 bridgeOS 10.3 대응만 참고. 이 Mac의 실행 버전 판단에는 미사용
- [IPSW Downloads · 24P6005](https://ipsw.me/install/iBridge2%2C3/24P6005/) — 공개 빌드 목록의 bridgeOS 11.0 대응만 참고. 이 Mac의 실행 버전 판단에는 미사용
