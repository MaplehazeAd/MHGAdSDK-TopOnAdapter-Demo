#import <Foundation/Foundation.h>
#import <AnyThinkSDK/AnyThinkSDK.h>
#import <MHGAdSDK/MHGNativeAd.h>
#import <MHGAdSDK/MHGNativeAdModel.h>

NS_ASSUME_NONNULL_BEGIN

@interface MHGATNativeDelegate : NSObject <MHGNativeAdDelegete>

/// TopOn 状态回调桥接对象
@property (nonatomic, strong) ATNativeAdStatusBridge *adStatusBridge;

/// 当前请求参数
@property (nonatomic, strong, nullable) ATAdMediationArgument *adMediationArgument;

/// 当前请求返回的广告 Model
@property (nonatomic, copy, nullable) NSArray<MHGNativeAdModel *> *models;

@end

NS_ASSUME_NONNULL_END
