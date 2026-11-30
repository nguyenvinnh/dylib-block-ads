#import <Foundation/Foundation.h>

#define BALog(fmt, ...) [BALogger logWithFormat:(fmt), ##__VA_ARGS__]

@interface BALogger : NSObject

+ (instancetype)sharedLogger;
+ (void)logWithFormat:(NSString *)format, ... NS_FORMAT_FUNCTION(1, 2);
+ (NSString *)logFilePath;

@end

