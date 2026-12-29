#!/bin/bash
# 내장 Macintosh HD2 | MacBookPro16,1 전용. macOS 내장 명령만 사용한다.
# 기본 출력은 로그인 계정의 다운로드 폴더에 새 TXT 한 개. --stdout은 화면 전용.
# 원래 extract_tahoe_vm_info.sh의 00~35번에 대응한다. 펌웨어 변수나 디스크 설정을 쓰지 않는다.
set -u
set -o pipefail
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
export LC_ALL=C
unset BASH_ENV ENV
# 외부에서 가져온 파일이나 대상 볼륨의 프로그램을 실행하지 않는다.
umask 077
unset CDPATH
expected_partition='B25D52AD-AFF9-4684-95E7-6FA06EFD9C96'
expected_container='C8E6BFDD-7B18-4F21-9E48-17595A12E73E'
expected_group='1BF7E8AE-6C6B-45E0-AB01-FD12D04E0136'
expected_system='818917AA-A111-469F-BBC2-0B21F2ECA65F'
expected_preboot='BAD3D8D2-1202-47F0-B7A2-C934046E65F3'
reference_snap='05735E15-694A-4C25-B56D-05AAAF1B4FDC'
reference_host='13A0423D-5B2C-459D-9D97-8523E8987593'
source_group='1A097231-3ECF-4F97-8A15-47C9F38D1407'
expected_recovery='43567819-4E47-40EA-8437-C48161D1DD4B'
die() { printf '검사 중단  %s\n' "$*" >&2; exit 2; }
plist_key() { /usr/bin/plutil -extract "$2" raw - 2>/dev/null <<<"$1"; }
disk_info() { /usr/sbin/diskutil info -plist "$1" 2>/dev/null; }
info_key() { local x; x=$(disk_info "$1") || return 1; plist_key "$x" "$2"; }
sha256_file() { [ -f "$1" ] && [ ! -L "$1" ] && /sbin/sha256 -q "$1" 2>/dev/null; }
file_key() { /usr/bin/plutil -extract "$2" raw "$1" 2>/dev/null; }
value() { printf '%s' "${1:-미확인}"; }
match_text() {
  if [ -z "$1" ] || [ -z "$2" ]; then printf '미확인'
  elif [ "$1" = "$2" ]; then printf '일치'
  else printf '불일치'; fi
}
case "${1:-}" in ''|--stdout) ;; *) die '지원 옵션은 --stdout뿐입니다.' ;; esac
[ "$#" -le 1 ] || die '추가 인수는 받지 않습니다.'
[ "$EUID" -ne 0 ] || die '관리자 권한 없이 일반 계정에서 실행하세요.'
[ "$(uname -s)" = Darwin ] || die 'macOS가 필요합니다.'
model=$(/usr/sbin/sysctl -n hw.model 2>/dev/null)
[ "$model" = 'MacBookPro16,1' ] || die '이 파일은 원래 MacBookPro16,1 한 대에 맞춘 검사입니다.'
guest=$(/usr/sbin/sysctl -n kern.hv_vmm_present 2>/dev/null)
[ "$guest" = 0 ] || die '이 검사는 가상 환경이 감지되거나 실행 환경을 확인할 수 없으면 중단합니다.'
os=$(/usr/bin/sw_vers -productVersion) || die '실행 OS 조회 실패'
build=$(/usr/bin/sw_vers -buildVersion)
root=$(disk_info /) || die '루트 볼륨 식별 실패'
active_name=$(plist_key "$root" VolumeName)
active_group=$(plist_key "$root" APFSVolumeGroupID)
rootdev=$(plist_key "$root" DeviceIdentifier)
rootcont=$(plist_key "$root" APFSContainerReference)
active_snap=$(plist_key "$root" APFSSnapshotUUID)
# 장치 번호나 볼륨 이름으로 추측하지 않는다. 물리 파티션→컨테이너→그룹→역할 순으로 확인한다.
partition=$(disk_info "$expected_partition") || die '내장 512GB의 원래 GPT 파티션을 찾지 못했습니다.'
partdev=$(plist_key "$partition" DeviceIdentifier)
parent=$(plist_key "$partition" ParentWholeDisk)
cont=$(plist_key "$partition" APFSContainerReference)
[[ "$cont" =~ ^disk[0-9]+$ && "$parent" =~ ^disk[0-9]+$ && "$partdev" =~ ^disk[0-9]+s[0-9]+$ ]] || die '장치 번호 식별 실패'
physical=$(disk_info "$parent") || die '물리 디스크 조회 실패'
[ "$(plist_key "$physical" VirtualOrPhysical)" = Physical ] && [ "$(plist_key "$physical" Internal)" = true ] &&
[ "$(plist_key "$physical" SolidState)" = true ] && [ "$(plist_key "$partition" DiskUUID)" = "$expected_partition" ] &&
[ "$(plist_key "$partition" Size)" = 512000000000 ] || die '내장 SSD 또는 512GB 파티션 조건이 다릅니다.'
apfs=$(/usr/sbin/diskutil apfs list -plist "$cont") || die 'APFS 컨테이너 조회 실패'
ck() { plist_key "$apfs" "Containers.0.$1"; }
[ "$(ck APFSContainerUUID)" = "$expected_container" ] && [ "$(ck PhysicalStores)" = 1 ] &&
[ "$(ck PhysicalStores.0.DeviceIdentifier)" = "$partdev" ] && [ "$(ck PhysicalStores.0.DiskUUID)" = "$expected_partition" ] &&
[ "$(ck CapacityCeiling)" = 512000000000 ] || die '물리 저장소와 APFS 컨테이너 연결이 다릅니다.'
group_list=$(/usr/sbin/diskutil apfs listVolumeGroups -plist "$cont") || die '볼륨 그룹 조회 실패'
[ "$(plist_key "$group_list" Containers.0.VolumeGroups)" = 1 ] &&
[ "$(plist_key "$group_list" Containers.0.VolumeGroups.0.APFSVolumeGroupUUID)" = "$expected_group" ] || die '이번 15인치 원본에서 복제한 단일 그룹과 일치하지 않습니다.'
nvol=$(ck Volumes)
[[ "$nvol" =~ ^[0-9]+$ ]] || die '볼륨 수 미확인'
sysdev= datadev= pbdev= recdev= inventory=
for ((i=0;i<nvol;i++)); do
  prefix="Volumes.$i"
  role=$(ck "$prefix.Roles.0")
  dev=$(ck "$prefix.DeviceIdentifier")
  vid=$(ck "$prefix.APFSVolumeUUID")
  used=$(ck "$prefix.CapacityInUse")
  [[ "$dev" =~ ^disk[0-9]+s[0-9]+$ ]] || die '볼륨 장치명 확인 실패'
  case "$role" in
    System) [ "$vid" = "$expected_system" ] && [ -z "$sysdev" ] || die '다른 System 볼륨 감지'; sysdev="$dev" ;;
    Data) [ "$vid" = "$expected_group" ] && [ -z "$datadev" ] || die '다른 Data 볼륨 감지'; datadev="$dev" ;;
    Preboot) [ "$vid" = "$expected_preboot" ] && [ -z "$pbdev" ] || die 'Preboot가 다릅니다.'; pbdev="$dev" ;;
    Recovery) [ "$vid" = "$expected_recovery" ] && [ -z "$recdev" ] || die 'Recovery가 다릅니다.'; recdev="$dev" ;;
  esac
  line=$(printf '  %-10s %-10s %s  %13s B' "$dev" "${role:-기타}" "$vid" "$used")
  inventory="$inventory$line"$'\n'
