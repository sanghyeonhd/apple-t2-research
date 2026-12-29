// 프로젝트 디렉터리에서 볼륨의 읽기 전용 속성을 확인한다.
// 인증서, Keybag, 개인키, 사용자 식별값은 조회하지 않는다.
#import <Foundation/Foundation.h>
#include <stdio.h>

int main(void) {
    @autoreleasepool {
        NSString *project = NSFileManager.defaultManager.currentDirectoryPath;
        NSArray *paths = @[@"/", project, [project stringByAppendingPathComponent:@"README.md"]];
        NSArray *labels = @[@"boot_root", @"project_directory", @"project_readme"];
        NSArray *keys = @[NSURLVolumeSupportsFileProtectionKey, NSURLVolumeIsLocalKey,
                          NSURLVolumeIsInternalKey, NSURLVolumeSupportsPersistentIDsKey,
                          NSURLIsRegularFileKey];
        NSMutableArray *rows = [NSMutableArray array];
        for (NSUInteger i=0; i<paths.count; ++i) {
            NSURL *url = [NSURL fileURLWithPath:paths[i]];
            NSMutableDictionary *row = [@{@"scope":labels[i]} mutableCopy];
            for (NSString *key in keys) {
                id value = nil;
                if (![url getResourceValue:&value forKey:key error:nil] ||
                    ![value isKindOfClass:NSNumber.class]) return 2;
                row[key] = @([value boolValue]);
            }
            [rows addObject:row];
        }
        NSData *json = [NSJSONSerialization dataWithJSONObject:rows options:NSJSONWritingSortedKeys error:nil];
        if (!json) return 3;
        fwrite(json.bytes, 1, json.length, stdout);
        putchar('\n');
    }
    return 0;
}
