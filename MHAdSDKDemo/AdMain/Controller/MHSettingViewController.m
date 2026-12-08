//
//  MHSettingViewController.m
//  MHGAdSDKDemo
//
//  Created by Jianheng on 2025/6/5.
//

#import "MHSettingViewController.h"
#import "Masonry.h"
#import <MHGAdSDK/MHGAdSDK.h>

@interface MHSettingViewController ()

@property (nonatomic, strong) UILabel *toastTitleLabel;
@property (nonatomic, strong) UISwitch *toastSwitch;

@property (nonatomic, strong) UILabel *isDebugLabel;
@property (nonatomic, strong) UISwitch *isDebugSwitch;

@property (nonatomic, strong) UILabel *envLabel;
@property (nonatomic, strong) UISwitch *envSwitch;

@property (nonatomic, strong) UILabel *personalizedLabel;
@property (nonatomic, strong) UISwitch *personalizedSwitch;

@end

@implementation MHSettingViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.view.backgroundColor = [UIColor whiteColor];
    
    [self layoutAllSubViews];
}

- (void)layoutAllSubViews {
    
    
    self.isDebugLabel = [[UILabel alloc] init];
    self.isDebugLabel.text = @"Debug";
    [self.view addSubview:self.isDebugLabel];
    
    [self.isDebugLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(20);
        make.leading.equalTo(self.view.mas_leading).offset(30);
        make.width.mas_equalTo(200);
        make.height.mas_equalTo(30);
    }];
    
    self.isDebugSwitch = [[UISwitch alloc] init];
    self.isDebugSwitch.on = [MHGAdConfiguration sharedConfig].isDebug;
    [self.isDebugSwitch addTarget:self action:@selector(isDebugSwitchDidChange:) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:self.isDebugSwitch];
    [self.isDebugSwitch mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.isDebugLabel);
        make.trailing.equalTo(self.view.mas_trailing).offset(-16);
        make.width.mas_equalTo(64);
        make.height.equalTo(self.isDebugLabel);
    }];
    
    

    // 个性化推荐广告开关（第3项，始终可见）
    self.personalizedLabel = [[UILabel alloc] init];
    self.personalizedLabel.text = @"个性化广告推荐";
    [self.view addSubview:self.personalizedLabel];
    self.personalizedLabel.hidden = YES;
    [self.personalizedLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.isDebugLabel.mas_bottom).offset(12);
        make.leading.equalTo(self.view.mas_leading).offset(30);
        make.width.mas_equalTo(200);
        make.height.mas_equalTo(30);
    }];

    self.personalizedSwitch = [[UISwitch alloc] init];
    self.personalizedSwitch.on = ([MHGAdConfiguration sharedConfig].personalizedState == 0);
    [self.personalizedSwitch addTarget:self action:@selector(personalizedSwitchDidChange:) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:self.personalizedSwitch];
    self.personalizedSwitch.hidden = YES;
    [self.personalizedSwitch mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.personalizedLabel);
        make.trailing.equalTo(self.view.mas_trailing).offset(-16);
        make.width.mas_equalTo(64);
        make.height.equalTo(self.personalizedLabel);
    }];
    
    

    // toast（开发者模式可见）
    self.toastTitleLabel = [[UILabel alloc] init];
    self.toastTitleLabel.text = @"toast switch";
    [self.view addSubview:self.toastTitleLabel];

    [self.toastTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.personalizedLabel.mas_bottom).offset(12);
        make.leading.equalTo(self.view.mas_leading).offset(30);
        make.width.mas_equalTo(200);
        make.height.mas_equalTo(30);
    }];

    self.toastSwitch = [[UISwitch alloc] init];
    self.toastSwitch.on = [MHGAdConfiguration sharedConfig].allowToast;
    [self.toastSwitch addTarget:self action:@selector(toastSwitchDidChange:) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:self.toastSwitch];
    [self.toastSwitch mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.toastTitleLabel);
        make.trailing.equalTo(self.view.mas_trailing).offset(-16);
        make.width.mas_equalTo(64);
        make.height.equalTo(self.toastTitleLabel);
    }];

    self.toastTitleLabel.hidden = YES;
    self.toastSwitch.hidden = YES;

    // 生产环境开关（开发者模式可见）
    self.envLabel = [[UILabel alloc] init];
    self.envLabel.text = @"生产环境开关";
    [self.view addSubview:self.envLabel];

    [self.envLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.toastTitleLabel.mas_bottom).offset(12);
        make.leading.equalTo(self.view.mas_leading).offset(30);
        make.width.mas_equalTo(200);
        make.height.mas_equalTo(30);
    }];

    self.envSwitch = [[UISwitch alloc] init];
    self.envSwitch.on = [MHGAdConfiguration sharedConfig].isReleaseEnv;
    [self.envSwitch addTarget:self action:@selector(envSwitchDidChange:) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:self.envSwitch];
    [self.envSwitch mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.envLabel);
        make.trailing.equalTo(self.view.mas_trailing).offset(-16);
        make.width.mas_equalTo(64);
        make.height.equalTo(self.envLabel);
    }];

    self.envLabel.hidden = YES;
    self.envSwitch.hidden = YES;
    
    
    UILabel * versionLabel = [[UILabel alloc] init];
    versionLabel.text = [NSString stringWithFormat:@"SDK version: %@", [MHGAdManager sharedManager].version];
    versionLabel.userInteractionEnabled = YES;
    UITapGestureRecognizer * tapGR = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(versionLabelTap:)];
    tapGR.numberOfTapsRequired = 5;
    [versionLabel addGestureRecognizer:tapGR];
    [self.view addSubview:versionLabel];
    [versionLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.view);
        make.bottom.equalTo(self.view.mas_bottom).offset(-60);
        make.height.mas_equalTo(30);
        make.width.mas_equalTo(240);
    }];
    
    if ([MHGAdConfiguration sharedConfig].isDeveloperMode) {
        self.toastTitleLabel.hidden = NO;
        self.toastSwitch.hidden = NO;
        self.envLabel.hidden = NO;
        self.envSwitch.hidden = NO;
        self.personalizedLabel.hidden = NO;
        self.personalizedSwitch.hidden = NO;
    } else {
        self.toastTitleLabel.hidden = YES;
        self.toastSwitch.hidden = YES;
        self.envLabel.hidden = YES;
        self.envSwitch.hidden = YES;
        self.personalizedLabel.hidden = YES;
        self.personalizedSwitch.hidden = YES;
    }

    
}

