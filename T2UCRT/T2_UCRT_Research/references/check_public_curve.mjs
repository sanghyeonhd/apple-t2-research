// T2_UCRT_Research에서 node references/check_public_curve.mjs로 실행한다.
// 표시할 수 있는 인증서와 기존 공개 표본만 사용한다. 키체인의 개별 식별값은 내보내지 않는다.
import { X509Certificate, createHash } from 'node:crypto'
import { execFileSync } from 'node:child_process'
import { readFileSync } from 'node:fs'
import { homedir } from 'node:os'
import { join } from 'node:path'
import assert from 'node:assert/strict'
const hash = bytes => createHash('sha256').update(bytes).digest('hex')
const oid = hex => Buffer.from(hex, 'hex')
// id-ecPublicKey와 prime256v1의 DER, BIT STRING 머리와 미사용 비트 수.
const header = oid('3059301306072a8648ce3d020106082a8648ce3d030107034200')
const hardware = oid('06092a864886f763640a01')
const intermediate = oid('06092a864886f76364062c')
function inspect(input) {
  const cert = new X509Certificate(input)
  const der = cert.raw
  const key = cert.publicKey
  const spki = key.export({type:'spki',format:'der'})
  const curve = key.asymmetricKeyDetails?.namedCurve ?? null
  const p256 = key.asymmetricKeyType === 'ec' && ['prime256v1','secp256r1','P-256'].includes(curve)
  // 원본 인증서 내부의 형식과 라이브러리 출력 형식이 실제로 일치할 때만 센다.
  const exact = der.includes(spki)
  const p256_65 = p256 && exact && spki.length === 91 && spki.subarray(0,26).equals(header) && spki[26] === 4
  if (p256_65) {
    const jwk = key.export({format:'jwk'})
    const x = Buffer.from(jwk.x,'base64url'), y = Buffer.from(jwk.y,'base64url')
    assert.equal(jwk.crv,'P-256')
    assert.equal(x.length,32)
    assert.equal(y.length,32)
    assert.deepEqual(spki.subarray(26),Buffer.concat([Buffer.of(4),x,y]))
  }
  const names = (cert.subject+' '+cert.issuer).toLowerCase().replace(/[^a-z0-9]/g,'')
  const named = /ucrt|fdrdc|uik|uniquedevicecert|uniquedeviceidentifiercert|useridentitycert|useridentitykey|t8012|activation/.test(names)
  return {fingerprint:hash(der),spkiHash:hash(spki),ca:cert.ca,p256,p256_65,exact,
    keyType:key.asymmetricKeyType,curve,spkiBytes:spki.length,hw:der.includes(hardware),
    intermediate:der.includes(intermediate),named}
}
const samples = {}
for (const [label,path] of [['A','originals/iPhone7-UCRT.pem'],['B','public/ucrt.cer']]) {
  const a=inspect(readFileSync(new URL(path,import.meta.url)))
  assert(a.p256_65 && a.hw && !a.ca)
  samples[label]={curve:a.curve,uncompressedBytes:65,prefix:'04',coordinateBytes:32,
    spkiBytes:a.spkiBytes,exactDER:a.exact,matchedSplitCoordinates:true,spkiSHA256:a.spkiHash}
}
const stores=[
  ['login',join(homedir(),'Library/Keychains/login.keychain-db')],
  ['system','/Library/Keychains/System.keychain'],
  ['roots','/System/Library/Keychains/SystemRootCertificates.keychain']
]
function summary(rows) {
  const shaped=rows.filter(v=>v.p256_65)
  const clues=r=>r.named||r.hw||r.intermediate
  return {certificates:rows.length,p256:rows.filter(v=>v.p256).length,
    p256Uncompressed65:shaped.length,p256CA:shaped.filter(v=>v.ca).length,
    p256NonCA:shaped.filter(v=>!v.ca).length,distinctSPKIs65:new Set(shaped.map(v=>v.spkiHash)).size,
    nameOrOID:rows.filter(clues).length,shapeAndNameOrOID:shaped.filter(clues).length,
    sameAsSampleKey:rows.filter(v=>Object.values(samples).some(a=>a.spkiSHA256===v.spkiHash)).length}
}
const perStore = {}, all=[]
for (const [name,path] of stores) {
  const pem=execFileSync('/usr/bin/security',['find-certificate','-a','-p',path],
    {encoding:'utf8',maxBuffer:8*1024*1024,stdio:['ignore','pipe','pipe']})
  const parts=pem.match(/-----BEGIN CERTIFICATE-----[\s\S]*?-----END CERTIFICATE-----/g)??[]
  assert.equal(parts.length,(pem.match(/-----BEGIN CERTIFICATE-----/g)??[]).length)
  const rows=parts.map(inspect)
  perStore[name]=summary(rows)
  all.push(...rows)
}
const unique=[...new Map(all.map(v=>[v.fingerprint,v])).values()]
console.log(JSON.stringify({samples,perStore,all:summary(all),distinctCertificates:summary(unique)}))
