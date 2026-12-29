// 이미 보관한 공개 표본 3장을 macOS Security API로 DER로 변환해 메모리에서 연결한다.
// 인증서 원문이나 식별값을 출력하지 않고, 실행 중인 데몬과 통신하지 않는다.
#import <Foundation/Foundation.h>
#import <Security/Security.h>
#import <CommonCrypto/CommonDigest.h>
static void check(BOOL ok) {
    if (!ok) { fprintf(stderr,"공개 표본 대조 실패\n"); exit(2); }
}
static NSString *digest(NSData *b) {
    unsigned char h[CC_SHA256_DIGEST_LENGTH];
    CC_SHA256(b.bytes,(CC_LONG)b.length,h);
    NSMutableString *s = [NSMutableString string];
    for (int i=0; i<CC_SHA256_DIGEST_LENGTH; ++i) [s appendFormat:@"%02x",h[i]];
    return s;
}
static id readCert(NSString *file, NSString *expected) {
    NSData *b = [NSData dataWithContentsOfFile:[@"references/" stringByAppendingString:file]];
    check(b.length && b.length<8192);
    if ([file hasSuffix:@".pem"]) {
        NSString *s = [[NSString alloc] initWithData:b encoding:NSASCIIStringEncoding];
        s = [s stringByReplacingOccurrencesOfString:@"-----BEGIN CERTIFICATE-----" withString:@""];
        s = [s stringByReplacingOccurrencesOfString:@"-----END CERTIFICATE-----" withString:@""];
        b = [[NSData alloc] initWithBase64EncodedString:s options:NSDataBase64DecodingIgnoreUnknownCharacters];
    }
    check([digest(b) isEqualToString:expected]);
    id cert = CFBridgingRelease(SecCertificateCreateWithData(NULL,(__bridge CFDataRef)b));
    check(cert!=nil);
    return cert;
}
int main(void) {
 @autoreleasepool {
    NSArray *pins = @[@"fa24b89c4993c96c54a158f4defa3e823b18a8a7a2b95afc3e34920f254187c5",
                      @"cbcb453fc59c36f7edef85c6cb2098bf61bc86d6c71c04c342898e4d8fa53e8d",
                      @"d1df8200f3894ee996f377df763b0a168fd96c58c03ec9b05fa56479c0e8c9e7"];
    NSArray *a = @[readCert(@"originals/iPhone7-UCRT.pem",pins[0]),
                   readCert(@"public/FDRDC-UCRT-SUBCA.der",pins[1]),
                   readCert(@"public/SEP-Root-CA.der",pins[2])];

    NSMutableData *chain=[NSMutableData data];
    NSMutableArray *sizes=[NSMutableArray array];
    for (id value in a) {
        NSData *der=CFBridgingRelease(SecCertificateCopyData((__bridge SecCertificateRef)value));
        check(der!=nil);
        [chain appendData:der];
        [sizes addObject:@(der.length)];
    }
    check(chain.length==1848);
    NSDictionary *result=@{@"sequence":@[@"A",@"AI",@"AR"],@"lengths":sizes,
       @"bytes":@(chain.length),@"sha256":digest(chain)};
    NSData *json=[NSJSONSerialization dataWithJSONObject:result options:0 error:nil];
    check(json!=nil);
    fwrite(json.bytes,1,json.length,stdout);
 }
 return 0;
}
