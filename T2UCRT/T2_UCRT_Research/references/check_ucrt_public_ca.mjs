// Apple이 배포한 프로그램에서 이미 알고 있는 두 공개 CA와 동일한 SPKI만 검사한다.
// 주소, 주변 내용, 그 외 인증서나 키는 출력하지 않는다.
import {readFileSync} from 'node:fs'
import {createHash,X509Certificate,createPublicKey} from 'node:crypto'
import assert from 'node:assert/strict'
const hash=b=>createHash('sha256').update(b).digest('hex')
const app=readFileSync('/usr/libexec/mobileactivationd')
assert.equal(app.readUInt32BE(0),0xcafebabe)
const source={
  AR:['SEP-Root-CA.der','d1df8200f3894ee996f377df763b0a168fd96c58c03ec9b05fa56479c0e8c9e7'],
  AI:['FDRDC-UCRT-SUBCA.der','cbcb453fc59c36f7edef85c6cb2098bf61bc86d6c71c04c342898e4d8fa53e8d']
}
const certs={}
for(const [k,[f,fp]] of Object.entries(source)){
  const b=readFileSync('references/public/'+f)
  assert.equal(hash(b),fp)
  certs[k]=new X509Certificate(b)
}
assert(certs.AI.verify(certs.AR.publicKey))
const leaf=new X509Certificate(readFileSync('references/originals/iPhone7-UCRT.pem'))
assert.equal(hash(leaf.raw),'fa24b89c4993c96c54a158f4defa3e823b18a8a7a2b95afc3e34920f254187c5')
assert(leaf.verify(certs.AI.publicKey))
const report={file_sha256:hash(app),architectures:{}}
for(let i=0;i<app.readUInt32BE(4);i++){
  const table=8+i*20
  const arch=({16777223:'x86_64',16777228:'arm64'})[app.readUInt32BE(table)]
  if(!arch) continue
  const start=app.readUInt32BE(table+8),size=app.readUInt32BE(table+12)
  const data=app.subarray(start,start+size)
  assert.equal(size,data.length)
  const result={}
  for(const [id,c] of Object.entries(certs)){
    const pk=c.publicKey.export({type:'spki',format:'der'})
    const found=[]
    for(let i=data.indexOf(pk);i>=0;i=data.indexOf(pk,i+pk.length)){
      const s=data.subarray(i,i+pk.length)
      const key=createPublicKey({key:s,format:'der',type:'spki'})
      assert(key.equals(c.publicKey))
      const child=id==='AR'?certs.AI:leaf
      found.push({sha256:hash(s),equal:key.equals(c.publicKey),verifies_child:child.verify(key)})
    }
    // 이미 확인한 SPKI 전체를 포함하는 연속 DER X.509만 대상으로 한다.
    // 예상한 공개키의 위치를 포함하는 최대 65539바이트 크기의 SEQUENCE 후보만 해석한다.
    let containers=0
    for(let i=data.indexOf(pk);i>=0;i=data.indexOf(pk,i+pk.length)){
      for(let j=Math.max(0,i-65539);j<i;j++){
        if(data[j]!==0x30)continue
        let len=data[j+1],a=j+2
        if(len===0x82){len=data.readUInt16BE(a);a+=2}
        else if(len===0x81)len=data[a++]
        else if(len>=0x80)continue
        if(a+len>data.length||a+len<i+pk.length||data[a]!==0x30)continue
        try{
          const bytes=data.subarray(j,a+len)
          const candidate=new X509Certificate(bytes)
          if(candidate.raw.equals(bytes)&&candidate.publicKey.equals(c.publicKey))containers++
        }catch{}
      }
    }
    result[id]={subject_public_key_info_bytes:pk.length,spki_sha256:hash(pk),curve:c.publicKey.asymmetricKeyDetails.namedCurve,
      same_certificate_der:data.includes(c.raw),same_certificate_sha256:data.includes(Buffer.from(hash(c.raw),'hex')),
      matching_public_keys:found,matching_x509_containers:containers}
  }
  report.architectures[arch]=result
}
assert(report.architectures.x86_64)
console.log(JSON.stringify(report))
