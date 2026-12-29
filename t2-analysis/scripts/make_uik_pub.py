"""Convert a UIK certificate PEM (Library/uik/uik.pem) to a public key PEM."""
import sys
from cryptography import x509
from cryptography.hazmat.primitives import serialization
p = sys.argv[1]
data = open(p,'rb').read()
try:
    c = x509.load_pem_x509_certificate(data)
    pub = c.public_key()
except Exception:
    pub = serialization.load_pem_public_key(data)
open(sys.argv[2], 'wb').write(pub.public_bytes(serialization.Encoding.PEM,
    serialization.PublicFormat.SubjectPublicKeyInfo))
print('wrote', sys.argv[2], 'size', pub.public_numbers().x.bit_length() if hasattr(pub,'public_numbers') else '?')
