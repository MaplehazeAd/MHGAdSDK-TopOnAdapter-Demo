//
//  MHGATAppOpenDelegate.m
//  MHGAdSDK-AnyThinkAdapter
//

#import "MHGATAppOpenDelegate.h"

@implementation MHGATAppOpenDelegate

- (void)AppOpenAdDidLoad:(MHGAppOpenAd *)AppOpenAd placementID:(NSString *)placementID {
    NSLog(@"[MHGAT] %@", NSStringFromSelector(_cmd));
    NSString * ecpm = [AppOpenAd ecpm];
    NSLog(@"[MHGAT] ecpm=%@", ecpm);

    if ([ecpm doubleValue] <= 0) { ecpm = @"0"; }

    NSDictionary *extra = @{
        ATAdSendC2SBidPriceKey: ecpm,
        ATAdSendC2SCurrencyTypeKey: @(ATBiddingCurrencyTypeUS)
    };
    [self.adStatusBridge atOnSplashAdLoadedExtra:extra];
}

- (void)AppOpenAdLoadFailed:(MHGAppOpenAd *)AppOpenAd
                 errorCode:(NSInteger)errorCode
              errorMessage:(NSString *)errorMessage {
    NSLog(@"[MHGAT] %@ errorCode=%ld msg=%@", NSStringFromSelector(_cmd), (long)errorCode, errorMessage);
    NSError *error = [NSError errorWithDomain:@"MHGAppOpenAd"
                                         code:errorCode
                                     userInfo:@{NSLocalizedDescriptionKey: errorMessage ?: @"unknown"}];
    [self.adStatusBridge atOnAdLoadFailed:error adExtra:nil];
}

- (void)AppOpenAdDidAppear:(MHGAppOpenAd *)AppOpenAd placementID:(NSString *)placementID {
    NSLog(@"[MHGAT] %@", NSStringFromSelector(_cmd));
    [self.adStatusBridge atOnAdShow:nil];
}

- (void)AppOpenAdDidClicked:(MHGAppOpenAd *)AppOpenAd placementID:(NSString *)placementID {
    NSLog(@"[MHGAT] %@", NSStringFromSelector(_cmd));
    [self.adStatusBridge atOnAdClick:nil];
}

- (void)AppOpenAdDidDisappear:(MHGAppOpenAd *)AppOpenAd placementID:(NSString *)placementID {
    NSLog(@"[MHGAT] %@", NSStringFromSelector(_cmd));
    [self.adStatusBridge atOnAdClosed:nil];
}

- (void)AppOpenAdDidPresentFullScreen:(MHGAppOpenAd *)AppOpenAd placementID:(NSString *)placementID {
    NSLog(@"[MHGAT] %@", NSStringFromSelector(_cmd));
}

- (void)AppOpenAdDidDismissFullScreen:(MHGAppOpenAd *)AppOpenAd placementID:(NSString *)placementID {
    NSLog(@"[MHGAT] %@", NSStringFromSelector(_cmd));
}

@end
