#ifdef __OBJC__
#import <UIKit/UIKit.h>
#else
#ifndef FOUNDATION_EXPORT
#if defined(__cplusplus)
#define FOUNDATION_EXPORT extern "C"
#else
#define FOUNDATION_EXPORT extern
#endif
#endif
#endif

#import "MHGATBaseAdapter.h"
#import "MHGATInitAdapter.h"
#import "MHGATInterstitialAdapter.h"
#import "MHGATInterstitialDelegate.h"
#import "MHGATNativeAdapter.h"
#import "MHGATNativeCouponModel.h"
#import "MHGATNativeDelegate.h"
#import "MHGATNetworkNativeAd.h"
#import "MHGATRewardedVideoAdapter.h"
#import "MHGATRewardedVideoDelegate.h"
#import "MHGATSplashAdapter.h"
#import "MHGATSplashDelegate.h"

FOUNDATION_EXPORT double MHGAdSDK_TopOnAdapterVersionNumber;
FOUNDATION_EXPORT const unsigned char MHGAdSDK_TopOnAdapterVersionString[];