done
[ -n "$sysdev" ] && [ -n "$datadev" ] && [ -n "$pbdev" ] && [ -n "$recdev" ] || die '필요한 APFS 역할을 찾지 못했습니다.'
sys=$(disk_info "$sysdev") || die 'System 조회 실패'
data=$(disk_info "$datadev") || die 'Data 조회 실패'
pb=$(disk_info "$pbdev") || die 'Preboot 조회 실패'
[ "$(plist_key "$sys" APFSVolumeGroupID)" = "$expected_group" ] &&
[ "$(plist_key "$data" APFSVolumeGroupID)" = "$expected_group" ] &&
[ "$(plist_key "$sys" BooterDeviceIdentifier)" = "$pbdev" ] || die 'System과 Data 및 Preboot의 소속이 다릅니다.'
mode=Preflight
if [ "$active_group" = "$expected_group" ]; then
  [ "$rootcont" = "$cont" ] && [ "$(plist_key "$root" BooterDeviceIdentifier)" = "$pbdev" ] &&
  [ "$(plist_key "$root" APFSPhysicalStores.0.APFSPhysicalStore)" = "$partdev" ] &&
  [ "$(info_key /System/Volumes/Data VolumeUUID)" = "$expected_group" ] || die '현재 물리 루트 볼륨 연결 관계를 검증하지 못했습니다.'
  [[ "$os" = 26.* ]] || die '지정한 그룹으로 시동했지만 실행 중인 OS가 Tahoe 26이 아닙니다.'
  mode=Native
  sysmp=/; datamp=/System/Volumes/Data; pbmp=/System/Volumes/Preboot
  title='실물 시동 후 검사  |  내장 512GB에서 Tahoe가 실행 중'
