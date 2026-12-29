// 읽기 전용 오프라인 검증. Node.js 내장 모듈만 사용하며 키체인에 접근하지 않는다.
import { X509Certificate, createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { strict as assert } from 'node:assert';
const read = p => readFileSync(new URL(p, import.meta.url));
const hash = x => createHash('sha256').update(x).digest('hex');
const paths = {
  A:'originals/iPhone7-UCRT.pem', AI:'public/FDRDC-UCRT-SUBCA.der', AR:'public/SEP-Root-CA.der',
  B:'public/ucrt.cer', BI:'public/ucrtTestIntermediate.cer', BR:'public/ucrtTestRootCA.cer',
  SB:'public/T8012-TssLive-ManifestKey-RevA-DataCenter.der'
};
const raw = Object.fromEntries(Object.entries(paths).map(([k,v])=>[k,read(v)]));
const cert = Object.fromEntries(Object.entries(raw).map(([k,b])=>[k,new X509Certificate(b)]));
assert.equal(raw.A.length,1147);
assert.equal(hash(raw.A),'a362838511a8a2e3f39343249d0da43633cd8e6b4723d6ac4c62a7242bb0ca0c');
assert.equal(hash(cert.A.raw),'fa24b89c4993c96c54a158f4defa3e823b18a8a7a2b95afc3e34920f254187c5');
assert.equal(hash(cert.AR.raw),'d1df8200f3894ee996f377df763b0a168fd96c58c03ec9b05fa56479c0e8c9e7');
assert.equal(hash(cert.BR.raw),Buffer.from('OWPVwBZPQ6apuGDbzYyOs3E6l+fzbjq+pLKBZHjtR0k=','base64').toString('hex'));
assert.equal(hash(cert.B.raw),'47d4b645179c8faabb52fa7f93d90bc592892ef501e76a7c53d21f89f1697322');
for (const [child,issuer] of [['A','AI'],['AI','AR'],['AR','AR'],['B','BI'],['BI','BR'],['BR','BR']]){
  assert.equal(cert[child].issuer,cert[issuer].subject);
  assert.equal(cert[issuer].ca,true);
  assert.equal(cert[child].verify(cert[issuer].publicKey),true);
  console.log(child+' ← '+issuer+'  서명 일치');
}
for (const k of ['A','B']){
  assert.equal(cert[k].ca,false);
  assert.equal(cert[k].publicKey.asymmetricKeyDetails.namedCurve,'prime256v1');
  const spki=cert[k].publicKey.export({type:'spki',format:'der'});
  assert.equal(spki.length,91);
  assert.equal(spki.subarray(0,27).toString('hex'),'3059301306072a8648ce3d020106082a8648ce3d03010703420004');
}
const report=JSON.parse(read('../data/comparison.json').toString('utf8'));
for (const [k,c] of Object.entries(cert)) {
  const row=report.certificates[k];
  assert.equal(row.der_sha256,hash(c.raw));
  assert.equal(row.file_sha256,hash(raw[k]));
  assert.equal(row.der_bytes,c.raw.length);
  const spki=c.publicKey.export({type:'spki',format:'der'});
  assert.equal(row.spki.spki_sha256,hash(spki));
  assert.equal(row.spki.spki_der_bytes,spki.length);
  console.log(k,c.raw.length+' B',hash(c.raw));
}
console.log('파일과 개별 서명 검사 완료. 유효기간·폐지·Apple 정책을 포함한 신뢰 판정은 별도입니다.');
