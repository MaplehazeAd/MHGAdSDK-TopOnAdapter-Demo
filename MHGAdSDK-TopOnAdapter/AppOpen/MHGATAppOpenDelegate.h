//
//  MHGATAppOpenDelegate.h
//  MHGAdSDK-AnyThinkAdapter
//

#import <AnyThinkSDK/AnyThinkSDK.h>
#import <MHGAdSDK/MHGAppOpenAd.h>

NS_ASSUME_NONNULL_BEGIN

@interface MHGATAppOpenDelegate : NSObject <MHGAppOpenAdDelegete>

@property (nonatomic, strong) ATSplashAdStatusBridge *adStatusBridge;

@end

NS_ASSUME_NONNULL_END
