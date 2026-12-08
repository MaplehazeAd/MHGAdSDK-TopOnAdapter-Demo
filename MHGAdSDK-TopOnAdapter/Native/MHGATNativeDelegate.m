#import "MHGATNativeDelegate.h"
#import "MHGATNetworkNativeAd.h"

#import <MHGAdSDK/MHGNativeAdView.h>

@implementation MHGATNativeDelegate

#pragma mark - Load Success

- (void)nativeAdDidLoad:(MHGNativeAd *)nativeAd
            placementID:(NSString *)placementID
         nativeAdModels:(NSArray<MHGNativeAdModel *> *)nativeAdModels {

    NSLog(@"[MHGATNativeDelegate] didLoad delegate=%p nativeAd=%p placementID=%@ count=%lu",
          self,
          nativeAd,
          placementID,
          (unsigned long)nativeAdModels.count);

    if (nativeAdModels.count == 0) {

        NSError *error = [NSError errorWithDomain:@"MHGNativeAd"
                                             code:-2
                                         userInfo:@{
            NSLocalizedDescriptionKey: @"Native ad no fill"
        }];

        [self.adStatusBridge atOnAdLoadFailed:error adExtra:nil];
        return;
    }

    // 保存当前请求的 Model，仅供当前 Delegate 使用
    self.models = [nativeAdModels copy];

    NSMutableArray<MHGATNetworkNativeAd *> *nativeAdArray =
        [NSMutableArray arrayWithCapacity:nativeAdModels.count];

    [nativeAdModels enumerateObjectsUsingBlock:^(MHGNativeAdModel * _Nonnull model,
                                                  NSUInteger idx,
                                                  BOOL * _Nonnull stop) {

        MHGATNetworkNativeAd *nativeObject =
            [[MHGATNetworkNativeAd alloc] init];

        // 广告素材
        nativeObject.title = model.title ?: @"";
        nativeObject.mainText = model.description ?: @"";
        nativeObject.ctaText = model.actionText ?: @"";

        nativeObject.iconUrl = model.iconURL ?: @"";
        nativeObject.imageUrl = model.imageURL ?: @"";

        nativeObject.mainImageWidth = (CGFloat)model.imageWidth;
        nativeObject.mainImageHeight = (CGFloat)model.imageHeight;

        nativeObject.isVideoContents = model.isVideoAd;

        // 关联当前 MHAdSDK 对象
        nativeObject.mhgNativeAd = nativeAd;
        nativeObject.mhgNativeAdModel = model;

        // 每条广告独立创建自己的 NativeAdView
        MHGNativeAdView *adView = [[MHGNativeAdView alloc] init];
        adView.nativeAdModel = model;

        nativeObject.mhgNativeAdView = adView;

        // 保留 Delegate，确保广告展示期间事件回调仍然有效
        nativeObject.mhgNativeDelegate = self;

        // 保留原始 Model
        nativeObject.networkNativeAdProduct = model;

        [nativeAdArray addObject:nativeObject];

        NSLog(@"[MHGATNativeDelegate] create object index=%lu object=%p model=%p nativeAd=%p",
              (unsigned long)idx,
              nativeObject,
              model,
              nativeAd);
    }];

    // 每个 Model 单独回传，保留你之前的单条 eCPM 信息
    [nativeAdArray enumerateObjectsUsingBlock:^(MHGATNetworkNativeAd * _Nonnull nativeObject,
                                                 NSUInteger idx,
                                                 BOOL * _Nonnull stop) {

        MHGNativeAdModel *model = nativeObject.mhgNativeAdModel;

        NSString *ecpm = model.ecpm ?: @"0";

        if (ecpm.doubleValue < 0) {
            ecpm = @"0";
        }

        NSDictionary *adExtra = @{
            ATAdSendC2SBidPriceKey: ecpm,
            ATAdSendC2SCurrencyTypeKey: @(ATBiddingCurrencyTypeUS),
            ATAdSendC2SBidInfoKey: @{
                @"modelIndex": @(idx)
            }
        };

        NSLog(@"[MHGATNativeDelegate] report index=%lu object=%p model=%p ecpm=%@",
              (unsigned long)idx,
              nativeObject,
              model,
              ecpm);

        [self.adStatusBridge atOnNativeAdLoadedArray:@[nativeObject]
                                             adExtra:adExtra];
    }];
}

#pragma mark - Load Failed

- (void)nativeAdLoadFailed:(MHGNativeAd *)nativeAd
               placementID:(NSString *)placementID
                 errorCode:(NSInteger)errorCode
              errorMessage:(NSString *)errorMessage {

    NSLog(@"[MHGATNativeDelegate] loadFailed delegate=%p nativeAd=%p placementID=%@ code=%ld message=%@",
          self,
          nativeAd,
          placementID,
          (long)errorCode,
          errorMessage);

    NSError *error = [NSError errorWithDomain:@"MHGNativeAd"
                                         code:errorCode
                                     userInfo:@{
        NSLocalizedDescriptionKey: errorMessage ?: @"Unknown error"
    }];

    [self.adStatusBridge atOnAdLoadFailed:error adExtra:nil];
}

#pragma mark - Show

- (void)nativeAdDidAppear:(MHGNativeAd *)nativeAd
              placementID:(NSString *)placementID
                   adView:(MHGNativeAdView *)adView
            nativeAdModel:(MHGNativeAdModel *)nativeAdModel {

    [self.adStatusBridge atOnAdShow:nil];
}

#pragma mark - Click

- (void)nativeAdDidClick:(MHGNativeAd *)nativeAd
             placementID:(NSString *)placementID
                  adView:(MHGNativeAdView *)adView
           nativeAdModel:(MHGNativeAdModel *)nativeAdModel {

    [self.adStatusBridge atOnAdClick:nil];
}

#pragma mark - Video

- (void)nativeAdPlayStart:(MHGNativeAd *)nativeAd
              placementID:(NSString *)placementID
                   adView:(MHGNativeAdView *)adView
            nativeAdModel:(MHGNativeAdModel *)nativeAdModel {

    [self.adStatusBridge atOnAdVideoStart:nil];
}

- (void)nativeAdPlayFinish:(MHGNativeAd *)nativeAd
               placementID:(NSString *)placementID
                    adView:(MHGNativeAdView *)adView
             nativeAdModel:(MHGNativeAdModel *)nativeAdModel {

    [self.adStatusBridge atOnAdVideoEnd:nil];
}

#pragma mark - Detail

- (void)nativeAdDetailViewDidAppear:(MHGNativeAd *)nativeAd
                        placementID:(NSString *)placementID
                             adView:(MHGNativeAdView *)adView
                      nativeAdModel:(MHGNativeAdModel *)nativeAdModel {

    [self.adStatusBridge atOnAdDetailWillShow:nil];
}

- (void)nativeAdDetailViewDidClose:(MHGNativeAd *)nativeAd
                       placementID:(NSString *)placementID
                            adView:(MHGNativeAdView *)adView
                     nativeAdModel:(MHGNativeAdModel *)nativeAdModel {

    [self.adStatusBridge atOnAdDetailClosed:nil];
}

@end
