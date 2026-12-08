#import "MHGATNetworkNativeAd.h"
#import "MHGATNativeDelegate.h"

#import <MHGAdSDK/MHGNativeAd.h>
#import <MHGAdSDK/MHGNativeAdView.h>
#import <MHGAdSDK/MHGNativeAdModel.h>

@implementation MHGATNetworkNativeAd

#pragma mark - Register Clickable Views

- (void)registerClickableViews:(NSArray<UIView *> *)clickableViews
                 withContainer:(UIView *)container
              registerArgument:(ATNativeRegisterArgument *)registerArgument {

    NSLog(@"[MHGATNetworkNativeAd] register object=%p model=%p adView=%p clickableCount=%lu",
          self,
          self.mhgNativeAdModel,
          self.mhgNativeAdView,
          (unsigned long)clickableViews.count);

    if (!self.mhgNativeAdView) {
        NSLog(@"[MHGATNetworkNativeAd] register failed: nativeAdView is nil");
        return;
    }

    [self.mhgNativeAdView registerClickableViewArray:clickableViews];
}

#pragma mark - Native Configuration

- (void)setNativeADConfiguration:(ATNativeAdRenderConfig *)configuration {

    [super setNativeADConfiguration:configuration];

    // 将 TopOn 的展示控制器传递给 MHAdSDK
    self.mhgNativeAd.rootController = configuration.rootViewController;

    NSLog(@"[MHGATNetworkNativeAd] setConfiguration object=%p model=%p rootController=%p",
          self,
          self.mhgNativeAdModel,
          configuration.rootViewController);
}

#pragma mark - Dealloc

- (void)dealloc {

    NSLog(@"[MHGATNetworkNativeAd] dealloc object=%p model=%p nativeAd=%p delegate=%p",
          self,
          self.mhgNativeAdModel,
          self.mhgNativeAd,
          self.mhgNativeDelegate);
}

@end
