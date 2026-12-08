
//
//  MHNativeRenderAdDisplayViewController.m
//  MHGAdSDKDemo
//
//  Created by Jianheng on 2026/1/9.
//

#import "MHNativeRenderAdDisplayViewController.h"

#import <AnyThinkSDK/ATAdManager.h>
#import <AnyThinkSDK/ATAdManager+Native.h>

#import <MHGAdSDK/MHGNativeAd.h>
#import <MHGAdSDK/MHGNativeAdView.h>
#import <MHGAdSDK/MHGNativeAdModel.h>

#import "MHGATNetworkNativeAd.h"
#import "UIView+toast.h"
#import "Masonry.h"
#import "UIImageView+WebCache.h"
#import "SelfRenderView.h"

@interface MHNativeRenderAdDisplayViewController ()

/// 当前展示的广告数据
@property (nonatomic, strong) NSMutableArray<MHGNativeAdModel *> *adArray;

/// 当前 TopOn Offer
@property (nonatomic, strong) ATNativeAdOffer *nativeAdOffer;

/// 当前 MHAdSDK 广告对象
@property (nonatomic, strong) MHGNativeAd *nativeAd;

/// 当前 TopOn 自定义广告对象
@property (nonatomic, strong) MHGATNetworkNativeAd *networkNativeAd;

/// MHAdSDK 广告视图
@property (nonatomic, strong) MHGNativeAdView *nativeAdView;

/// 自渲染视图
@property (nonatomic, strong) SelfRenderView *selfRenderView;

/// 是否已经开始展示
@property (nonatomic, assign) BOOL hasRendered;

- (void)renderNativeAd:(MHGNativeAdModel *)nativeModel;

@end

@implementation MHNativeRenderAdDisplayViewController

#pragma mark - Life Cycle

- (void)viewDidLoad {
    [super viewDidLoad];

    self.adArray = [NSMutableArray array];

    [self prepareSystemUI];
    [self layoutAllSubViews];

    [self loadAd];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
}

- (void)dealloc {
    NSLog(@"[DemoNative] DisplayViewController dealloc");
}

#pragma mark - UI

- (void)prepareSystemUI {

    self.title = @"Display";

    self.view.backgroundColor =
    [UIColor colorWithRed:240/255.0
                    green:240/255.0
                     blue:240/255.0
                    alpha:1.0];

    UIBarButtonItem *backButton =
    [[UIBarButtonItem alloc] initWithTitle:@"Back"
                                     style:UIBarButtonItemStylePlain
                                    target:self
                                    action:@selector(backButtonTapped)];

    backButton.accessibilityIdentifier =
    @"MHNativeViewController_BackButtonItem";

    self.navigationItem.leftBarButtonItem = backButton;
}

- (void)backButtonTapped {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)layoutAllSubViews {
    // 等待广告加载成功后，再创建实际广告视图。
}

#pragma mark - Load Ad

- (void)loadAd {

    [self.adArray removeAllObjects];

    self.nativeAdOffer = nil;
    self.networkNativeAd = nil;
    self.nativeAd = nil;
    self.nativeAdView = nil;
    self.selfRenderView = nil;
    self.hasRendered = NO;

    NSDictionary *extra = @{
        @"MHIsMuted": self.isMuted ? @"1" : @"0",
        @"MHAutoPlayMobileNetwork": self.isAutoPlayMobileNetwork ? @"1" : @"0"
    };

    NSLog(@"[DemoNative] loadAd placementID=%@", self.placementID);

    [[ATAdManager sharedManager] loadADWithPlacementID:self.placementID
                                                 extra:extra
                                              delegate:self];
}

#pragma mark - Get Native Ad

