# Tahoe 설치 후 15.7.4 로 되돌린 방법 — 상세 (실제 성공한 순서)

상황: Tahoe 를 새 볼륨에 설치 → 부팅이 복구모드로 → 비프음 없음.
전제: 이번엔 bridgeOS 가 그대로(11.0.1 24P6010) · 패치 유지 · data_ark Activated (DFU SSH 로 확인).
        ⇒ **부팅 항목만 Tahoe 로 바뀐 것** → 성공 덤프 값으로 되돌리면 된다.

원본 절차 문서: `TAHOE_ATTEMPT_AND_RECOVERY.md` · 성공 덤프: `dumps/success_dump_1750.txt` · Boot0080 hex: `files/boot0080_284B_success_current.hex`

---

## 0. 호스트 준비 / DFU SSH 붙기
```bash
# (호스트) DFU 0x1227 확인
system_profiler SPUSBDataType | grep -c 0x1227
cd /Users/deniallee/Desktop/apple-t2-research/checkm9
GASTER_TIMEOUT=900 .venv/bin/python -u ../gaster-build/run_gaster.py \
  ../bin/palera1n-macos-x86_64 -r ../t2-analysis/ramdisk/ramdisk_patched.dmg -f -v
# iproxy 2222 44 &  (필요시) · expect: T2CMD='...' /usr/bin/expect -f /tmp/t2ssh.exp
```
( tmp_archive/t2ssh.exp · tmp_archive/snapupload.exp 사용 가능 )

## 1. 먼저 상태 확인 (되돌릴 필요가 있는지)
```sh
cat /System/Library/CoreServices/SystemVersion.plist | grep -A1 ProductVersion   # 11.0.1 / 24P6010 ?
xxd -p -s 30676 -l 8 /usr/libexec/mobileactivationd    # 20008052c0035fd6  ← 패치 살아있음
launchctl print-disabled system | grep -i act          # enabled ?
```
data_ark 가 Activated 인지도 확인 (hex → plistlib).
**여기서 bridgeOS 버전이 24P6010 이 아니거나 패치 바이트가 ff43… 이면 이 문서 경로가 아니다** (새 버전 offset 재분석 필요).

## 2. 바뀐 것 → 성공 값으로 되돌리기 (3개)

### 2-1. Boot0080 (284B)
```sh
# host: hex → nvram %xx 명령문 (성공 hex 파일)
python3 - <<'PY'
b=bytes.fromhex(open('files/boot0080_284B_success_current.hex').read().strip())
open('/tmp/b0080.cmd','w').write('nvram -m Boot0080='+''.join('%%%02x'%x for x in b)+'; echo W=$?')
PY
T2CMD=$(cat /tmp/b0080.cmd) /usr/bin/expect -f /tmp/t2ssh.exp      # W=0
```
확인: `ioreg -l -w0 | grep -o 'Boot0080"[^}]*}'` → DataSize 284.

### 2-2. efi-boot-device — 성공 덤프 값 그대로 (446B, **끝 %00 포함**)
성공 `nvram -p` 한 줄에서 값 추출 (탭 뒤 전체; `%00` 로 끝남). **443B(%00 제거)은 실패, 446B 가 성공.**
값에 `'`·`)` 는 없으니 그대로 따옴표 가능하지만, 아래 hex→xxd 방식이 안전:
```sh
python3 - <<'PY'
lines=open('dumps/success_dump_1750.txt').read().splitlines()
dev=[l for l in lines if l.startswith('efi-boot-device\t')][0].split('\t',1)[1]  # 끝 %00 포함
h=dev.encode().hex()
cmds=[': > /tmp/ebd.hex']+["printf '%s' '"+h[i:i+300]+"' >> /tmp/ebd.hex" for i in range(0,len(h),300)]
cmds+=['xxd -r -p /tmp/ebd.hex > /tmp/ebd.txt; wc -c /tmp/ebd.txt',      # 446
       'nvram -m efi-boot-device="$(cat /tmp/ebd.txt)"; echo D1=$?',      # D1=0
       'sync; reboot']
open('/tmp/snapupload_cmds.txt','w').write('\n'.join(cmds)+'\n')
PY
/usr/bin/expect -f /tmp/snapupload.exp      # 한 줄씩 실행하는 루프 expect
```
확인: `nvram -m -x efi-boot-device | grep -c 503E75A5` → 1 (13A0423D 도).

### 2-3. efi-boot-device-data (622B) — 셸 인용 주의
성공 덤프의 `efi-boot-device-data\t` 값. 이 값에는 **`'` 와 `)` 가 들어 있어** `nvram -m efi-boot-device-data='…'` 로 보내면
`sh: syntax error: unexpected ')'` 가 난다.
→ **hex→xxd→파일→`"$(cat …)"`** 로 우회:
```sh
python3 - <<'PY'
 lines=open('dumps/success_dump_1750.txt').read().splitlines()
 data=[l for l in lines if l.startswith('efi-boot-device-data\t')][0].split('\t',1)[1]  # 622자
 h=data.encode().hex()
 cmds=[': > /tmp/ebdd.hex']+["printf '%s' '"+h[i:i+300]+"' >> /tmp/ebdd.hex" for i in range(0,len(h),300)]
 cmds+=['xxd -r -p /tmp/ebdd.hex > /tmp/ebdd.txt; wc -c /tmp/ebdd.txt',   # 622
        'nvram -m efi-boot-device-data="$(cat /tmp/ebdd.txt)"; echo D2=$?', # D2=0
        'sync; reboot']
 open('/tmp/snapupload_cmds.txt','w').write('\n'.join(cmds)+'\n')
PY
/usr/bin/expect -f /tmp/snapupload.exp
```

### 2-4. (확인) 나머지는 성공 상태 그대로
`BootOrder 8000` · `StartupManagerPolicy %03` · `StartupManagerManagedPolicy %00` · `AppleSecureBootPolicy %01` · data_ark Activated · enabled.
`boot-args` = amfi 3종 (bridgeOS store; macOS `nvram -p` 에는 안 보임).

## 3. reboot → 몇 번의 부팅 후 **비프음** → 바로 **Option(⌥)** → 시동디스크 → **Macintosh HD (15.7.4)**
부팅 중 "시동 디스크" 목록이 뜨면 15.7.4(Macintosh HD) 선택해도 됨. (Tahoe 는 고르지 않기)

성공 후 확인: `system_profiler SPiBridgeDataType | grep -i firmware` → 24P6010.