elif [ "$active_group" = "$reference_host" ] && [ "$rootcont" != "$cont" ] && [[ "$os" = 15.* ]]; then
  title='실물 시동 전 검사  |  Sequoia에서 내장 512GB의 Tahoe를 조회'
  sysmp=$(plist_key "$sys" MountPoint)
  datamp=$(plist_key "$data" MountPoint)
  pbmp=$(plist_key "$pb" MountPoint)
  # 대상이 마운트되지 않았을 때 빈 문자열을 / 로 취급하지 않는다.
  if [ -z "$sysmp" ] || [ "$sysmp" = / ] || [ "$(info_key "$sysmp" DeviceIdentifier)" != "$sysdev" ]; then sysmp=; fi
else
  die '지정한 원본 Sequoia 또는 복원한 Tahoe에서만 실행할 수 있습니다.'
fi
if [ -z "$datamp" ] || [ "$(info_key "$datamp" DeviceIdentifier)" != "$datadev" ]; then datamp=; fi
if [ -z "$pbmp" ] || [ "$(info_key "$pbmp" DeviceIdentifier)" != "$pbdev" ]; then pbmp=; fi
stamp=$(date '+%Y-%m-%d %H:%M:%S %Z')
# 보조 디렉터리는 이 실행에서 만든 빈 디렉터리만 rmdir한다.
tmp=; attached=0
release_view() {
  if [ "$attached" = 1 ]; then
    if ! /sbin/umount "$tmp" 2>/dev/null; then printf '임시 스냅샷 마운트 해제 실패  %s\n' "$tmp" >&2; return 1; fi
    attached=0
  fi
  if [ -n "$tmp" ]; then /bin/rmdir "$tmp" 2>/dev/null || return 1; tmp=; fi
}
ourpb=0
release_pb() {
  if [ "$ourpb" = 1 ]; then
    if [ "$(info_key "$pbdev" VolumeUUID)" = "$expected_preboot" ] &&
        [ "$(info_key "$pbdev" APFSContainerReference)" = "$cont" ] &&
        [ "$(info_key "$pbdev" MountPoint)" = "$pbmp" ] &&
        /usr/sbin/diskutil unmount "$pbdev" >/dev/null; then ourpb=0
    else printf '임시 Preboot 해제 상태 확인 필요  %s\n' "$pbdev" >&2; return 1; fi
  fi
}
trap 'release_view; release_pb' EXIT
trap 'exit 130' INT TERM HUP
if [ "$mode" = Preflight ] && [ -z "$pbmp" ] && [ -z "$(plist_key "$pb" MountPoint)" ]; then
  [ "$(info_key "$pbdev" VolumeUUID)" = "$expected_preboot" ] &&
  [ "$(info_key "$pbdev" APFSContainerReference)" = "$cont" ] || die 'Preboot 식별 실패'
  if /usr/sbin/diskutil mount readOnly nobrowse "$pbdev" >/dev/null 2>&1; then
    ourpb=1
    pbmp=$(info_key "$pbdev" MountPoint)
    [[ "$pbmp" = /Volumes/* ]] && [ "$(info_key "$pbmp" DeviceIdentifier)" = "$pbdev" ] &&
    [ "$(info_key "$pbmp" VolumeUUID)" = "$expected_preboot" ] && [ "$(info_key "$pbdev" WritableVolume)" = false ] ||
    die '읽기 전용 Preboot 확인 실패'
  fi
fi
blessinfo=; blesspath=미확인; blesssnap=미확인; blessed=
if [ -n "$sysmp" ] && [ -n "$pbmp" ] && blessinfo=$(/usr/sbin/bless --info "$sysmp" 2>/dev/null); then
  if [[ "$blessinfo" = *"/$expected_group/System/Library/CoreServices/boot.efi"* ]]; then blesspath=일치; else blesspath='대상 경로 미확인'; fi
  blessed=$(printf '%s\n' "$blessinfo" | /usr/bin/awk -F '"' '/^The blessed APFS snapshot for this volume is / {print $2}')
fi
# 실제로 부팅한 경우 루트 스냅샷을 사용한다. 설치 후 RootTo가 false여도 현재 루트가 우선이다.
snaplist=$(/usr/sbin/diskutil apfs listSnapshots -plist "$sysdev" 2>/dev/null) || snaplist=
ns=$(plist_key "$snaplist" Snapshots)
[[ "$ns" =~ ^[0-9]+$ ]] || ns=0
chosen= snapname= xid= rootto= selected= count=0
for ((i=0;i<ns;i++)); do
  id=$(plist_key "$snaplist" "Snapshots.$i.SnapshotUUID")
  rt=$(plist_key "$snaplist" "Snapshots.$i.RootTo")
  if [ "$rt" = true ]; then selected="$id"; fi
  if { [ "$mode" = Native ] && [ -n "$active_snap" ] && [ "$id" = "$active_snap" ]; } ||
     { [ "$mode" = Preflight ] && [ -n "$id" ] && [ "$id" = "$blessed" ]; }; then
    chosen=$id; rootto=$rt; count=$((count+1))
    snapname=$(plist_key "$snaplist" "Snapshots.$i.SnapshotName")
    xid=$(plist_key "$snaplist" "Snapshots.$i.SnapshotXID")
  fi
done
if [ "$count" -ne 1 ]; then chosen=; snapname=; xid=; rootto=; fi
if [ -n "$chosen" ] && [ -n "$blessed" ]; then blesssnap=$(match_text "$chosen" "$blessed"); fi
view=; seal=미확인; viewnote='스냅샷을 읽을 수 없어 파일 비교 생략'; mline=
if [ "$mode" = Native ]; then
  view=/
  mline=$(/sbin/mount | /usr/bin/awk '$2=="on" && $3=="/" {print}')
  viewnote='실제로 실행 중인 루트 파일시스템'
elif [ -n "$sysmp" ] && [ -n "$chosen" ] && [[ "$snapname" =~ ^com\.apple\.os\.update-[0-9a-fA-F]+$ ]]; then
  tmp=$(/usr/bin/mktemp -d /private/tmp/TahoePhysicalRead.XXXXXXXX) || die '임시 디렉터리 생성 실패'
  if [ "$(info_key "$sysmp" VolumeUUID)" = "$expected_system" ] &&
     /sbin/mount_apfs -o rdonly,nobrowse,noexec,nosuid,nodev -s "$snapname" "$sysmp" "$tmp" 2>/dev/null; then
    attached=1
    mline=$(/sbin/mount | /usr/bin/awk -v dir="$tmp" '$2=="on" && $3==dir {print}')
    if [[ "$mline" = "$snapname@/dev/$sysdev on $tmp "* && "$mline" = *read-only* ]]; then
      view="$tmp"; viewnote='지정된 스냅샷만 읽기 전용으로 열어 대조 후 해제'
    fi
  fi
fi
if [ -n "$view" ] && [ -n "$mline" ]; then
  if [[ "$mline" = *", sealed,"* ]]; then seal=sealed; else seal='sealed 표시 없음'; fi
fi
qemufile=미확인
qemustate='Tahoe 실행 전'
version= osbuild= sysboot= syskc= corecheck=미확인 agent=미확인
if [ -n "$view" ]; then
  sv="${view%/}/System/Library/CoreServices"
  version=$(file_key "$sv/SystemVersion.plist" ProductVersion)
  osbuild=$(file_key "$sv/SystemVersion.plist" ProductBuildVersion)
  sysboot=$(sha256_file "$sv/boot.efi")
  syskc=$(sha256_file "${view%/}/System/Library/KernelCollections/BootKernelExtensions.kc")
  if [ -f "$sv/Finder.app/Contents/MacOS/Finder" ] && [ -f "$sv/Setup Assistant.app/Contents/MacOS/Setup Assistant" ]; then corecheck='Finder, 설정 지원 실행 파일 확인'; fi
  if [ -f "${view%/}/usr/libexec/AppleQEMUGuestAgent" ] &&
     [ "$(file_key "${view%/}/System/Library/LaunchDaemons/com.apple.AppleQEMUGuestAgent.plist" Label)" = 'com.apple.AppleQEMUGuestAgent' ]; then qemufile='시스템 파일과 서비스 정의 확인'; fi
  if [ -f "${view%/}/usr/libexec/mobileactivationd" ]; then agent='파일 있음'; fi
fi
release_view || die '임시 마운트 정리 미완료'
rel="$expected_group/System/Library/CoreServices"
hint= label= pbboot= pbkc= pbver= pbbuild= efi_bytes= efi_md5= arch= support=미확인
if [ -n "$pbmp" ]; then
  cs="$pbmp/$rel"
  if [ -d "$cs" ] && [ "$(cd "$cs" && pwd -P)" = "$cs" ] &&
     [ "$(stat -f %d "$cs")" = "$(stat -f %d "$pbmp")" ]; then
    if [ -f "$cs/.root_uuid" ] && [ ! -L "$cs/.root_uuid" ]; then
      hint=$(head -c 38 "$cs/.root_uuid" 2>/dev/null)
      [[ "$hint" =~ ^[A-Fa-f0-9-]{36}$ ]] || hint=
    fi
    if [ -f "$cs/.disk_label.contentDetails" ] && [ ! -L "$cs/.disk_label.contentDetails" ]; then
      label=$(head -c 64 "$cs/.disk_label.contentDetails" | tr -d '[:cntrl:]')
    fi
    pbver=$(file_key "$cs/SystemVersion.plist" ProductVersion)
    pbbuild=$(file_key "$cs/SystemVersion.plist" ProductBuildVersion)
    pbboot=$(sha256_file "$cs/boot.efi")
    pbkc=$(sha256_file "$pbmp/$expected_group/boot/System/Library/KernelCollections/BootKernelExtensions.kc")
    if [ -n "$pbboot" ]; then
      efi_bytes=$(stat -f %z "$cs/boot.efi")
      efi_md5=$(/sbin/md5 -q "$cs/boot.efi")
      if /usr/bin/file -b "$cs/boot.efi" | grep -q 'EFI application.*x86-64'; then arch='EFI x86-64'; fi
    fi
    if /usr/bin/plutil -extract SupportedModelProperties xml1 -o - "$cs/PlatformSupport.plist" 2>/dev/null | /usr/bin/grep -F "<string>$model</string>" >/dev/null; then support='모델 포함'; fi
  fi
fi
release_pb || die 'Preboot 임시 마운트 정리 미완료'
trap - EXIT INT TERM HUP
setup=미확인; hist=; lognote=미확인; netnote=미확인; installapp=미확인
if [ -n "$datamp" ]; then
  hist=$(file_key "$datamp/Library/Receipts/InstallHistory.plist" 0.displayName)
  if [ -f "$datamp/private/var/db/.AppleSetupDone" ]; then setup='완료 표식 있음'
  elif [ -x "$datamp/private/var/db" ] && [ -r "$datamp/private/var/db" ]; then setup='완료 표식 없음'; fi
  logpath="$datamp/private/var/log/install.log"
  if [ -r "$logpath" ] && [ -f "$logpath" ] && [ ! -L "$logpath" ]; then
    lognote=$(tail -60 "$logpath" | /usr/bin/awk '/Code=7507/{a++} /Code=1100/{b++} /Failed to get bridge device/{c++} END {printf "최근 60줄 중 7507 %d줄, 1100 %d줄, bridge device 조회 실패 %d줄",a,b,c}')
  fi
  if [ -r "$datamp/Applications" ]; then
    installapp='설치 앱 이름 미발견'
    for item in "$datamp"/Applications/Install\ macOS*.app; do [ ! -d "$item" ] || installapp='설치 앱 이름 발견'; done
  fi
  net="$datamp/Library/Preferences/SystemConfiguration/NetworkInterfaces.plist"
  if [ -r "$net" ]; then
    if /usr/bin/plutil -convert xml1 -o - "$net" 2>/dev/null | grep -F AppleVirtIONetwork >/dev/null; then netnote='가상 이더넷 기록 있음'; else netnote='가상 이더넷 기록 미확인'; fi
  fi
fi

# 아래 설정·서비스는 현재 시동한 macOS에서만 의미가 있다.
current_os=$(/usr/bin/sw_vers -productName)
t2=$(/usr/sbin/system_profiler SPiBridgeDataType 2>/dev/null | awk '/Firmware Version|펌웨어 버전/ {print $NF}')
sip=$(/usr/bin/csrutil status 2>/dev/null)
ar=$(/usr/bin/csrutil authenticated-root status 2>/dev/null)
boot_read=$(/usr/sbin/bless --getBoot 2>&1)
boot_code=$?
if [ "$boot_code" -eq 0 ]; then boot_diag='조회 완료'
elif [[ "$boot_read" = *"XML representation"* ]]; then boot_diag='EFI XML과 시동 정보 불일치 경고'
else boot_diag='현재 기본 시동 장치 확인 불가'; fi
unset boot_read
runtime='Tahoe의 실행 커널, 서비스, Wi-Fi 및 실제 루트 볼륨은 Tahoe 시동 후 확인'
choice='⌥ 메뉴 표시, T2 시동 검증, 초기 설정 및 로그인 성공 여부는 아직 미확인'
servicestate='Tahoe 실행 전'; wifinote='Tahoe 실행 전'
if [ "$mode" = Native ]; then
  runtime="현재 Tahoe 커널 $(/usr/bin/uname -r) · $(/usr/bin/uname -m) · 루트 장치 $rootdev"
  choice='지정한 내장 그룹이 현재 루트다. ⌥ 키 사용 여부와 다음 시동 결과는 판정하지 않는다.'
  servicestate=$(/bin/launchctl print system/com.apple.mobileactivationd 2>/dev/null | /usr/bin/awk '/^[ \t]*state = / && !got {sub(/^.*state = /,"");print;got=1}')
  servicestate="${servicestate:-조회 불가}"
  qemustate=$(/bin/launchctl print system/com.apple.AppleQEMUGuestAgent 2>/dev/null | /usr/bin/awk '/^[ \t]*state = / && !got {sub(/^.*state = /,"");print;got=1}')
  qemustate="${qemustate:-상태 조회 불가}"
  wifi=$(/usr/sbin/networksetup -listallhardwareports 2>/dev/null | awk '/^Hardware Port:/ {iswifi=($0 ~ /Wi-Fi|AirPort/)} /^Device:/ && iswifi && $2 ~ /^en[0-9]+$/ {print $2;iswifi=0}')
  if [[ "$wifi" =~ ^en[0-9]+$ ]]; then
    linkstate=$(/sbin/ifconfig "$wifi" 2>/dev/null | awk '/status:/{print $2}')
    wifinote="Wi-Fi $wifi · 링크 ${linkstate:-미확인} · 인터넷 접속은 시험하지 않음"
  else wifinote='Wi-Fi 포트 식별 불가. 시스템 설정에서 확인 필요'; fi
fi
bootmatch=$(match_text "$sysboot" "$pbboot")
kcmatch=$(match_text "$syskc" "$pbkc")
idmatch='현재 그룹과의 관계 미확인'
if [ -n "$hint" ]; then
  case "$hint" in
    "$source_group") idmatch='15인치 원본의 그룹과 일치. 이 복제본의 그룹과 다름. 실제 영향 미확인' ;;
    "$expected_group") idmatch='현재 시스템 그룹과 일치' ;;
    "$expected_system") idmatch='현재 시스템 볼륨과 일치' ;;
    "$chosen") idmatch='검사한 스냅샷과 일치' ;;
    *) idmatch='현재 그룹과 다른 값. 실제 영향 미확인' ;;
  esac
fi
volumename=$(plist_key "$sys" VolumeName)
labelmatch=$(match_text "$label" "$volumename")
vermatch=$(match_text "$osbuild" "$pbbuild")
flag=$(plist_key "$sys" Bootable)
verdict='점검 필요  일부 항목이 다르거나 읽을 수 없다. 아래 결과와 미확인 항목 참조.'
if [ "$seal" = sealed ] && [ "$flag" = true ] && [ "$bootmatch" = 일치 ] && [ "$kcmatch" = 일치 ] &&
   [ "$support" = "모델 포함" ] && [ "$arch" = "EFI x86-64" ] && [ "$vermatch" = 일치 ] && [ "$blesspath" = 일치 ] && [ "$blesssnap" = 일치 ] &&
   [ -n "$chosen" ] && [[ "$version" = 26.* ]] &&
   { [ "$mode" = Preflight ] || { [ "$osbuild" = "$build" ] && [ "$chosen" = "$active_snap" ]; }; }; then
  verdict='시동 경로와 봉인된 스냅샷을 확인했고 핵심 시동 파일 2개가 일치한다.'
fi
[ "$(info_key / APFSVolumeGroupID)" = "$active_group" ] &&
[ "$(info_key "$sysdev" VolumeUUID)" = "$expected_system" ] &&
[ "$(info_key "$partdev" DiskUUID)" = "$expected_partition" ] || die '도중에 대상 디스크가 바뀌었습니다.'
report() {
cat <<CHECK_REPORT
Macintosh HD2  |  내장 SSD, macOS Tahoe 물리 디스크 점검
$stamp    $model    Apple T2 펌웨어 $(value "$t2")
$title

$verdict
$choice
실행 OS   $active_name · $current_os $os ($build) · $rootdev
검사 OS   $(value "$volumename") · $(value "$version") ($(value "$osbuild")) · $partdev · 512GB
시동 메뉴용 레이블 $(value "$label") · 볼륨 이름과 $labelmatch · Bootable $(value "$flag") · 시동 스냅샷 $seal
Preboot의 .root_uuid  $idmatch
기본 시동 정보 조회   $boot_diag (종료 코드 $boot_code)

I. 실제 저장 장치와 APFS 구성
────────────────────────────────────────────────────────────
[00] 실행 환경   $runtime
     kern.hv_vmm_present = $guest · 현재 실행 환경에서 가상머신 감지 안 됨
[01] 내장 디스크 $parent · Physical · SSD · $(plist_key "$physical" BusProtocol)
[02] 파티션      $partdev · $expected_partition
     컨테이너    $cont · $expected_container
[03] System      $sysdev · $(plist_key "$sys" VolumeName) · $expected_system
[04] Preboot     $pbdev · $expected_preboot
[05] 그룹 폴더   $expected_group
     .root_uuid  $(value "$hint") · $idmatch
[06] 시동 파일   Preboot 볼륨 기준 경로
     /$rel/boot.efi
     PlatformSupport.plist에서 $model 확인 결과   $support
[07] bless 정보   그룹 경로 $blesspath · 검사한 스냅샷 $blesssnap
[08] 스냅샷 수 $(value "$ns") · 검사한 스냅샷 $(value "$chosen")
     XID $(value "$xid") · RootTo $(value "$rootto") · 초기 복원본과 $(match_text "$chosen" "$reference_snap")
     $(value "$snapname")
     사전 검사에서는 bless가 지정한 UUID로 판정한다. RootTo 하나로 판단하지 않는다.
     실제 시동 후에는 실행 중인 루트 스냅샷을 우선한다. 업데이트 후 UUID는 바뀔 수 있다.

II. 시동 전·후를 구분한 검사
────────────────────────────────────────────────────────────
[09] 현재 실행 OS의 보호 상태
     $(value "$sip")
     $(value "$ar")
[10] 이 검사 도구는 본체의 NVRAM 원문을 출력하거나 시동 변수를 변경하지 않는다. 29번 참조.
[11] Tahoe의 설치 이력 첫 항목   $(value "$hist")
     $lognote
     설치 이력은 복원 전 원본에서 복사된 기록을 포함할 수 있다.
     이 로그만으로 현재 물리 Mac의 T2 오류나 부팅 실패를 판정하지 않는다.
[12] SystemVersion   시스템 $(value "$version") ($(value "$osbuild"))
     Preboot $(value "$pbver") ($(value "$pbbuild")) · 빌드 $vermatch
[13] 실제 시스템의 Wi-Fi 포트   $wifinote
     Tahoe에 저장된 인터페이스 설정   $netnote
[14] APFS 볼륨별 장치, 역할, UUID, 사용량
${inventory}     여기서 VM은 APFS 가상 메모리용 볼륨이다.

[15] 시스템 구성 요소   $corecheck
     AppleQEMUGuestAgent   $qemufile · 실행 상태   $qemustate
     파일의 존재만으로 현재 실행 환경이 가상머신이라고 판단하지 않는다.
[16] System 그룹 UUID   $(plist_key "$sys" APFSVolumeGroupID)
[17] System이 참조하는 Preboot 장치   $(plist_key "$sys" BooterDeviceIdentifier)
     지정된 Preboot 마운트 확인   $(if [ -n "$pbmp" ]; then echo '확인'; else echo '미확인'; fi)
[18] APFS 물리 저장소 수 $(ck PhysicalStores) · 실제 장치 $(ck PhysicalStores.0.DeviceIdentifier)
[19] 기반 System의 Sealed 값   $(value "$(plist_key "$sys" Sealed)")
     검사한 스냅샷의 마운트 상태   $seal
     $viewnote
     기반 볼륨과 시동 스냅샷의 봉인 표시는 별개다.
[20] SHA-256 대조
     boot.efi                  $bootmatch
       시스템    $(value "$sysboot")
       Preboot   $(value "$pbboot")
     BootKernelExtensions.kc  $kcmatch
       시스템    $(value "$syskc")
       Preboot   $(value "$pbkc")
[21] 전체 $(ck CapacityCeiling) B · 공용 여유 $(ck CapacityFree) B
     System  $(value "$sysmp")
     Data    $(value "$datamp")
[22] 원래 Sequoia 그룹   $reference_host
     현재 실행 중인 그룹 $active_group
     과거 장치 번호를 재사용하지 않고 물리 저장소와 볼륨 그룹으로 구분했다.
[23] Tahoe FileVault   System $(value "$(plist_key "$sys" FileVault)") · Data $(value "$(plist_key "$data" FileVault)")
     내장 SSD의 하드웨어 보호와 FileVault 설정은 구분한다.
[24] mobileactivationd   $agent · Tahoe 서비스 상태 $servicestate
[25] 기기 활성화 성공 여부 미판정. 계정·기기 관련 로그 원문을 수집하지 않는다.
[26] 초기 설정   $setup · $installapp
     표식만으로 사용자 로그인 성공이나 설정 화면 표시를 단정하지 않는다.

III. 시동 결과와 대조할 값
────────────────────────────────────────────────────────────
[27] 디스크 관계   $partdev → $cont → $sysdev → $pbdev · 06번 경로 참조
[28] 판정   $verdict
[29] 현재 실행 OS   $active_name · $os ($build) · $rootdev
     실제 루트 스냅샷   $(value "$active_snap")
     기본 시동 장치 조회   $boot_diag (종료 코드 $boot_code)
     이 항목은 현재 실행 중인 OS 기준이다. 시동 설정을 바꾸지 않는다.
[30] 부트 파일   $(value "$arch") · $(value "$efi_bytes") B
     MD5 $(value "$efi_md5") (이전 보고서와의 식별 대조용)
[31] 전달용 식별자   Preboot $expected_preboot
     그룹 $expected_group · 펌웨어 설정 파일은 만들지 않는다.
[32] 15인치 원본 복제 기준 26.7.5 (25G450) · 이번 검사 빌드 $(value "$osbuild")
[33] Recovery 장치 $(value "$recdev") · 역할별 UUID는 14번 참조
[34] 데이터 볼륨   $datadev · $(plist_key "$data" VolumeUUID)
[35] 컨테이너 1개, 대상 그룹 1개, 이 컨테이너에서 확인한 볼륨 $nvol개
     $choice

직접 확인할 항목
  □ ⌥ 메뉴에서 Tahoe 후보와 Sequoia를 구분할 수 있는가
     Tahoe의 메뉴용 레이블은 $(value "$label"), 볼륨 이름은 $(value "$volumename")이다.
     Sequoia의 볼륨 이름은 Macintosh HD다. 구분이 안 되면 임의로 선택하지 않는다.
  □ 대상 이름을 확인해 선택했을 때 이 Mac에서 로그인하고 바탕화면이 열리는가
  □ 내장 키보드, 트랙패드, 화면, Wi-Fi가 정상 작동하는가

검사 방법
  HD2-Tahoe-Physical-Check-25G450.command를 일반 계정에서 연다.
  Sequoia에서 실행하면 Preflight, 이 내장 Tahoe에서 실행하면 Native로 구분한다.
  두 경우 모두 실행한 계정의 다운로드 폴더에 날짜와 시간이 붙은 새 TXT를 저장한다.
  기존 extract_tahoe_vm_info.sh의 00~35번을 이 내장 SSD에 맞게 재구성했다.
  가상 디스크 번호와 VM 펌웨어 값 대신 물리 파티션과 APFS 그룹 UUID를 대조했다.
  Tahoe로 직접 시동한 뒤에는 Sequoia 쪽 다운로드 폴더에서 이 검사 파일을 열 수 있다.
  이전 복원본용 Macintosh-Tahoe-Physical-Check.command는 이 복제본에 사용하지 않는다.
  사전 검사에서 필요한 경우 Preboot와 스냅샷을 읽기 전용으로 연결하고 직접 연결한 항목만 해제한다.
  시동 후 검사에서는 이미 연결된 루트와 Preboot를 읽는다. 실행 중인 OS의 설정은 바꾸지 않는다.
  이 점검은 설치, 펌웨어 변경, 시동 설정 변경, 재시동 및 종료를 실행하지 않는다.
CHECK_REPORT
}
if [ "${1:-}" = '--stdout' ]; then report; exit $?; fi
dest="$HOME/Downloads"
if [ ! -d "$dest" ] || [ ! -w "$dest" ]; then
  report
  die '현재 로그인한 계정의 다운로드 폴더에 쓸 수 없어 화면에만 표시했습니다.'
fi
out="$dest/Macintosh-HD2-Tahoe-Physical-$mode-$(date '+%Y%m%d-%H%M%S')-$$.txt"
[ ! -e "$out" ] && [ ! -L "$out" ] || die '동일한 이름의 결과가 존재합니다.'
( set -C; report > "$out" ) || die 'TXT 저장 실패'
printf '%s\n%s\n%s\n결과 파일  %s\n' "$title" "$verdict" "$choice" "$out"

