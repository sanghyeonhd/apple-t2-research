# T2 checkm8 다음 시도 우선순위 (Monte-Carlo, 2026-12-19)

모델: `simulate_t2_priority.py` / 결과 `simulation-result.txt`
- 단위 = DFU 세션 1회. 10분 정도의 시도 예산.
- 시도당 PWND 확률 p ~ Beta(α,β).
  - 이미 시도한 방법: Jeffreys Beta(0.5,0.5) + "최종 게이트 직전까지 간 시도 수" 중 PWND 0회.
  - 미시도: 판단 prior (palera1n Beta(2,3), svc64 원조 Beta(1.5,4)).
- n = 한 세션에서 실제 가능한 시도 수 (로그 기반).
- P(세션 내 성공) = E[1-(1-p)^n], 200k 샘플.

## 순위 (시뮬레이션 평균 P)

| 순위 | 방법 | n | P(세션) | 5–95% | 근거 |
|---|---|---|---|---|---|
| 1 | Achilles -s 반복 | 30 | 42.0% | 0.4–97.7% | 0 PWND / 15 Exploit succeeded (33 attempts, 21분) |
| 2 | palera1n 2.4 `-l -p -k Pongo.bin` | 1 | 40.0% | 9.8–75.1% | 미시도, HoolockLinux T2 가이드가 T2 PongoOS 부팅에 이 방법 사용 |
| 3 | svc64 원조 T2 payload (disable_wxn) | 1 | 27.3% | 4.0–60.5% | 미시도, 원조 T2 설정(콜백 +0x2000000) |
| 4 | gaster good commit (7ffffff236) | 10 | 22.3% | 0.1–71.5% | 0 PWND / 13 attempts |
| 5 | gaster t2fix (PATCH loop) | 117 | 22.2% | 0.1–71.3% | 0 PWND / 179 PATCH |
| 6 | checkra1n 0.12.4 | 50 | 18.3% | 0.1–61.5% | 0 PWND / 100 Checkmate |
| 7 | gaster main (unfixed) | 1 | 12.5% | 0.1–44.2% | PATCH 후 #53 hang |
| — | ipwndfu8012 async | — | 순위 제외 | — | cancel 게이트 0/5, payload 미도달 |
| — | checkra1n 0.11.0 | — | 순위 제외 | — | SIGSEGV 2/2 |

## 해석
- 상위권 Achilles(반복) / palera1n 은 모델상 사실상 동률이나, 구간이 매우 넓다 (시도 수가 적어 불확실).
- Achilles 는 "Exploit succeeded" 15회에도 PWND 0 → 시도당 p 추정 3.1% 로 매우 작다.
  반복 횟수 30회/세션을 넣어 겨우 1위.
- palera1n 은 한 번도 안 해본 것이고, T2 에서 PongoOS 부팅에 성공했다는 문헌 근거가
  있어 **가장 먼저 실행할 가치가 있는 새 정보**.
- svc64 원조 T2 config 는 구조적으로 다른 유일한 미시도 후보.

## 권장 실행 순서 (세션 1=1회 DFU)
1. **palera1n 2.4** `-l -p -k Pongo.bin` (미시도·문헌근거)
2. 실패하면 같은 세션에서 **Achilles -s 반복** (규모의 확률; 30 attempts)
3. **svc64 원조 T2 payload** 변형 (미시도, 구조적 차이)
4. gaster t2fix 또는 good commit
5. checkra1n 0.12.4
6. 나머지

## 사용자 정보 "어제 Finder DFU 복구" 의 영향
- 복구 후에도 SRTG 은 iBoot-3401.0.0.1.16 그대로 (부트롬은 바뀌지 않음).
  → 확률 모델의 입력(부트롬 버전/offset)은 변하지 않음. 상태만 clean.
- 가중 없음.

## 2026-12-19 20:25 갱신 — palera1n 성공
`palera1n 2.4 -l -p -k Pongo.bin` 로 **PongoOS 2.6.3-bb492b00 (05ac:4141)** 도달 성공.
이전 시도에서 유일하게 미시도였던 경로. o케스트레이터 ladder 첫 스텝.
