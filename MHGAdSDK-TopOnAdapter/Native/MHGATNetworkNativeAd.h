#import <AnyThinkSDK/AnyThinkSDK.h>

@class MHGNativeAd;
@class MHGNativeAdModel;
@class MHGNativeAdView;
@class MHGATNativeDelegate;

NS_ASSUME_NONNULL_BEGIN

@interface MHGATNetworkNativeAd : ATCustomNetworkNativeAd

/// MHAdSDK 广告对象
@property (nonatomic, strong) MHGNativeAd *mhgNativeAd;

/// 当前广告素材 Model
@property (nonatomic, strong) MHGNativeAdModel *mhgNativeAdModel;

/// 当前广告的 NativeAdView
@property (nonatomic, strong) MHGNativeAdView *mhgNativeAdView;

/// 保留当前请求的 Delegate
@property (nonatomic, strong) MHGATNativeDelegate *mhgNativeDelegate;

@end

NS_ASSUME_NONNULL_END