- (void)envSwitchDidChange:(UISwitch * )sender {
    [MHGAdConfiguration sharedConfig].isReleaseEnv = sender.isOn;
}

- (void)toastSwitchDidChange:(UISwitch * )sender {
    [MHGAdConfiguration sharedConfig].allowToast = sender.isOn;
}

 - (void)isDebugSwitchDidChange:(UISwitch * )sender {
    [MHGAdConfiguration sharedConfig].isDebug = sender.isOn;
}

- (void)personalizedSwitchDidChange:(UISwitch *)sender {
    [MHGAdConfiguration sharedConfig].personalizedState = sender.isOn ? 0 : 1;
}

- (void)versionLabelTap:(UITapGestureRecognizer *)tapGR {
    [MHGAdConfiguration sharedConfig].isDeveloperMode = ![MHGAdConfiguration sharedConfig].isDeveloperMode;
    [self updateUI];
}

- (void)updateUI {
    if ([MHGAdConfiguration sharedConfig].isDeveloperMode) {
        self.toastTitleLabel.hidden = NO;
        self.toastSwitch.hidden = NO;
        
        self.envLabel.hidden = NO;
        self.envSwitch.hidden = NO;
        self.personalizedLabel.hidden = NO;
        self.personalizedSwitch.hidden = NO;
    } else {
        self.toastTitleLabel.hidden = YES;
        self.toastSwitch.hidden = YES;
        
        self.envLabel.hidden = YES;
        self.envSwitch.hidden = YES;
        self.personalizedLabel.hidden = YES;
        self.personalizedSwitch.hidden = YES;
    }
}

@end
