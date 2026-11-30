#import "Logger.h"
#import <pthread.h>

@interface BALogger ()
@property (nonatomic, strong) NSString *filePath;
@property (nonatomic, strong) dispatch_queue_t logQueue;
@property (nonatomic, strong) NSDateFormatter *dateFormatter;
@property (nonatomic, strong) NSFileHandle *fileHandle;
@end

@implementation BALogger

+ (instancetype)sharedLogger {
    static BALogger *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[BALogger alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _logQueue = dispatch_queue_create("com.blockads.logger.queue", DISPATCH_QUEUE_SERIAL);
        
        _dateFormatter = [[NSDateFormatter alloc] init];
        _dateFormatter.dateFormat = @"yyyy-MM-dd HH:mm:ss.SSS";
        _dateFormatter.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];

        NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
        NSString *docDir = [paths firstObject];
        _filePath = [docDir stringByAppendingPathComponent:@"block_ads.log"];

        NSFileManager *fm = [NSFileManager defaultManager];
        if (![fm fileExistsAtPath:_filePath]) {
            [fm createFileAtPath:_filePath contents:nil attributes:nil];
        } else {
            // Giới hạn dung lượng file log tối đa 5MB (xoay log)
            NSDictionary *attrs = [fm attributesOfItemAtPath:_filePath error:nil];
            unsigned long long fileSize = [attrs fileSize];
            if (fileSize > 5 * 1024 * 1024) {
                NSString *oldLogPath = [docDir stringByAppendingPathComponent:@"block_ads.log.old"];
                [fm removeItemAtPath:oldLogPath error:nil];
                [fm moveItemAtPath:_filePath toPath:oldLogPath error:nil];
                [fm createFileAtPath:_filePath contents:nil attributes:nil];
            }
        }

        _fileHandle = [NSFileHandle fileHandleForWritingAtPath:_filePath];
        [_fileHandle seekToEndOfFile];

        // Ghi tiêu đề phiên làm việc mới
        NSString *header = [NSString stringWithFormat:@"\n========== [SESSION START: %@] Process: %@ (PID: %d) ==========\n",
                            [_dateFormatter stringFromDate:[NSDate date]],
                            [[NSProcessInfo processInfo] processName],
                            [[NSProcessInfo processInfo] processIdentifier]];
        NSData *headerData = [header dataUsingEncoding:NSUTF8StringEncoding];
        [_fileHandle writeData:headerData];
        if (@available(iOS 13.0, *)) {
            [_fileHandle synchronizeAndReturnError:nil];
        } else {
            [_fileHandle synchronizeFile];
        }
    }
    return self;
}

+ (NSString *)logFilePath {
    return [BALogger sharedLogger].filePath;
}

+ (void)logWithFormat:(NSString *)format, ... {
    if (!format) return;

    va_list args;
    va_start(args, format);
    NSString *message = [[NSString alloc] initWithFormat:format arguments:args];
    va_end(args);

    // Xuất ra NSLog / Console hệ thống
    NSLog(@"[block-ads] %@", message);

    // Ghi vào file Document của ứng dụng
    BALogger *logger = [BALogger sharedLogger];
    dispatch_async(logger.logQueue, ^{
        NSString *timestamp = [logger.dateFormatter stringFromDate:[NSDate date]];
        uint64_t tid = 0;
        pthread_threadid_np(NULL, &tid);

        NSString *line = [NSString stringWithFormat:@"[%@] [T:%llu] %@\n", timestamp, tid, message];
        NSData *data = [line dataUsingEncoding:NSUTF8StringEncoding];

        if (logger.fileHandle && data) {
            [logger.fileHandle writeData:data];
            if (@available(iOS 13.0, *)) {
                [logger.fileHandle synchronizeAndReturnError:nil];
            } else {
                [logger.fileHandle synchronizeFile];
            }
        }
    });
}

- (void)dealloc {
    if (_fileHandle) {
        [_fileHandle closeFile];
        _fileHandle = nil;
    }
}

@end

