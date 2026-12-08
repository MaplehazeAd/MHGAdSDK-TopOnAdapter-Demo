//
//  MHRewardVideoViewController.m
//  MHGAdSDKDemo
//
//  Created by guojianheng on 2024/11/12.
//

#import "MHRewardVideoViewController.h"
#import "MHCommonTableViewCell.h"
#import "Masonry.h"
#import "MHCommonCellModel.h"
#import <AnyThinkSDK/ATAdManager.h>
#import <AnyThinkSDK/ATAdManager+RewardedVideo.h>
#import <AnyThinkSDK/ATRewardedVideoDelegate.h>
#import "UIView+toast.h"

@interface MHRewardVideoViewController () <UITableViewDelegate, UITableViewDataSource, MHCommonTableViewCellDelegate, ATRewardedVideoDelegate>

@property (nonatomic, strong) UITableView *rewardTableView;
@property (nonatomic, strong) NSMutableArray *dataArray;
@property (nonatomic, copy) NSString *placementID;
@property (nonatomic, assign) BOOL isMuted;

@end

@implementation MHRewardVideoViewController

- (UITableView *)rewardTableView {
    if (!_rewardTableView) {
        _rewardTableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleGrouped];
        _rewardTableView.backgroundColor = [UIColor clearColor];
        _rewardTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _rewardTableView.sectionFooterHeight = 0;
        _rewardTableView.delegate = self;
        _rewardTableView.dataSource = self;
        [_rewardTableView registerClass:[MHCommonTableViewCell class] forCellReuseIdentifier:@"MHCommonTableViewCell"];
    }
    return _rewardTableView;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.isMuted = YES;
    self.title = @"Rewarded Video Ad";
    self.view.backgroundColor = [UIColor whiteColor];

    UIBarButtonItem *backButton = [[UIBarButtonItem alloc] initWithTitle:@"Back"
                                                                   style:UIBarButtonItemStylePlain
                                                                  target:self
                                                                  action:@selector(backButtonTapped)];
    backButton.accessibilityIdentifier = @"MHRewardVideoViewController_BackButtonItem";
    self.navigationItem.leftBarButtonItem = backButton;

    [self addTapGestureToDismissKeyboard];
    [self getData];
    [self layoutAllSubviews];
}

- (void)dealloc {
    NSLog(@"MHRewardVideoViewController dealloc");
}

- (void)backButtonTapped {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)addTapGestureToDismissKeyboard {
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTap:)];
    tapGesture.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:tapGesture];
}

- (void)handleTap:(UITapGestureRecognizer *)gesture {
    [self.view endEditing:YES];
}

- (void)getData {
    self.dataArray = [NSMutableArray array];
    NSMutableArray *configArray = [NSMutableArray array];

    MHCommonCellModel *idModel = [[MHCommonCellModel alloc] init];
    idModel.cellType = MHCommonCellTypeTextField;
    idModel.title = @"Placement id";
    idModel.content = @"n6a8d574d150b2";
    self.placementID = idModel.content;
    [configArray addObject:idModel];

    MHCommonCellModel *muteConfigModel = [[MHCommonCellModel alloc] init];
    muteConfigModel.cellType = MHCommonCellTypeSwitch;
    muteConfigModel.title = @"Muted";
    muteConfigModel.isSelect = self.isMuted;
    [configArray addObject:muteConfigModel];
    [self.dataArray addObject:configArray];

    MHCommonCellModel *requestModel = [[MHCommonCellModel alloc] init];
    requestModel.cellType = MHCommonCellTypeButton;
    requestModel.title = @"Load Ad";
    NSArray *buttonArray = @[requestModel];
    [self.dataArray addObject:buttonArray];
}

- (void)layoutAllSubviews {
    [self.view addSubview:self.rewardTableView];
    [self.rewardTableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.leading.width.bottom.equalTo(self.view);
    }];
    [self.rewardTableView reloadData];
}

#pragma mark ----- UITableViewDelegate && UITableViewDataSource -----

- (nonnull UITableViewCell *)tableView:(nonnull UITableView *)tableView cellForRowAtIndexPath:(nonnull NSIndexPath *)indexPath {
    static NSString *cellIdentifier = @"MHMainTableViewCell";
    MHCommonTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (!cell) {
        cell = [[MHCommonTableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIdentifier];
    }

    cell.indexPath = indexPath;
    cell.delegate = self;

    MHCommonCellModel *model = self.dataArray[indexPath.section][indexPath.row];
    [cell setCell:model];
    return cell;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.dataArray.count;
}

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    NSArray *sectionArray = self.dataArray[section];
    return sectionArray.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 4) {
        return 60;
    }
    return 42;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 30;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return 0;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (section == 0) {
        return @"Options";
    } else {
        return @" ";
    }
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:NO];
}

