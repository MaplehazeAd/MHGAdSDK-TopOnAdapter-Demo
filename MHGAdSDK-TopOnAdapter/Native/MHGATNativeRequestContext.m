
#import "MHGATNativeRequestContext.h"

@implementation MHGATNativeRequestContext

- (instancetype)initWithPlacementID:(NSString *)placementID {
    self = [super init];
    if (self) {
        _requestID = NSUUID.UUID.UUIDString;
        _placementID = [placementID copy] ?: @"";
        _didLoad = NO;
        _didFail = NO;
        _bidResultHandled = NO;
    }
    return self;
}

@end
