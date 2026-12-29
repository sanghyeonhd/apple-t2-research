from cryptography import x509
from cryptography.x509.oid import NameOID, ObjectIdentifier
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import ec
import datetime, sys
sys.path.insert(0, '/Users/deniallee/Desktop/apple-t2-research/t2-analysis/scripts')
import oid_nested
import oid101real

OID101 = ObjectIdentifier('1.2.840.113635.100.10.1')
OID87  = ObjectIdentifier('1.2.840.113635.100.8.7')
OID102 = ObjectIdentifier('1.2.840.113635.100.10.2')

def build_leaf(uik_pub_path=None, cn='A'*64, out='certs/ucrt_leaf.pem'):
    inter = serialization.load_pem_private_key(open('certs/intermediate.key','rb').read(), None)
    icert = x509.load_pem_x509_certificate(open('certs/intermediate.pem','rb').read())
    if uik_pub_path:
        pub = serialization.load_pem_public_key(open(uik_pub_path,'rb').read())
    else:
        pk = ec.generate_private_key(ec.SECP256R1())
        pub = pk.public_key()
        open('certs/leaf_placeholder.key','wb').write(pk.private_bytes(
            serialization.Encoding.PEM, serialization.PrivateFormat.PKCS8,
            serialization.NoEncryption()))
    ext101 = oid101real.build([
        ('CHIP', 0x8012, 'int'), ('ECID', 0x0001293234028026, 'int'),
        ('BORD', 0x3a, 'int'), ('srnm', 'C02ZG0XJLVCG', 'octet'),
        ('udid', '00000001-0001293234028026', 'octet'),
    ])
    ext87 = oid_nested.build([
        ('1400', '11.0', 'octet'), ('1403', '24P6005', 'octet'),
    ])
    name = x509.Name([x509.NameAttribute(NameOID.COMMON_NAME, cn), x509.NameAttribute(NameOID.ORGANIZATIONAL_UNIT_NAME, 'ucrt Leaf Certificate'), x509.NameAttribute(NameOID.ORGANIZATION_NAME, 'Apple Inc.')])
    c = (x509.CertificateBuilder().subject_name(name).issuer_name(icert.subject)
         .public_key(pub).serial_number(x509.random_serial_number())
         .not_valid_before(datetime.datetime(2026,1,1))
         .not_valid_after(datetime.datetime(2032,1,1))
         .add_extension(x509.BasicConstraints(ca=False, path_length=None), critical=True)
         .add_extension(x509.KeyUsage(digital_signature=True, content_commitment=True, key_encipherment=True, data_encipherment=True, key_agreement=False, key_cert_sign=False, crl_sign=False, encipher_only=False, decipher_only=False), critical=True)
         .add_extension(x509.UnrecognizedExtension(OID101, ext101), critical=False)
         .add_extension(x509.UnrecognizedExtension(OID87, ext87), critical=False)
         .add_extension(x509.UnrecognizedExtension(OID102, bytes.fromhex('3003020100')), critical=False)
         .sign(inter, hashes.SHA256()))
    open(out,'wb').write(c.public_bytes(serialization.Encoding.PEM))
    return c

if __name__=='__main__':
    uik = sys.argv[1] if len(sys.argv)>1 else None
    c=build_leaf(uik_pub_path=uik)
    print('leaf written with UIK' if uik else 'leaf written (placeholder UIK)', len(c.public_bytes(serialization.Encoding.PEM)))
