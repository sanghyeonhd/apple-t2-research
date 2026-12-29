// macOS 공개 인증서의 OID 및 발급자 서명을 대조한다. 개인키 조회나 서비스 요청은 하지 않는다.
// 후보 수만 출력하며 인증서·일련번호·개별 지문·로그 원문은 저장하지 않는다.
import { X509Certificate,createHash } from 'node:crypto'
import { execFileSync } from 'node:child_process'
import { readFileSync } from 'node:fs'
import { homedir } from 'node:os'
import assert from 'node:assert/strict'
const ref=file=>readFileSync(new URL(file,import.meta.url))
const digest=b=>createHash('sha256').update(b).digest('hex')
const issuing=new X509Certificate(ref('public/FDRDC-UCRT-SUBCA.der'))
assert.equal(digest(issuing.raw),'cbcb453fc59c36f7edef85c6cb2098bf61bc86d6c71c04c342898e4d8fa53e8d')
const leaf=new X509Certificate(ref('originals/iPhone7-UCRT.pem'))
const test=new X509Certificate(ref('public/ucrt.cer'))
const marker=Buffer.from('06092a864886f763640a01','hex')
function check(x){
  const verified=x.verify(issuing.publicKey)
  const embedded=x.raw.includes(marker)
  const named=/UCRT|UniqueDeviceCert|FDRDC/i.test(x.subject+'\n'+x.issuer)
  return {verified,embedded,named}
}
const control={iPhone7:check(leaf),apple_test:check(test)}
assert(control.iPhone7.verified&&control.iPhone7.embedded&&control.apple_test.embedded&&!control.apple_test.verified)
const stores={login:homedir()+'/Library/Keychains/login.keychain-db',system:'/Library/Keychains/System.keychain',roots:'/System/Library/Keychains/SystemRootCertificates.keychain'}
const unique=new Set(),checked={}
for(const [name,path] of Object.entries(stores)){
  const output=execFileSync('/usr/bin/security',['find-certificate','-a','-p',path],{encoding:'ascii',maxBuffer:10*1024*1024})
  const pem=output.match(/-----BEGIN CERTIFICATE-----[\s\S]*?-----END CERTIFICATE-----/g)||[]
  assert.equal(pem.length,(output.match(/-----BEGIN CERTIFICATE-----/g)||[]).length)
  const hits={total:pem.length,signature:0,leaf_OID:0,subject_or_issuer:0,candidates:0}
  for(const block of pem){
    const x=new X509Certificate(block)
    unique.add(digest(x.raw))
    const {verified,embedded,named}=check(x)
    hits.signature+=Number(verified)
    hits.leaf_OID+=Number(embedded)
    hits.subject_or_issuer+=Number(named)
    hits.candidates+=Number(verified||embedded||named)
  }
  checked[name]=hits
}
console.log(JSON.stringify({control,checked,distinct:unique.size}))