- (void)didFinishLoadingADWithPlacementID:(NSString *)placementID {

    NSLog(@"[DemoNative] didFinishLoading placementID=%@", placementID);

    ATAdManager *manager = [ATAdManager sharedManager];

    // 检查广告缓存
    if (![manager nativeAdReadyForPlacementID:placementID]) {

        NSLog(@"[DemoNative] Native ad cache is empty");

        [self.view makeToast:@"Native ad cache is empty"
                    duration:2.0F
                    position:CSToastPositionTop];

        return;
    }

    // 获取当前广告 Offer
    // 获取 Offer 会消费一条广告缓存
    ATNativeAdOffer *offer =
    [manager getNativeAdOfferWithPlacementID:placementID
                                       scene:@""];

    if (!offer || !offer.nativeAd) {

        NSLog(@"[DemoNative] Native ad offer is nil");

        [self.view makeToast:@"Native ad offer is nil"
                    duration:2.0F
                    position:CSToastPositionTop];

        return;
    }

    self.nativeAdOffer = offer;

    NSLog(@"[DemoNative] offer=%p nativeAd=%p networkFirmID=%ld",
          offer,
          offer.nativeAd,
          (long)offer.networkFirmID);

    // 判断是否为 MHAdSDK 自定义广告对象
    if (![offer.nativeAd isKindOfClass:[MHGATNetworkNativeAd class]]) {

        NSLog(@"[DemoNative] Unexpected native object class=%@",
              NSStringFromClass([offer.nativeAd class]));

        [self.view makeToast:@"Native ad object type mismatch"
                    duration:2.0F
                    position:CSToastPositionTop];

        return;
    }

    MHGATNetworkNativeAd *networkNativeAd =
    (MHGATNetworkNativeAd *)offer.nativeAd;

    self.networkNativeAd = networkNativeAd;

    // 取得 MHAdSDK 对象
    self.nativeAd = networkNativeAd.mhgNativeAd;

    MHGNativeAdModel *nativeModel =
    networkNativeAd.mhgNativeAdModel;

    self.nativeAdView =
    networkNativeAd.mhgNativeAdView;

    if (!self.nativeAd || !nativeModel || !self.nativeAdView) {

        NSLog(@"[DemoNative] Invalid custom object "
              "networkNativeAd=%p nativeAd=%p model=%p adView=%p",
              networkNativeAd,
              self.nativeAd,
              nativeModel,
              self.nativeAdView);

        [self.view makeToast:@"MHNative ad object is incomplete"
                    duration:2.0F
                    position:CSToastPositionTop];

        return;
    }

    // 设置当前控制器
    self.nativeAd.rootController = self;

    NSLog(@"[DemoNative] Current ad information:");
    NSLog(@"[DemoNative] networkNativeAd=%p", networkNativeAd);
    NSLog(@"[DemoNative] nativeAd=%p", self.nativeAd);
    NSLog(@"[DemoNative] nativeModel=%p", nativeModel);
    NSLog(@"[DemoNative] nativeAdView=%p", self.nativeAdView);
    NSLog(@"[DemoNative] title=%@", nativeModel.title);
    NSLog(@"[DemoNative] ecpm=%@", nativeModel.ecpm);

    [self.view makeToast:@"Native ad loaded!"
                duration:2.0F
                position:CSToastPositionBottom];

    // 渲染广告
    [self renderNativeAd:nativeModel];
}

#pragma mark - Render Native Ad

