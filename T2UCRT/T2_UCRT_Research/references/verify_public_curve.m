// 인증서 DER 배열의 공개키만 읽고 개수만 반환한다. 표준 입력은 DER의 Base64 문자열을 담은 JSON 배열이다.
#import <Foundation/Foundation.h>
#import <Security/Security.h>
#include <stdio.h>
int main(void) {
    @autoreleasepool {
        NSData *input = [[NSFileHandle fileHandleWithStandardInput] readDataToEndOfFile];
        NSArray *records = [NSJSONSerialization JSONObjectWithData:input options:0 error:nil];
        if (![records isKindOfClass:NSArray.class]) return 1;
        int parsed = 0, pub = 0, curve256 = 0, uncompressed65 = 0;
        for (NSString *body in records) {
            @autoreleasepool {
                NSData *der = [[NSData alloc] initWithBase64EncodedString:body options:0];
                SecCertificateRef cert = der ? SecCertificateCreateWithData(NULL,(__bridge CFDataRef)der) : NULL;
                if (!cert) continue;
                parsed++;
                SecKeyRef key = SecCertificateCopyKey(cert);
                CFRelease(cert);
                if (!key) continue;
                NSDictionary *attrs = CFBridgingRelease(SecKeyCopyAttributes(key));
                if ([attrs[(__bridge NSString *)kSecAttrKeyClass] isEqual:(__bridge id)kSecAttrKeyClassPublic]) {
                    pub++;
                    if ([attrs[(__bridge NSString *)kSecAttrKeyType] isEqual:(__bridge id)kSecAttrKeyTypeECSECPrimeRandom]
                        && [attrs[(__bridge NSString *)kSecAttrKeySizeInBits] integerValue] == 256) {
                        curve256++;
                        NSData *point = CFBridgingRelease(SecKeyCopyExternalRepresentation(key,NULL));
                        if (point.length == 65 && ((const unsigned char *)point.bytes)[0] == 4) uncompressed65++;
                    }
                }
                CFRelease(key);
            }
        }
        printf("{\"parsed\":%d,\"publicKeys\":%d,\"ec256\":%d,\"uncompressed65\":%d}\n",parsed,pub,curve256,uncompressed65);
    }
    return 0;
}
