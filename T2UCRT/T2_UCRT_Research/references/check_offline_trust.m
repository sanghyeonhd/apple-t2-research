// macOS 공개 API 전용. T2_UCRT_Research에서 실행한다.
// 연구용으로 고정된 인증서 6장만 사용한다. 저장소 및 시스템 신뢰 설정을 변경하지 않는다.
#import <Foundation/Foundation.h>
#import <Security/Security.h>
#import <CommonCrypto/CommonDigest.h>
static void check(BOOL ok) { if (!ok) { fprintf(stderr,"입력 또는 오프라인 설정 검증 실패\n"); exit(2); } }
static id cert(NSString *name, NSString *hash) {
    NSData *b = [NSData dataWithContentsOfFile:[@"references/" stringByAppendingString:name]];
    check(b.length > 0 && b.length < 8192);
    if ([name hasSuffix:@".pem"]) {
        NSString *s=[[NSString alloc] initWithData:b encoding:NSASCIIStringEncoding];
        s=[s stringByReplacingOccurrencesOfString:@"-----BEGIN CERTIFICATE-----" withString:@""];
        s=[s stringByReplacingOccurrencesOfString:@"-----END CERTIFICATE-----" withString:@""];
        b=[[NSData alloc] initWithBase64EncodedString:s options:NSDataBase64DecodingIgnoreUnknownCharacters];
    }
    unsigned char h[CC_SHA256_DIGEST_LENGTH];
    CC_SHA256(b.bytes,(CC_LONG)b.length,h);
    NSMutableString *hex=[NSMutableString string];
    for (int i=0;i<CC_SHA256_DIGEST_LENGTH;i++) [hex appendFormat:@"%02x",h[i]];
    check([hex isEqualToString:hash]);
    id item=CFBridgingRelease(SecCertificateCreateWithData(NULL,(__bridge CFDataRef)b));
    check(item!=nil);return item;
}
int main(void) {
  @autoreleasepool {
    NSArray *a=@[cert(@"originals/iPhone7-UCRT.pem",@"fa24b89c4993c96c54a158f4defa3e823b18a8a7a2b95afc3e34920f254187c5"),
                 cert(@"public/FDRDC-UCRT-SUBCA.der",@"cbcb453fc59c36f7edef85c6cb2098bf61bc86d6c71c04c342898e4d8fa53e8d"),
                 cert(@"public/SEP-Root-CA.der",@"d1df8200f3894ee996f377df763b0a168fd96c58c03ec9b05fa56479c0e8c9e7")];
    NSArray *b=@[cert(@"public/ucrt.cer",@"47d4b645179c8faabb52fa7f93d90bc592892ef501e76a7c53d21f89f1697322"),
                 cert(@"public/ucrtTestIntermediate.cer",@"a6124752d8dc222cc0f15c240c2b3a73d34e82decd0a08d6aada478f6130e652"),
                 cert(@"public/ucrtTestRootCA.cer",@"3963d5c0164f43a6a9b860dbcd8c8eb3713a97e7f36e3abea4b2816478ed4749")];
    for (NSArray *c in @[a,b]) for (int past=0; past<2; past++) for(int local=0;local<2;local++){
        SecTrustRef t=NULL;
        NSArray *policies=@[CFBridgingRelease(SecPolicyCreateBasicX509()),
         CFBridgingRelease(SecPolicyCreateRevocation(kSecRevocationUseAnyAvailableMethod | kSecRevocationNetworkAccessDisabled))];
        check(SecTrustCreateWithCertificates((__bridge CFArrayRef)c,(__bridge CFArrayRef)policies,&t)==0 && t);
        if(local) {
            check(SecTrustSetAnchorCertificates(t,(__bridge CFArrayRef)@[c[2]])==0);
            check(SecTrustSetAnchorCertificatesOnly(t,true)==0);
        }
        if(past) check(SecTrustSetVerifyDate(t,(__bridge CFDateRef)[NSDate dateWithTimeIntervalSince1970:1543449600])==0);
        check(SecTrustSetNetworkFetchAllowed(t,false)==0);
        Boolean allow=true;
        check(SecTrustGetNetworkFetchAllowed(t,&allow)==0 && !allow);
        CFErrorRef error=NULL;
        BOOL ok=SecTrustEvaluateWithError(t,&error);
        printf("%s %s %s %d %ld %ld\n",c==a?"A":"B",past?"2018-11-29":"now",local?"sample":"default",
           ok?1:0,(long)(error ? CFErrorGetCode(error) : 0),(long)SecTrustGetCertificateCount(t));
        if(error) CFRelease(error);
        CFRelease(t);
    }
  }
  return 0;
}
