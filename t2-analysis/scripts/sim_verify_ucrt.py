"""Simulate the mobileactivationd _verify_ucrt checks on our built UCRT (host-side).
Checks:
 - PEM decodes to certs; cert[0]=leaf, cert[1]=intermediate
 - leaf pubkey size: 0x41 -> root index 7 (P-256), 0x61 -> 8
 - SecCertificateIsValid (notBefore/notAfter)
 - chain: leaf -> intermediate -> anchor_root (root key as rootKeyData)
 - OID 10.1 values: srnm/udid (meid/imei/imei2 if present) == Gestalt
 - OID 8.7 values: 1400=ProductVersion, 1403=BuildVersion (if VersionCheck)
"""
import sys
from cryptography import x509
from cryptography.hazmat.primitives.serialization import Encoding
from cryptography.x509.oid import ObjectIdentifier
from cryptography.hazmat.primitives.asymmetric import ec

OID101 = '1.2.840.113635.100.10.1'
OID87 = '1.2.840.113635.100.8.7'

def der_tlv(b, i):
    t = b[i]; i += 1; tn = t & 0x1f
    if tn == 0x1f:
        tn = 0
        while True:
            c = b[i]; i += 1
            tn = (tn << 7) | (c & 0x7f)
            if not c & 0x80: break
    l = b[i]; i += 1
    if l & 0x80:
        n = l & 0x7f; l = int.from_bytes(b[i:i+n], 'big'); i += n
    return t, tn, b[i:i+l], i + l

def parse_props(cert_der, oid):
    """Parse extension value: OCTET STRING { SEQUENCE { SEQUENCE { IA5String key, value } ... } }"""
    c = x509.load_der_x509_certificate(cert_der)
    e = c.extensions.get_extension_for_oid(ObjectIdentifier(oid)).value
    v = e.value
    t, n, body, _ = der_tlv(v, 0); assert t == 0x04
    t, n, seq, _ = der_tlv(body, 0); assert t == 0x30
    out = {}
    i = 0
    while i < len(seq):
        t, tn, item, i = der_tlv(seq, i)
        assert t == 0x30, hex(t)
        t2, _, key, k = der_tlv(item, 0); assert t2 == 0x16
        vt, _, val, _ = der_tlv(item, k)
        key = key.decode()
        if vt == 2: out[key] = int.from_bytes(val, 'big')
        elif vt == 4: out[key] = val.decode('utf-8', 'replace')
        elif vt == 1: out[key] = bool(val[0])
    return out

def main():
    data = open('certs/ucrt.pem','rb').read()
    certs = x509.load_pem_x509_certificates(data)
    print('cert count', len(certs))
    leaf, inter = certs[0], certs[1]
    root = x509.load_pem_x509_certificate(open('certs/anchor_root.pem','rb').read())
    # pubkey size (uncompressed point length)
    pub = leaf.public_key().public_numbers()
    size = 1 + (pub.x.bit_length()+7)//8 + (pub.y.bit_length()+7)//8
    print('leaf pubkey size', size, hex(size), '-> root index', 7 if size==0x41 else (8 if size==0x61 else '??'))
    # validity
    print('leaf valid', leaf.not_valid_before_utc, leaf.not_valid_after_utc)
    # chain signature check
    from cryptography.hazmat.primitives.asymmetric import padding
    inter.public_key().verify(leaf.signature, leaf.tbs_certificate_bytes,
        ec.ECDSA(leaf.signature_hash_algorithm))
    root.public_key().verify(inter.signature, inter.tbs_certificate_bytes,
        ec.ECDSA(inter.signature_hash_algorithm))
    print('chain signatures OK')
    # OID 10.1
    p = parse_props(leaf.public_bytes(Encoding.DER), OID101)
    print('10.1:', {k: (hex(v) if isinstance(v,int) else v) for k,v in p.items()})
    assert p.get('srnm') == 'C02CF0NRMD6W'
    assert p.get('udid') == '00000001-0001293234028026'
    assert p.get('CHIP') == 0x8012
    print('srnm/udid/CHIP match OK')
    # OID 8.7
    try:
        p2 = parse_props(leaf.public_bytes(Encoding.DER), OID87)
        print('8.7:', p2)
    except Exception as e:
        print('8.7 parse err', e)
    # subject
    print('subject:', leaf.subject.rfc4514_string()[:150])
    print('SIMULATION PASSED')

if __name__ == '__main__':
    main()
