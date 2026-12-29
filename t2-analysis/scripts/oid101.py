"""OID 1.2.840.113635.100.10.1 (appleUniqueDeviceCertificateHardwareProperties) encoder.
Structure: OCTET STRING { SET { [PRIVATE fourcc] SEQUENCE { IA5String fourcc, INTEGER|OCTET STRING value } ... } }
"""
def _len(n):
    if n < 0x80: return bytes([n])
    b = n.to_bytes((n.bit_length()+7)//8, 'big')
    return bytes([0x80|len(b)]) + b

def tlv(tag, content): return bytes([tag]) + _len(len(content)) + content

def _tag_num_bytes(n):
    out = []
    while True:
        out.append(n & 0x7f); n >>= 7
        if n == 0: break
    out = out[::-1]
    return bytes([x|0x80 for x in out[:-1]] + [out[-1]])

def priv(fourcc):
    """PRIVATE constructed tag whose number == fourcc (ASCII as int)."""
    n = int.from_bytes(fourcc.encode(), 'big') if isinstance(fourcc,str) else fourcc
    return bytes([0xFF]) + _tag_num_bytes(n)  # 0xE0|0x1f

def entry(fourcc, value, kind='octet'):
    name = fourcc.encode() if isinstance(fourcc,str) else fourcc.to_bytes(4,'big')
    if kind == 'int':
        v = tlv(0x02, value.to_bytes(max(1,(value.bit_length()+7)//8),'big'))
    else:
        b = value.encode() if isinstance(value,str) else value
        v = tlv(0x04, b)
    seq = tlv(0x30, tlv(0x16, name) + v)   # IA5String + value
    return priv(fourcc) + _len(len(seq)) + seq

def build(entries):
    """entries: list of (fourcc_str, value, kind) -> extnValue bytes."""
    s = b''.join(entry(fc,val,k) for fc,val,k in entries)
    st = tlv(0x31, s)                       # SET
    return tlv(0x04, st)                     # OCTET STRING wrapper
