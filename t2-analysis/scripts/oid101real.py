# Build OID 10.1 in the real Apple UCRT encoding:
# SET of [priv high-tag = ASCII(name)] { SEQUENCE { IA5String name, value } }
def der_len(n):
    if n < 0x80: return bytes([n])
    b = n.to_bytes((n.bit_length()+7)//8, 'big')
    return bytes([0x80 | len(b)]) + b

def tlv(tag, content):
    return tag + der_len(len(content)) + content

def high_priv_tag(name):
    num = int.from_bytes(name.encode('ascii'), 'big')
    # high-tag-number form: 0xbf + base128 of num (top bytes first, continue bit)
    out = bytearray([0xbf])
    parts=[]
    while num:
        parts.append(num & 0x7f); num >>= 7
    parts.reverse()
    for i,p in enumerate(parts):
        out.append(p | (0x80 if i < len(parts)-1 else 0))
    return bytes(out)

def entry(name, val, kind):
    nm = tlv(b'\x16', name.encode('ascii'))          # IA5String
    if kind == 'int':
        if isinstance(val, str): val = int(val, 16) if val.startswith('0x') else int(val)
        v = val.to_bytes((val.bit_length()+7)//8 or 1, 'big')
        if v[0] & 0x80: v = b'\x00' + v
        vv = tlv(b'\x02', v)                           # INTEGER
    else:
        vv = tlv(b'\x04', val.encode('ascii'))         # OCTET STRING
    seq = tlv(b'\x30', nm + vv)
    return high_priv_tag(name) + der_len(len(seq)) + seq

def build(items):
    out = b''
    for name, val, kind in items:
        out += entry(name, val, kind)
    return tlv(b'\x31', out)   # SET
