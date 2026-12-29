"""Nested OID property encoder for mobileactivationd parser.
extnValue = OCTET STRING { SEQUENCE { SEQUENCE { IA5String <4-char key>, value } ... } }
"""
def _l(n):
    if n < 0x80: return bytes([n])
    b = n.to_bytes((n.bit_length()+7)//8,'big'); return bytes([0x80|len(b)])+b
def tlv(t,c): return bytes([t])+_l(len(c))+c
def _int(v):
    b = v.to_bytes(max(1,(v.bit_length()+7)//8),'big')
    if b[0] & 0x80: b = b'\x00'+b
    return tlv(0x02, b)
def build(entries):
    """entries: list of (key4, value, kind) where kind in {'int','octet','bool'}"""
    items=[]
    for k,v,kind in entries:
        if kind=='int': vt=_int(v)
        elif kind=='bool': vt=tlv(0x01, b'\xff' if v else b'\x00')
        else: vt=tlv(0x04, v.encode() if isinstance(v,str) else v)
        items.append(tlv(0x30, tlv(0x16, k.encode()) + vt))
    return tlv(0x04, tlv(0x30, b''.join(items)))
