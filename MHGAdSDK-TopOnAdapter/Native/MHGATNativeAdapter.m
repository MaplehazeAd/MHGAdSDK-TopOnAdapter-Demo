#import "MHGATNativeAdapter.h"
#import "MHGATNativeDelegate.h"

#import <MHGAdSDK/MHGNativeAd.h>
#import <MHGAdSDK/MHGNativeAdModel.h>

@interface MHGATNativeAdapter ()

/// 当前请求的 MHAdSDK 广告对象
@property (nonatomic, strong) MHGNativeAd *nativeAd;

/// 当前请求的 Delegate
@property (nonatomic, strong) MHGATNativeDelegate *nativeDelegate;

@end

@implementation MHGATNativeAdapter

@synthesize adStatusBridge = _adStatusBridge;

#pragma mark - Load

- (void)loadADWithArgument:(ATAdMediationArgument *)argument {

    NSLog(@"[MHGATNativeAdapter] loadADWithArgument adapter=%p", self);

    NSDictionary *serverContentDic = argument.serverContentDic ?: @{};

    NSString *placementID = serverContentDic[@"slot_id"];

    if (![placementID isKindOfClass:NSString.class] || placementID.length == 0) {
        placementID = serverContentDic[@"placement_id"];
    }

    if (![placementID isKindOfClass:NSString.class] || placementID.length == 0) {

        NSError *error = [NSError errorWithDomain:@"MHGATNativeAdapter"
                                             code:100100
                                         userInfo:@{
            NSLocalizedDescriptionKey: @"Native placementID is empty"
        }];

        [self.adStatusBridge atOnAdLoadFailed:error adExtra:nil];
        return;
    }

    // 每次请求创建独立 Delegate
    MHGATNativeDelegate *delegate = [[MHGATNativeDelegate alloc] init];
    delegate.adStatusBridge = self.adStatusBridge;
    delegate.adMediationArgument = argument;

    // 每次请求创建独立 NativeAd
    MHGNativeAdConfiguration *configuration =
        [[MHGNativeAdConfiguration alloc] init];

    configuration.placementID = placementID;

    NSString *muteStr = argument.localInfoDic[@"MHIsMuted"];
    configuration.isMuted = muteStr ? [muteStr boolValue] : YES;

    NSString *autoPlayStr = argument.localInfoDic[@"MHAutoPlayMobileNetwork"];
    configuration.isVideoAutoPlayWithMobileNetwork =
        autoPlayStr ? [autoPlayStr boolValue] : NO;

    MHGNativeAd *nativeAd =
        [[MHGNativeAd alloc] initWithConfiguration:configuration];

    nativeAd.delegate = delegate;

    // Adapter 持有当前请求对象，保证异步加载期间不释放
    self.nativeDelegate = delegate;
    self.nativeAd = nativeAd;

    NSLog(@"[MHGATNativeAdapter] start request adapter=%p delegate=%p nativeAd=%p placementID=%@",
          self,
          delegate,
          nativeAd,
          placementID);

    [nativeAd loadAd];
}

#pragma mark - C2S Bidding

- (void)didReceiveBidResult:(ATBidWinLossResult *)result {

    NSLog(@"[MHGATNativeAdapter] didReceiveBidResult type=%ld winPrice=%@ secondPrice=%@",
          (long)result.bidResultType,
          result.winPrice,
          result.secondPrice);

    // 不再从全局静态缓存获取 Model
    NSArray<MHGNativeAdModel *> *models = self.nativeDelegate.models;

    if (models.count == 0) {
        NSLog(@"[MHGATNativeAdapter] bid result ignored: no current models");
        return;
    }

    NSInteger modelIndex = [result.userInfoDic[@"modelIndex"] integerValue];

    if (modelIndex < 0 || modelIndex >= (NSInteger)models.count) {
        modelIndex = 0;
    }

    MHGNativeAdModel *model = models[modelIndex];

    if (result.bidResultType == ATBidWinLossResultTypeWin) {

        [model sendWinNotification:result.winPrice];

    } else {

        [model sendLossNotification:result.secondPrice
                             reason:MHBiddingLossReasonLowPrice];
    }
}

@end
