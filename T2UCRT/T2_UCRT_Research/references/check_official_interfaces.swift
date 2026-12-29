// macOS 공개 API로 지원 여부 두 항목과 저장해 둔 공개 인증서 두 장만 검사한다.
// 실행 위치는 T2_UCRT_Research 폴더다. 키 생성, 키체인 탐색, 증명 요청은 하지 않는다.
import Foundation
import Security
import DeviceCheck
import CryptoKit

enum CheckError: Error { case invalidFile, invalidCertificate, unexpectedPublicKey, mismatchedPublicKey }
func digest(_ bytes: Data) -> String {
    SHA256.hash(data: bytes).map { String(format: "%02x", $0) }.joined()
}
struct Sample: Encodable {
    let id: String
    let certificateDERBytes: Int
    let certificateHashMatches: Bool
    let publicKeyClass: Bool
    let keyBits: Int
    let publicPointBytes: Int
    let uncompressed: Bool
    let matchesPriorSPKI: Bool
    let recognizedExtensionOIDs: [String]
}
struct Results: Encodable {
    let secureEnclaveAvailable: Bool
    let appAttestSupported: Bool
    let samples: [Sample]
}
func inspect(_ identifier: String, _ path: String, _ expectedDER: String, _ expectedSPKI: String) throws -> Sample {
    let source = try Data(contentsOf: URL(fileURLWithPath: path))
    var der = source
    if identifier == "A" {
        guard digest(source) == "a362838511a8a2e3f39343249d0da43633cd8e6b4723d6ac4c62a7242bb0ca0c",
              let pem = String(data: source, encoding: .ascii),
              let body = Data(base64Encoded: pem.split(whereSeparator: { $0.isNewline }).dropFirst().dropLast().joined())
        else { throw CheckError.invalidFile }
        der = body
    }
    guard digest(der) == expectedDER, let cert = SecCertificateCreateWithData(nil,der as CFData),
          (SecCertificateCopyData(cert) as Data) == der else { throw CheckError.invalidCertificate }
    guard let key = SecCertificateCopyKey(cert),
          let attributes = SecKeyCopyAttributes(key) as? [String: Any],
          (attributes[kSecAttrKeyClass as String] as? String) == (kSecAttrKeyClassPublic as String),
          (attributes[kSecAttrKeyType as String] as? String) == (kSecAttrKeyTypeECSECPrimeRandom as String),
          let bits = attributes[kSecAttrKeySizeInBits as String] as? Int, bits == 256,
          let point = SecKeyCopyExternalRepresentation(key,nil) as Data?
          else { throw CheckError.unexpectedPublicKey }
    let pub = try P256.Signing.PublicKey(x963Representation: point)
    guard point.first == 4, point.count == 65, pub.derRepresentation.count == 91,
          digest(pub.derRepresentation) == expectedSPKI else { throw CheckError.mismatchedPublicKey }
    let allowed = ["2.5.29.19", "2.5.29.15", "1.2.840.113635.100.10.1", "1.2.840.113635.100.10.2", "1.2.840.113635.100.8.7"]
    let values = SecCertificateCopyValues(cert,allowed as CFArray,nil) as? [String: Any] ?? [:]
    return Sample(id:identifier, certificateDERBytes:der.count, certificateHashMatches:true,
                  publicKeyClass:true, keyBits:bits, publicPointBytes:point.count, uncompressed:true,
                  matchesPriorSPKI:true, recognizedExtensionOIDs:allowed.filter { values[$0] != nil })
}
let result = try Results(
    secureEnclaveAvailable: SecureEnclave.isAvailable,
    appAttestSupported: DCAppAttestService.shared.isSupported,
    samples: [
        inspect("A","references/originals/iPhone7-UCRT.pem",
                "fa24b89c4993c96c54a158f4defa3e823b18a8a7a2b95afc3e34920f254187c5",
                "1896b4534c26edd396d4588aafbb99b968cb4168a4774b805d3b5be61f1c5e8f"),
        inspect("B","references/public/ucrt.cer",
                "47d4b645179c8faabb52fa7f93d90bc592892ef501e76a7c53d21f89f1697322",
                "64928f744865740a8deba2d84b025c1f2475ffd7fe25e99f0760635ddfff3386")
    ])
let encoder = JSONEncoder()
encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
print(String(decoding: try encoder.encode(result), as: UTF8.self))
