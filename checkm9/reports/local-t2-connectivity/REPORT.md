# 로컬 T2 연결성 실험 (읽기 전용)

- 시각: 2026-12-19 11:10 KST
- 호스트: MacBookPro15,1, macOS 15.7.4 (24G517), x86_64
- 커맨드: `checkm9 t2 local --timeout 15`, `checkm9 t2 status`, `checkm9 t2 pongo --timeout 2`, `checkm9 t2 pwn`
- 결과 파일: `local-probe.json`, `t2-status.json`, `t2-pongo.json`, `t2-pwn-refusal.txt`

## 확인 결과

| 항목 | 값 |
|---|---|
| iBridge/T2 | present: **Apple T2 보안 칩**, firmware 23P3120, boot UUID 8B764729-2648-497B-A205-2B212534E9A3 |
| 내부 USB | Apple T2 Controller, **05ac:8233**, T2Bus, location 0x80100000 |
| 호스트 내부 장치 | 7개 (T2Bus) |
| DFU 후보 (05ac:1227) | **0** |
| PongoOS 후보 (05ac:4141) | **0** |
| pyusb(libusb) 열람 | 1227 / 4141 / 8233 모두 0 — 내부 T2Bus는 libusb에 안 보임 |
| `checkm9 t2 status` | present false, pwned false |
| `checkm9 t2 pongo --timeout 2` | found false |
| `checkm9 t2 pwn` | "no Apple DFU device (05ac:1227) found" 로 거부 (exit 2, exploit 미실행) |

## 해석

- 이 Mac의 T2는 정상 부팅 상태에서 **T2Bus 내부의 Apple T2 Controller (05ac:8233)** 으로
  붙어 있다. 연결성 자체는 확인됐고, iBridge 정보(펌웨어 23P3120)도 읽힌다.
- 그것은 checkm8이 쓰는 **05ac:1227 DFU** 나 **05ac:4141 PongoOS** 가 아니다.
  정상 macOS 부팅 중에는 그 상태가 아니므로 `t2 pwn` 을 아무것도 하지 않고 거부했다.
  (checkm8 exploit 호출은 일어나지 않았다.)
- macOS 의 내부 T2Bus 장치는 libusb로는 열거되지 않아서(pyusb counts 0) libusb 기반
  checkm8 경로는 이 내부 T2를 직접 대상으로 삼을 수 없다. 외부 c-to-c 연결로 DFU 상태가된
  다른 MacBookPro가 있어야 05ac:1227 로 보인다.
- 이번 실험은 읽기 전용이다: 앱/기기를 변경하지 않았고, account·password도 조회/변경하지 않았다.

## 계정·패스워드 관련

checkm8-real (t8012-DTS) 과 이식본에서 계정 정보나 패스워드를 수정하는 코드를 찾지 못했다.
`tr4mpass` 의 password 언급은 램디스크 SSH 로그인용 자격증명(`ssh-password`)뿐이다.
따라서 "다른 맥북프로의 계정/패스워드를 이 컴퓨터와 동일하게 설정"하는 기능은 현재 코드에
없고, 이번에 수행하지 않았다.
