**checkm8의 원리와 공개 소스 조사 결과**

사용자가 이후 도구명을 checkra1n으로 확인했다. 새로 제공된 저장소 10개의 메타데이터와 설치본 대조 결과는 [후속 기술 비교](CHECKM8_TECHNICAL_COMPARISON.md)와 [저장소 목록](CHECKM8_OSS_INVENTORY.md)에 추가했다.

공개 보안 자료에서 checkm8 취약점의 원리와 공개 구현의 존재를 확인했다. 이 문서는 개념과 근거를 정리한다. 앞서 설명한 활성화 잠금 우회 목적에 사용할 공격 코드의 저장소 주소나 실행 절차를 제공하지 않았고, 코드 클론도 수행하지 않았다.

| 명칭 | 확인 결과 |
|---|---|
| checkm8 | 2019년 공개된 Apple Boot ROM 취약점 공격 구현이다. 당시 원 개발자가 소스를 공개했다는 보도를 확인했다. 공개 코드의 현재 저장소 상태와 라이선스는 이번 조사에서 검증하지 않았다. |
| checkra1n | checkm8를 활용하는 탈옥 도구이며 T2 관련 적용도 보도됐다. 기본 취약점 코드가 공개돼 있다는 사실만으로 도구 전체의 소스나 상용 제품의 구현이 공개됐다고 판단할 수 없다. |
| craken1n | 사용자가 checkra1n을 뜻한다고 확인했다. 별도 프로젝트로 취급하지 않는다. |
| Checkm8.info 6.0 | 로컬에 설치된 상용 소프트웨어다. 이름이 비슷하다는 이유로 원 취약점 개발자나 checkra1n과 같은 배포자라고 볼 근거는 없다. 현재 설치본의 출처와 구성에 관한 확인은 [기존 정적 분석](CHECKM8_6_STATIC_SECURITY.md)에 기록돼 있다. |

checkm8 코드가 공개됐다는 근거는 [2019년 SecurityWeek 보도](https://www.securityweek.com/unpatchable-ios-bootrom-exploit-allows-jailbreaking-many-iphones/)다. checkra1n의 T2 적용과 물리적 접근 조건은 [2020년 WIRED 보안 분석](https://www.wired.com/story/apple-t2-chip-unfixable-flaw-jailbreak-mac/)에서 확인했다. 해당 보도는 당시의 설명이며 오늘의 특정 펌웨어 호환성을 보증하지 않는다.

checkm8는 기기가 시동할 때 처음 실행하는 Boot ROM의 USB·DFU 처리에서 메모리 수명 관리 오류를 이용한다. 오류 유형은 use-after-free로, 이미 해제된 메모리를 계속 참조하는 상황을 말한다. 그 결과 초기 부팅 단계에서 공격자가 의도한 코드를 실행할 수 있다. [Kaspersky의 취약점 분류 설명](https://encyclopedia.kaspersky.com/glossary/use-after-free/)

Boot ROM은 칩에 제조 시 기록된 읽기 전용 코드다. 일반적인 소프트웨어 업데이트로 그 코드를 교체할 수 없다는 점이 이 취약점의 특징이다. 취약점의 존재와 실행 중 만들어진 변경의 지속 여부는 별도 문제이며, 원 개발자는 기본 공격의 효과가 메모리에 있고 해당 칩이 재부팅되면 사라진다고 설명했다. [원 개발자 인터뷰](https://arstechnica.com/information-technology/2019/09/developer-of-checkm8-explains-why-idevice-jailbreak-exploit-is-a-game-changer/)

T2 Mac에서는 T2의 Boot ROM이 iBoot를 검증하고, 이어 T2의 커널과 Intel 프로세서 쪽 UEFI 펌웨어를 검증하는 신뢰 체인이 형성된다. 따라서 T2의 초기 시동 코드에 생긴 취약점은 보안 경계에 영향을 준다. 이 사실만으로 저장된 사용자 데이터가 복호화되거나, Apple 계정이 복구되거나, 원격 화면 제어가 활성화됐다고 판단할 수는 없다. [Apple의 Intel Mac 시동 설명](https://support.apple.com/ko-kr/guide/security/sec5d0fab7c6/web)

A2141에서 실제로 확인한 결과는 [DFU 초기화와 bridgeOS 복원 성공](evidence/DFU_RESTORE_20261219.json)이다. 최신 펌웨어 복원 성공 여부와 Boot ROM 취약점의 존재 여부, 활성화 잠금 상태는 각각 검증해야 한다. Apple은 T2 Mac의 활성화 상태를 확인하고, 기기를 지워도 활성화 잠금이 유지된다고 설명한다. 따라서 공개 코드의 존재만으로 이 기기의 잠금 해제나 구버전 설치 가능성을 확정할 수 없다. [Apple의 활성화 잠금 보안 설명](https://support.apple.com/ko-kr/guide/security/sec0f8dfd030/web)

이번 작업에서는 공개 문서와 기존 로컬 결과만 읽었다. 저장소 다운로드, 의존성 설치, 공격 프로그램 실행, 추가 기기 초기화는 수행하지 않았다.
