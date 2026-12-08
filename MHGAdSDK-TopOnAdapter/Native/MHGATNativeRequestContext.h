
#import <Foundation/Foundation.h>
#import <AnyThinkSDK/AnyThinkSDK.h>
#import <MHGAdSDK/MHGNativeAd.h>
#import <MHGAdSDK/MHGNativeAdModel.h>

@class MHGATNativeDelegate;

NS_ASSUME_NONNULL_BEGIN

/// 单次 TopOn Native 请求的资源上下文
@interface MHGATNativeRequestContext : NSObject

@property (nonatomic, copy, readonly) NSString *requestID;
@property (nonatomic, copy) NSString *placementID;

/// 当前请求的广告对象，由 Context 强持有
@property (nonatomic, strong, nullable) MHGNativeAd *nativeAd;

/// Delegate 由 Context 强持有，Delegate 对 Context 使用 weak
@property (nonatomic, strong, nullable) MHGATNativeDelegate *nativeDelegate;

/// 当前请求对应的 TopOn Bridge
@property (nonatomic, strong, nullable) ATNativeAdStatusBridge *adStatusBridge;

/// 本次请求返回的原始 Model
@property (nonatomic, copy, nullable) NSArray<MHGNativeAdModel *> *nativeAdModels;

/// 请求状态
@property (nonatomic, assign) BOOL didLoad;
@property (nonatomic, assign) BOOL didFail;
@property (nonatomic, assign) BOOL bidResultHandled;

/// 加载失败后通知 Adapter 清理待竞价上下文
@property (nonatomic, copy, nullable) void (^loadFailureHandler)(MHGATNativeRequestContext *context);

- (instancetype)initWithPlacementID:(NSString *)placementID;

@end

NS_ASSUME_NONNULL_END