- (void)renderNativeAd:(MHGNativeAdModel *)nativeModel {

    if (self.hasRendered) {
        NSLog(@"[DemoNative] Already rendered");
        return;
    }

    if (!nativeModel || !self.nativeAd || !self.nativeAdView) {
        NSLog(@"[DemoNative] Render failed: invalid parameters");
        return;
    }

    self.hasRendered = YES;

    [self.adArray addObject:nativeModel];

    // eCPM
    NSString *nativeEcpm = nativeModel.ecpm ?: @"0";

    NSLog(@"[DemoNative] Render nativeModel=%p ecpm=%@",
          nativeModel,
          nativeEcpm);

    [self.view makeToast:
     [NSString stringWithFormat:@"Current ad eCPM: %@", nativeEcpm]
                duration:2.0F
                position:CSToastPositionCenter];

    // 创建自渲染视图
    SelfRenderView *renderView = [[SelfRenderView alloc] init];

    self.selfRenderView = renderView;

    renderView.titleLabel.text = nativeModel.title ?: @"";
    renderView.textLabel.text = nativeModel.description ?: @"";
    renderView.ctaLabel.text = nativeModel.actionText ?: @"";

    // 获取 MHAdSDK MediaView
    renderView.mediaView = [self.nativeAdView getMediaView];

    // 加载图标
    if (nativeModel.iconURL.length > 0) {

        [renderView.iconImageView
         sd_setImageWithURL:[NSURL URLWithString:nativeModel.iconURL]];
    }

    // 加载主图
    if (nativeModel.imageURL.length > 0) {

        [renderView.mainImageView
         sd_setImageWithURL:[NSURL URLWithString:nativeModel.imageURL]];
    }

    // 配置原生广告素材
    MHGNativePrepareInfo *info =
    [MHGNativePrepareInfo loadPrepareInfo:
     ^(MHGNativePrepareInfo *prepareInfo) {

        prepareInfo.textLabel = renderView.textLabel;
        prepareInfo.advertiserLabel = renderView.advertiserLabel;
        prepareInfo.titleLabel = renderView.titleLabel;
        prepareInfo.ratingLabel = renderView.ratingLabel;
        prepareInfo.iconImageView = renderView.iconImageView;
        prepareInfo.mainImageView = renderView.mainImageView;
        prepareInfo.ctaLabel = renderView.ctaLabel;
        prepareInfo.dislikeButton = renderView.dislikeButton;
        prepareInfo.mediaView = renderView.mediaView;
    }];

    [self.nativeAdView prepareWithNativePrepareInfo:info];

    // MHAdSDK 原生渲染
    [self.nativeAd rendererWithRenderView:renderView
                             nativeADView:self.nativeAdView];

    // 添加广告视图
    [self.view addSubview:self.nativeAdView];

    [self.nativeAdView mas_remakeConstraints:^(MASConstraintMaker *make) {

        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(10);
        make.left.right.equalTo(self.view);
        make.height.mas_equalTo(400);
    }];

    
    NSLog(@"After addSubview:");
    NSLog(@"renderView.superview = %@", renderView.superview);
    NSLog(@"titleLabel.superview = %@", renderView.titleLabel.superview);

    
    NSLog(@"[Demo] renderView.superview = %@", renderView.superview);
    NSLog(@"[Demo] gadView.subviews = %@", ((UIView *)self.nativeAdView).subviews);

    // 注册广告点击区域
    NSMutableArray<UIView *> *clickableViews = [NSMutableArray array];

    if (renderView.titleLabel) {
        [clickableViews addObject:renderView.titleLabel];
    }

    if (renderView.textLabel) {
        [clickableViews addObject:renderView.textLabel];
    }

    if (renderView.ctaLabel) {
        [clickableViews addObject:renderView.ctaLabel];
    }

    if (renderView.iconImageView) {
        [clickableViews addObject:renderView.iconImageView];
    }

    if (renderView.mainImageView) {
        [clickableViews addObject:renderView.mainImageView];
    }

    if (renderView.mediaView) {
        [clickableViews addObject:renderView.mediaView];
    }

    NSLog(@"[DemoNative] register clickable views count=%lu",
          (unsigned long)clickableViews.count);

    [clickableViews addObjectsFromArray:@[
        renderView.titleLabel,
        renderView.textLabel,
        renderView.ctaLabel,
        renderView.advertiserLabel,
        renderView.ratingLabel,
        renderView.iconImageView,
        renderView.mainImageView
    ]];
    
    [self.nativeAdView registerClickableViewArray:clickableViews];

    NSLog(@"[DemoNative] Render completed");
}

#pragma mark - Load Failed

- (void)didFailToLoadADWithPlacementID:(NSString *)placementID
                                 error:(NSError *)error {

    [self.adArray removeAllObjects];

    NSLog(@"[DemoNative] Load failed placementID=%@ code=%ld reason=%@",
          placementID,
          (long)error.code,
          error.localizedDescription);

    NSString *toastMessage =
    [NSString stringWithFormat:@"Native ad load failed, code: %ld - %@",
     (long)error.code,
     error.localizedDescription ?: @"Unknown"];

    [self.view makeToast:toastMessage
                duration:2.0F
                position:CSToastPositionCenter];
}


@end
