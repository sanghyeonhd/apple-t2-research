# dumps/ — 성공 증거 원문 (2026-12-27)

| 파일 | 언제·무엇 |
|---|---|
| `success_dump_1750.txt` | 성공 직후 macOS 수집 덤프: sw_vers / SPiBridge / nvram -p / bless / diskutil / ioreg EFI vars / activation log |
| `success_verify_20261227_180046.txt` | `verify_success_conditions.sh` (18:00) 출력 — Boot0080 decode, 정책, snapshot sealed, SIP/AMFI, 모바일activationd |
| `success_deep_20261227_180438.txt` | `verify_success_deep.sh` (18:04) 출력 — kern.boottime 17:43:51, last reboot, Activation Lock Disabled, ART enabled, log |

주의: `success_dump_1750.txt` 은 `nvram -p` 에 **boot-args 없음** (성공 상태). 
(제출된 원문 그대로. 편집 없음)

참고: macOS `system_profiler SPHardwareDataType` 의 `Provisioning UDID: 449273BA-…` 는 T2 UDID
(`00008012-0001293234028026`)와 다른 표기 — 같은 기기의 별도 필드.
