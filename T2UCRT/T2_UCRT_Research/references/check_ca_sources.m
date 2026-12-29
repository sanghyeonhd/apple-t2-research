// macOS의 공개 표본과 대조용 Apple 인증서로 오프라인 체인 검사를 수행한다.
// SecTrustPriv.h에 선언된 SPI 네 개는 Apple 공통 루트 목록 및 이 프로세스가
// 생성한 검사 객체의 입력과 키체인 검색 허용 여부만 다룬다. 시스템 설정을 수정하지 않는다.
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

extern OSStatus SecTrustSetKeychainsAllowed(SecTrustRef, Boolean);
extern OSStatus SecTrustGetKeychainsAllowed(SecTrustRef, Boolean *);
extern OSStatus SecTrustCopyInputCertificates(SecTrustRef, CFArrayRef *);
extern CFArrayRef SecTrustGetAppleAnchors(void);

static NSArray *labels(NSArray *list, NSArray *pins, NSArray *names) {
    NSMutableArray *answer = [NSMutableArray array];
    for (id c in list) {
        NSData *b = CFBridgingRelease(SecCertificateCopyData((__bridge SecCertificateRef)c));
        check(b!=nil);
        NSUInteger k = [pins indexOfObject:digest(b)];
        [answer addObject:(k==NSNotFound ? @"OTHER" : names[k])];
    }
    return answer;
}
static NSDictionary *state(SecTrustRef t, NSArray *pins, NSArray *names) {
    CFArrayRef input=NULL,custom=NULL;
    check(SecTrustCopyInputCertificates(t,&input)==0 && input);
    check(SecTrustCopyCustomAnchorCertificates(t,&custom)==0);
    Boolean kc=false,network=true;
    check(SecTrustGetKeychainsAllowed(t,&kc)==0);
    check(SecTrustGetNetworkFetchAllowed(t,&network)==0 && !network);
    return @{@"input":labels(CFBridgingRelease(input),pins,names),
             @"custom":labels(CFBridgingRelease(custom),pins,names),
             @"keychains":@(kc!=0),@"network":@(network!=0)};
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

    NSArray *apple = (__bridge NSArray *)SecTrustGetAppleAnchors();
    check(apple.count>0);
    NSMutableArray *roots = [NSMutableArray array];
    for (id c in apple) {
        NSData *b = CFBridgingRelease(SecCertificateCopyData((__bridge SecCertificateRef)c));
        check(b!=nil);
        [roots addObject:@{@"bytes":@(b.length),@"sha256":digest(b)}];
    }
    NSMutableArray *out = [NSMutableArray array];
    NSArray *modes = @[@[@0], @[@0,@2], @[@0,@1], @[@0,@1,@2]];
    for (NSArray *indices in modes) for (int anchor=0;anchor<2;anchor++)
    for (int kc=0;kc<2;kc++) for (int now=0;now<2;now++) {
        NSMutableArray *input=[NSMutableArray array];
        for (NSNumber *idx in indices) [input addObject:a[idx.intValue]];
        NSString *oid=@"1.2.840.113635.100.1.72";
        SecPolicyRef p=SecPolicyCreateWithProperties((__bridge CFStringRef)oid,NULL);
        check(p!=NULL);
        NSDictionary *props=CFBridgingRelease(SecPolicyCopyProperties(p));
        check([props[(__bridge id)kSecPolicyOid] isEqual:oid]);
        NSArray *policies=@[CFBridgingRelease(p),CFBridgingRelease(SecPolicyCreateRevocation(
            kSecRevocationUseAnyAvailableMethod | kSecRevocationNetworkAccessDisabled))];
        SecTrustRef t=NULL;
        check(SecTrustCreateWithCertificates((__bridge CFArrayRef)input,(__bridge CFArrayRef)policies,&t)==0 && t);
        Boolean defaultAllow=false;
        check(SecTrustGetKeychainsAllowed(t,&defaultAllow)==0 && defaultAllow);
        if(!kc) check(SecTrustSetKeychainsAllowed(t,false)==0);
        if(anchor) {
            check(SecTrustSetAnchorCertificates(t,(__bridge CFArrayRef)@[a[2]])==0);
            check(SecTrustSetAnchorCertificatesOnly(t,true)==0);
        }
        if(!now) check(SecTrustSetVerifyDate(t,(__bridge CFDateRef)[NSDate dateWithTimeIntervalSince1970:1543449600])==0);
        check(SecTrustSetNetworkFetchAllowed(t,false)==0);
        NSDictionary *before=state(t,pins,names);
        check([before[@"keychains"] boolValue]==(kc!=0));
        check([before[@"input"] isEqual:labels(input,pins,names)]);
        check([before[@"custom"] isEqual:(anchor?@[@"AR"]:@[])]);
        CFErrorRef error=NULL;
        BOOL ok=SecTrustEvaluateWithError(t,&error);
        NSArray *chain=CFBridgingRelease(SecTrustCopyCertificateChain(t));
        check(chain.count>0);
        NSDictionary *after=state(t,pins,names);
        [out addObject:@{@"as_of":now?@"now":@"2018-11-29", @"before":before,
                         @"after":after,@"chain":labels(chain,pins,names),
                         @"passed":@(ok),@"error":@(error?CFErrorGetCode(error):0)}];
        if(error) CFRelease(error);
        CFRelease(t);
    }
    // 대조 실험에서는 일반 X.509 정책과 Apple 공개 중간 인증서 한 장만 전달한다.
    id wwdr=readCert(@"public/AppleWWDRCAG3.cer",@"dcf21878c77f4198e4b4614f03d696d89c66c66008d4244e1b99161aac91601f");
    NSArray *refPins=@[@"dcf21878c77f4198e4b4614f03d696d89c66c66008d4244e1b99161aac91601f",
                       @"b0b1730ecbc7ff4505142c49f1295e6eda6bcaed7e2c68c5be91b5a11001f024"];
    NSArray *refNames=@[@"WWDR-G3",@"Apple Root CA"];
    NSMutableArray *ctrl=[NSMutableArray array];
    for (int kc=0;kc<2;kc++) {
        NSArray *policies=@[CFBridgingRelease(SecPolicyCreateBasicX509()),
            CFBridgingRelease(SecPolicyCreateRevocation(kSecRevocationUseAnyAvailableMethod | kSecRevocationNetworkAccessDisabled))];
        SecTrustRef t=NULL;
        check(SecTrustCreateWithCertificates((__bridge CFArrayRef)@[wwdr],(__bridge CFArrayRef)policies,&t)==0 && t);
        if(!kc) check(SecTrustSetKeychainsAllowed(t,false)==0);
        check(SecTrustSetNetworkFetchAllowed(t,false)==0);
        NSDictionary *before=state(t,refPins,refNames);
        check([before[@"keychains"] boolValue]==(kc!=0));
        CFErrorRef error=NULL;
        BOOL ok=SecTrustEvaluateWithError(t,&error);
        NSArray *chain=CFBridgingRelease(SecTrustCopyCertificateChain(t));
        check(chain.count>0);
        [ctrl addObject:@{@"before":before,@"after":state(t,refPins,refNames),
                          @"chain":labels(chain,refPins,refNames),@"passed":@(ok),
                          @"error":@(error?CFErrorGetCode(error):0)}];
        if(error) CFRelease(error);
        CFRelease(t);
    }
    NSData *json=[NSJSONSerialization dataWithJSONObject:@{@"apple_anchors":roots,@"evaluations":out,@"basic_control":ctrl} options:0 error:nil];
    check(json!=nil);
    fwrite(json.bytes,1,json.length,stdout);
 }
 return 0;
}
