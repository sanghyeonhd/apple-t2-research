// 공개 SecTrust API로 기존 iPhone 7 체인을 일부만 제공했을 때의 결과를 검사한다.
// 루트 지정은 개별 SecTrust 객체에만 적용한다. 신뢰 설정을 변경하지 않는다.
#import <Foundation/Foundation.h>
#import <Security/Security.h>
#import <CommonCrypto/CommonDigest.h>
static void check(BOOL ok) {
    if (!ok) { fprintf(stderr,"입력 또는 오프라인 평가 확인 실패\n"); exit(2); }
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
    NSArray *names = @[@"A",@"AI",@"AR"];
    NSArray *a = @[readCert(@"originals/iPhone7-UCRT.pem",pins[0]),
                   readCert(@"public/FDRDC-UCRT-SUBCA.der",pins[1]),
                   readCert(@"public/SEP-Root-CA.der",pins[2])];
    NSMutableArray *out = [NSMutableArray array];
    for (int n=1; n<=3; ++n) for (int anchor=0; anchor<=(n<3); ++anchor)
    for (int mode=0; mode<2; ++mode) {
        NSString *oid = @"1.2.840.113635.100.1.72";
        SecPolicyRef p = mode ? SecPolicyCreateWithProperties((__bridge CFStringRef)oid,NULL)
                              : SecPolicyCreateBasicX509();
        check(p!=NULL);
        if (mode) {
            NSDictionary *props = CFBridgingRelease(SecPolicyCopyProperties(p));
            check([props[(__bridge id)kSecPolicyOid] isEqual:oid]);
        }
        NSArray *policies = @[CFBridgingRelease(p),CFBridgingRelease(SecPolicyCreateRevocation(
            kSecRevocationUseAnyAvailableMethod | kSecRevocationNetworkAccessDisabled))];
        NSArray *input = [a subarrayWithRange:NSMakeRange(0,n)];
        SecTrustRef t = NULL;
        check(SecTrustCreateWithCertificates((__bridge CFArrayRef)input,(__bridge CFArrayRef)policies,&t)==0 && t);
        if (anchor) {
            check(SecTrustSetAnchorCertificates(t,(__bridge CFArrayRef)@[a[2]])==0);
            check(SecTrustSetAnchorCertificatesOnly(t,true)==0);
        }
        check(SecTrustSetVerifyDate(t,(__bridge CFDateRef)[NSDate dateWithTimeIntervalSince1970:1543449600])==0);
        check(SecTrustSetNetworkFetchAllowed(t,false)==0);
        Boolean allowed = true;
        check(SecTrustGetNetworkFetchAllowed(t,&allowed)==0 && !allowed);
        CFErrorRef error = NULL;
        BOOL passed = SecTrustEvaluateWithError(t,&error);
        NSArray *chain = CFBridgingRelease(SecTrustCopyCertificateChain(t));
        check(chain.count>0);
        NSMutableArray *answer = [NSMutableArray array];
        for (id c in chain) {
            NSData *v = CFBridgingRelease(SecCertificateCopyData((__bridge SecCertificateRef)c));
            check(v!=nil);
            NSUInteger idx = [pins indexOfObject:digest(v)];
            [answer addObject:idx==NSNotFound ? @"OTHER" : names[idx]];
        }
        [out addObject:@{@"policy":mode?@"UCRT":@"X509",
            @"input":[names subarrayWithRange:NSMakeRange(0,n)],@"anchor":anchor?@"AR":@"default",
            @"output":answer,@"passed":@(passed),@"error":@(error?CFErrorGetCode(error):0)}];
        if (error) CFRelease(error);
        CFRelease(t);
    }
    NSData *json = [NSJSONSerialization dataWithJSONObject:out options:0 error:nil];
    check(json!=nil);
    fwrite(json.bytes,1,json.length,stdout);
 }
 return 0;
}
