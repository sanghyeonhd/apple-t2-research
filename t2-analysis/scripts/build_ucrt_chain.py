"""Build our UCRT chain: anchor_root (CA) -> intermediate (CA) -> leaf.
Leaf needs: pubkey == UIK pubkey (pending), OID 10.1 + OID 8.7 per device.
"""
from cryptography import x509
from cryptography.x509.oid import NameOID, ObjectIdentifier
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import ec
import datetime, sys

NOW = datetime.datetime(2026,1,1)
END = datetime.datetime(2032,1,1)
OID101 = ObjectIdentifier('1.2.840.113635.100.10.1')
OID87 = ObjectIdentifier('1.2.840.113635.100.8.7')

def load(path): return serialization.load_pem_private_key(open(path,'rb').read(), None)
def cert(path): return x509.load_pem_x509_certificate(open(path,'rb').read())

def make_intermediate():
    root = load('certs/anchor_root.key'); rcert = cert('certs/anchor_root.pem')
    k = ec.generate_private_key(ec.SECP256R1())
    name = x509.Name([x509.NameAttribute(NameOID.COMMON_NAME, 'UCRT SubCA Test'),
                      x509.NameAttribute(NameOID.ORGANIZATION_NAME, 'Apple Inc.')])
    c = (x509.CertificateBuilder().subject_name(name).issuer_name(rcert.subject)
         .public_key(k.public_key()).serial_number(x509.random_serial_number())
         .not_valid_before(NOW).not_valid_after(END)
         .add_extension(x509.BasicConstraints(ca=True, path_length=0), critical=True)
         .add_extension(x509.KeyUsage(key_cert_sign=True, crl_sign=True, digital_signature=False,
            content_commitment=False, key_encipherment=False, data_encipherment=False,
            key_agreement=False, encipher_only=False, decipher_only=False), critical=True)
         .add_extension(x509.UnrecognizedExtension(ObjectIdentifier('1.2.840.113635.100.6.44'), bytes.fromhex('160475637274')), critical=True)
         .sign(root, hashes.SHA256()))
    open('certs/intermediate.pem','wb').write(c.public_bytes(serialization.Encoding.PEM))
    open('certs/intermediate.key','wb').write(k.private_bytes(serialization.Encoding.PEM,
        serialization.PrivateFormat.PKCS8, serialization.NoEncryption()))
    print('intermediate written')

def make_leaf(uik_pub_pem=None, oid101_ext=None, oid87_ext=None, out='certs/ucrt_leaf.pem'):
    return None

if __name__ == '__main__':
    make_intermediate()
