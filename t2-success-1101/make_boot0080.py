#!/usr/bin/env python3
"""성공기 Boot0080(284B) hex 템플릿에서 UUID 들을 대상 기기의 현재 Preboot 값으로 치환.

usage:
  python3 make_boot0080.py --preboot-uuid <IOMedia UUID> --path-uuid <Preboot 경로 UUID>

  --preboot-uuid : efi-boot-device 의 IOMatch IOMedia UUID   (예 503E75A5-27AF-4B00-A774-655278EBD743)
  --path-uuid    : efi-boot-device 의 Path 앞 UUID            (예 13A0423D-5B2C-459D-9D97-8523E8987593)
옵션: --template <path> (default: files/boot0080_284B_template_old.hex)

출력: 완성된 284B hex + `nvram -m Boot0080=%01...` cmd 한 줄 (별도 파일로 저장).
"""
import argparse, uuid, pathlib

OLD_IO  = '078FD16F-3160-4F66-8C78-18DE3009F83E'
OLD_PATH= 'BD729B74-63C1-4627-A9D6-B46FBF522942'

def guid_le(s):  # EFI mixed-endian GUID 바이트
    u=uuid.UUID(s); b=u.bytes_le; return b

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--preboot-uuid', required=True)
    ap.add_argument('--path-uuid', required=True)
    ap.add_argument('--template', default='files/boot0080_284B_template_old.hex')
    ap.add_argument('-o', '--out', default='files/boot0080_284B_new.hex')
    a=ap.parse_args()
    h=pathlib.Path(a.template).read_text().strip()
    b=bytes.fromhex(h)
    assert len(b)==284, len(b)
    old=guid_le(OLD_IO); new=guid_le(a.preboot_uuid)
    assert b.count(old)==1
    b=b.replace(old,new)
    o='BD729B74-63C1-4627-A9D6-B46FBF522942'.encode('utf-16le'); n=a.path_uuid.encode('utf-16le')
    assert len(o)==len(n) and b.count(o)==1
    b=b.replace(o,n)
    pathlib.Path(a.out).write_text(b.hex()+'\n')
    cmd='nvram -m Boot0080=' + ''.join('%%%02x'%x for x in b)
    pathlib.Path(a.out+'.cmd').write_text(cmd+'\n')
    print('wrote',a.out,len(b),'bytes'); print('cmd line ->',a.out+'.cmd'); print(cmd[:120]+'...')

if __name__=='__main__': main()
