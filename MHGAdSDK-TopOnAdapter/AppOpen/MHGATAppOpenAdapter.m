//
//  MHGATAppOpenAdapter.m
//  MHGAdSDK-AnyThinkAdapter
//

#import "MHGATAppOpenAdapter.h"
#import "MHGATAppOpenDelegate.h"
#import <MHGAdSDK/MHGAppOpenAd.h>

@interface MHGATAppOpenAdapter ()

@property (nonatomic, strong) MHGATAppOpenDelegate *appOpenDelegate;
@property (nonatomic, strong) MHGAppOpenAd *appOpenAd;

@end

@implementation MHGATAppOpenAdapter

@synthesize adStatusBridge = _adStatusBridge;

- (MHGATAppOpenDelegate *)appOpenDelegate {
    if (!_appOpenDelegate) {
        _appOpenDelegate = [[MHGATAppOpenDelegate alloc] init];
    }
    _appOpenDelegate.adStatusBridge = self.adStatusBridge;
    return _appOpenDelegate;
}

- (void)loadADWithArgument:(ATAdMediationArgument *)argument {

    NSDictionary *serverContentDic = argument.serverContentDic;

    NSString *placementID = serverContentDic[@"slot_id"];

    if (!placementID.length) {
        placementID = serverContentDic[@"placement_id"];
    }

    self.appOpenAd = [[MHGAppOpenAd alloc] initWithPlacementID:placementID];

    // 使用懒加载方法，确保 Delegate 已创建
    self.appOpenAd.delegate = self.appOpenDelegate;

    CGSize adSize = argument.nativeSize;

    if (adSize.width * adSize.height == 0) {
        adSize = [UIScreen mainScreen].bounds.size;
    }

    self.appOpenAd.viewSize = adSize;

    NSLog(@"[MHGAT] appOpenAd = %@", self.appOpenAd);
    NSLog(@"[MHGAT] delegate = %@", self.appOpenAd.delegate);
    NSLog(@"[MHGAT] adStatusBridge = %@", self.adStatusBridge);

    [self.appOpenAd loadAd];
}

- (void)showSplashAdInWindow:(UIWindow *)window
            inViewController:(UIViewController *)inViewController
                   parameter:(NSDictionary *)parameter {
    [self.appOpenAd showInWindow:window withBottomView:nil skipView:nil];
}

- (BOOL)adReadySplashWithInfo:(NSDictionary *)info {
    return self.appOpenAd != nil;
}

- (void)didReceiveBidResult:(ATBidWinLossResult *)result {
    if (result.bidResultType == ATBidWinLossResultTypeWin && self.appOpenAd) {
        NSString * price = result.winPrice;
        [self.appOpenAd sendWinNotification:price];
    } else if (self.appOpenAd) {
        NSString * price = result.secondPrice;
        [self.appOpenAd sendLossNotification:price reason:MHBiddingLossReasonLowPrice];
    }
}

@end
