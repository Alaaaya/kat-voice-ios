#import <Foundation/Foundation.h>
NS_ASSUME_NONNULL_BEGIN
@interface KatEngine : NSObject
- (nullable NSData *)synthesize:(NSString *)text modelRoot:(NSString *)root;
@end
NS_ASSUME_NONNULL_END