#pragma mark ----- MHCommonTableViewCellDelegate -----

- (void)mhCommonTableViewCellButtonDidClick:(NSIndexPath *_Nullable)indexPath {
    // Load rewarded video via TopOn; pass mute config via extra
    NSDictionary *extra = @{
        @"MHIsMuted": self.isMuted ? @"1" : @"0"
    };
    [[ATAdManager sharedManager] loadADWithPlacementID:self.placementID
                                                 extra:extra
                                              delegate:self];
}

- (void)mhCommonTableViewCellCheckBoxDidClick:(NSIndexPath *_Nullable)indexPath isSelect:(BOOL)isSelect {}

- (void)mhCommonTableViewCellSwitchDidClick:(NSIndexPath *_Nullable)indexPath isOpen:(BOOL)isOpen {
    MHCommonCellModel *model = self.dataArray[indexPath.section][indexPath.row];
    NSString *title = model.title;
    if ([title isEqualToString:@"Muted"]) {
        self.isMuted = isOpen;
    }
}

- (void)mhCommonTableViewCellTextFieldValueChanged:(NSIndexPath *_Nullable)indexPath text:(NSString *)text {
    self.placementID = text;
}

#pragma mark ----- ATRewardedVideoDelegate -----

/// Load succeeded — show immediately
- (void)didFinishLoadingADWithPlacementID:(NSString *)placementID {
    NSLog(@"RewardedVideo didFinishLoadingADWithPlacementID: %@", placementID);
    [[ATAdManager sharedManager] showRewardedVideoWithPlacementID:placementID
                                                inViewController:self
                                                        delegate:self];
}

/// Load failed
- (void)didFailToLoadADWithPlacementID:(NSString *)placementID error:(NSError *)error {
    NSString *errorMsg = [NSString stringWithFormat:@"RV load failed: %ld - %@", (long)error.code, error.localizedDescription];
    [[UIApplication sharedApplication].keyWindow.rootViewController.view makeToast:errorMsg duration:2.0F position:CSToastPositionCenter];
}

/// Playback started
- (void)rewardedVideoDidStartPlayingForPlacementID:(NSString *)placementID extra:(NSDictionary *)extra {
    NSLog(@"RewardedVideo didStartPlaying");
    [[UIApplication sharedApplication].keyWindow.rootViewController.view makeToast:@"Rewarded video started playing" duration:2.0F position:CSToastPositionTop];
}

/// Playback ended
- (void)rewardedVideoDidEndPlayingForPlacementID:(NSString *)placementID extra:(NSDictionary *)extra {
    NSLog(@"RewardedVideo didEndPlaying");
    [[UIApplication sharedApplication].keyWindow makeToast:@"Rewarded video playback ended" duration:2.0F position:CSToastPositionTop];
}

/// Clicked
- (void)rewardedVideoDidClickForPlacementID:(NSString *)placementID extra:(NSDictionary *)extra {
    NSLog(@"RewardedVideo didClick");
    [[UIApplication sharedApplication].keyWindow makeToast:@"Rewarded video clicked" duration:2.0F position:CSToastPositionCenter];
}

/// Closed (rewarded indicates whether the reward should be granted)
- (void)rewardedVideoDidCloseForPlacementID:(NSString *)placementID rewarded:(BOOL)rewarded extra:(NSDictionary *)extra {
    NSLog(@"RewardedVideo didClose rewarded=%d", rewarded);
    [[UIApplication sharedApplication].keyWindow makeToast:@"Rewarded video closed" duration:2.0F position:CSToastPositionTop];
}

/// Reward granted
- (void)rewardedVideoDidRewardSuccessForPlacemenID:(NSString *)placementID extra:(NSDictionary *)extra {
    NSLog(@"RewardedVideo didRewardSuccess");
    [self.view makeToast:@"Reward granted!" duration:2.0F position:CSToastPositionTop];
}

/// Show failed
- (void)rewardedVideoDidFailToPlayForPlacementID:(NSString *)placementID error:(NSError *)error extra:(NSDictionary *)extra {
    NSLog(@"RewardedVideo didFailToPlay: %@", error);
    [self.view makeToast:[NSString stringWithFormat:@"Show failed: %@", error.localizedDescription] duration:2.0F position:CSToastPositionCenter];
}

@end
