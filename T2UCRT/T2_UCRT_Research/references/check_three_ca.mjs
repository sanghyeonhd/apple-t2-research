// 실행 위치는 이 파일을 담은 references 폴더의 상위 프로젝트이다.
// 시스템 루트의 공개 인증서와 기존 표본만 읽는다. 외부 통신이나 신뢰 설정 변경은 없다.
import { X509Certificate, createHash } from 'node:crypto'
import { execFileSync } from 'node:child_process'
import { readFileSync } from 'node:fs'
import assert from 'node:assert/strict'

const hash = b => createHash('sha256').update(b).digest('hex')
const spki = c => c.publicKey.export({ format:'der', type:'spki' })
const keyHash = c => hash(spki(c))
const published = new Map([
  [
    "b085d70b964f191a73e4af0d54ae7a0e07aafdaf9b71dd0862138ab7325a24a2",
    "GlobalSign ECC Root CA - R4"
  ],
  [
    "18ce6cfe7bf14e60b2e347b8dfe868cb31d02ebb3ada271569f50343b46db3a4",
    "Amazon Root CA 3"
  ],
  [
    "945bbc825ea554f489d1fd51a73ddf2ea624ac7019a05205225c22a78ccfa8b4",
    "Trustwave Global ECC P256 Certification Authority"
  ]
])
// Apple Security-61439.140.12의 SecPolicy.c에 있는 SEPRootCA_SHA256
const pin = 'd1df8200f3894ee996f377df763b0a168fd96c58c03ec9b05fa56479c0e8c9e7'
const readCert = p => new X509Certificate(readFileSync(new URL(p, import.meta.url)))
const samples = {
  A:readCert('originals/iPhone7-UCRT.pem'), AI:readCert('public/FDRDC-UCRT-SUBCA.der'),
  AR:readCert('public/SEP-Root-CA.der'), B:readCert('public/ucrt.cer'),
  BI:readCert('public/ucrtTestIntermediate.cer'), BR:readCert('public/ucrtTestRootCA.cer')
}
const catalog=JSON.parse(readFileSync(new URL('../data/comparison.json',import.meta.url),'utf8'))
for (const [id,c] of Object.entries(samples)) assert.equal(hash(c.raw), catalog.certificates[id].der_sha256)
assert.equal(hash(samples.AR.raw),pin)
const control=[]
for(const [id,parent] of [['A','AI'],['AI','AR'],['AR','AR'],['B','BI'],['BI','BR'],['BR','BR']]){
  const c=samples[id],ca=samples[parent]
  assert.equal(ca.ca,true)
  assert.equal(c.issuer,ca.subject)
  assert.equal(c.verify(ca.publicKey),true)
  control.push({child:id,issuer:parent,signature_valid:true})
}
const rootPath = '/System/Library/Keychains/SystemRootCertificates.keychain'
const pem = execFileSync('/usr/bin/security',['find-certificate','-a','-p',rootPath],{encoding:'utf8',maxBuffer:8*1024*1024})
const blocks = pem.match(/-----BEGIN CERTIFICATE-----[\s\S]+?-----END CERTIFICATE-----/g) ?? []
assert.equal(blocks.length,(pem.match(/-----BEGIN CERTIFICATE-----/g)??[]).length)
const all = blocks.map(p=>new X509Certificate(p))
const readText = c=>execFileSync('/usr/bin/openssl',['x509','-inform','der','-noout','-text'],{input:c.raw,encoding:'utf8'})
const iso = v => new Date(v).toISOString()
const roots=[]
for(const c of all){
  if(c.publicKey.asymmetricKeyDetails?.namedCurve!=='prime256v1')continue
  const derHash=hash(c.raw)
  if(!published.has(derHash))continue
  const text=readText(c),pub=spki(c)
  assert(c.ca && c.subject===c.issuer && c.verify(c.publicKey))
  assert(c.raw.includes(pub) && pub.length===91 && pub.subarray(0,27).equals(Buffer.from('3059301306072a8648ce3d020106082a8648ce3d03010703420004','hex')))
  const matches = {}
  for(const [id,child] of Object.entries(samples)){
    matches[id]={certificate_equal:c.raw.equals(child.raw),public_key_equal:pub.equals(spki(child)),
      issuer_dn_matches:c.subject===child.issuer,signature_valid:child.verify(c.publicKey)}
  }
  roots.push({
    name:published.get(derHash), subject:c.subject,issuer:c.issuer,serial:c.serialNumber,
    valid_from_utc:iso(c.validFrom),valid_to_utc:iso(c.validTo),sha256:derHash,spki_sha256:keyHash(c),
    der_bytes:c.raw.length,curve:'P-256',point_bytes:pub.length-26,spki_bytes:pub.length,
    signature_algorithm:text.match(/Signature Algorithm: *([^\n]+)/)[1].trim(),
    key_usage:text.match(/X509v3 Key Usage:[^\n]*\n\s*([^\n]+)/)[1].trim(),
    subject_key_identifier:text.match(/X509v3 Subject Key Identifier:[^\n]*\n\s*([0-9a-f:]+)/i)[1].replaceAll(':','').toLowerCase(),
    ca:c.ca,self_signed:c.verify(c.publicKey)&&c.subject===c.issuer,matches_sep_pin:derHash===pin,
    comparisons:matches
  })
}
roots.sort((a,b)=>a.name.localeCompare(b.name,'en'))
assert.equal(roots.length,published.size)
const reference=Object.fromEntries(['AI','AR','BI','BR'].map(id=>[id,{
  subject:samples[id].subject,issuer:samples[id].issuer,sha256:hash(samples[id].raw),
  spki_sha256:keyHash(samples[id]),curve:samples[id].publicKey.asymmetricKeyDetails?.namedCurve
}]))
const inventory={count:all.length,prime256v1:all.filter(c=>c.publicKey.asymmetricKeyDetails?.namedCurve==='prime256v1').length,
  sep_root_der:all.filter(c=>hash(c.raw)===pin).length,
  sep_root_public_key:all.filter(c=>keyHash(c)===keyHash(samples.AR)).length,
  verifying_ai:all.filter(c=>samples.AI.verify(c.publicKey)).length,
  verifying_bi:all.filter(c=>samples.BI.verify(c.publicKey)).length}
console.log(JSON.stringify({pin,inventory,control,reference,roots},null,2))
