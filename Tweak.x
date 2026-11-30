#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import "Logger.h"

#pragma mark - Class & Protocol Forward Declarations
@class GADBannerView;
@class GADInterstitialAd;
@class GADRewardedAd;
@class GADAdLoader;

@protocol GADBannerViewDelegate <NSObject>
@optional
- (void)bannerView:(GADBannerView *)bannerView didFailToReceiveAdWithError:(NSError *)error;
@end

@protocol GADFullScreenContentDelegate <NSObject>
@optional
- (void)adWillDismissFullScreenContent:(id)ad;
- (void)adDidDismissFullScreenContent:(id)ad;
@end

@protocol GADAdLoaderDelegate <NSObject>
@optional
- (void)adLoader:(GADAdLoader *)adLoader didFailToReceiveAdWithError:(NSError *)error;
@end

@interface GADBannerView : UIView
@property (nonatomic, weak) id<GADBannerViewDelegate> delegate;
@end

@interface GADInterstitialAd : NSObject
@property (nonatomic, weak) id<GADFullScreenContentDelegate> fullScreenContentDelegate;
@end

@interface GADRewardedAd : NSObject
@property (nonatomic, weak) id<GADFullScreenContentDelegate> fullScreenContentDelegate;
@end

@interface GADAdLoader : NSObject
@property (nonatomic, weak) id<GADAdLoaderDelegate> delegate;
@end

@interface APSAdRequest : NSObject
@end

@interface DTBAdLoader : NSObject
@end

@interface MAAdView : UIView
@end

@interface MARewardedAd : NSObject
@end

@interface MAInterstitialAd : NSObject
@end

@interface ALAdService : NSObject
@end

@interface UnityAds : NSObject
@end

@interface IronSource : NSObject
@end


#pragma mark - =========================================================================
#pragma mark - TẦNG 1: HOOK UNIVERSAL CÁC SDK QUẢNG CÁO PHỔ BIẾN (MỌI APP NHÚNG DYLIB)
#pragma mark - =========================================================================

// --- 1. Google Mobile Ads (AdMob / GAM) ---
%group GoogleMobileAdsHooks

%hook GADBannerView

- (void)loadRequest:(id)request {
    BALog(@"[GoogleAdMob] Intercepted GADBannerView loadRequest -> Reporting fail to delegate");
    id<GADBannerViewDelegate> del = nil;
    @try {
        del = [self valueForKey:@"delegate"];
    } @catch (id e) {}

    if (del && [del respondsToSelector:@selector(bannerView:didFailToReceiveAdWithError:)]) {
        NSError *err = [NSError errorWithDomain:@"com.google.admob"
                                           code:1
                                       userInfo:@{NSLocalizedDescriptionKey: @"No fill / Ad blocked by block-ads"}];
        [del bannerView:(GADBannerView *)self didFailToReceiveAdWithError:err];
    }
}

- (CGSize)intrinsicContentSize {
    return CGSizeZero;
}

- (CGSize)sizeThatFits:(CGSize)size {
    return CGSizeZero;
}

- (void)setHidden:(BOOL)hidden {
    %orig(YES);
}

- (void)setAlpha:(CGFloat)alpha {
    %orig(0.0);
}

- (void)didMoveToSuperview {
    %orig;
    // An toàn: chỉ ẩn và thu nhỏ frame về 0, KHÔNG gọi removeFromSuperview tránh đệ quy crash
    self.hidden = YES;
    self.alpha = 0.0;
    self.frame = CGRectZero;
}

%end


%hook GADInterstitialAd

+ (void)loadWithAdUnitID:(id)adUnitID request:(id)request completionHandler:(void (^)(id ad, id error))handler {
    BALog(@"[GoogleAdMob] Blocked GADInterstitialAd load for adUnitID: %@", adUnitID);
    if (handler) {
        NSError *err = [NSError errorWithDomain:@"com.google.admob"
                                           code:1
                                       userInfo:@{NSLocalizedDescriptionKey: @"No fill / Ad blocked by block-ads"}];
        handler(nil, err);
    }
}

- (BOOL)canPresentFromRootViewController:(id)root error:(id *)error {
    BALog(@"[GoogleAdMob] GADInterstitialAd canPresentFromRootViewController -> Return NO");
    return NO;
}

- (void)presentFromRootViewController:(id)root {
    BALog(@"[GoogleAdMob] Intercepted GADInterstitialAd presentFromRootViewController -> Dismissing cleanly");
    id<GADFullScreenContentDelegate> del = nil;
    @try {
        del = [self valueForKey:@"fullScreenContentDelegate"];
    } @catch (id e) {}

    // Thông báo cho delegate biết quảng cáo đã đóng ngay để app tiếp tục luồng game bình thường
    if (del) {
        if ([del respondsToSelector:@selector(adWillDismissFullScreenContent:)]) {
            [del adWillDismissFullScreenContent:(GADInterstitialAd *)self];
        }
        if ([del respondsToSelector:@selector(adDidDismissFullScreenContent:)]) {
            [del adDidDismissFullScreenContent:(GADInterstitialAd *)self];
        }
    }
}

%end


%hook GADRewardedAd

+ (void)loadWithAdUnitID:(id)adUnitID request:(id)request completionHandler:(void (^)(id ad, id error))handler {
    BALog(@"[GoogleAdMob] Blocked GADRewardedAd load for adUnitID: %@", adUnitID);
    if (handler) {
        NSError *err = [NSError errorWithDomain:@"com.google.admob"
                                           code:1
                                       userInfo:@{NSLocalizedDescriptionKey: @"No fill / Ad blocked by block-ads"}];
        handler(nil, err);
    }
}

- (void)presentFromRootViewController:(id)root userDidEarnRewardHandler:(id)rewardHandler {
    BALog(@"[GoogleAdMob] Intercepted GADRewardedAd presentFromRootViewController -> Dismissing cleanly");
    id<GADFullScreenContentDelegate> del = nil;
    @try {
        del = [self valueForKey:@"fullScreenContentDelegate"];
    } @catch (id e) {}

    if (del) {
        if ([del respondsToSelector:@selector(adWillDismissFullScreenContent:)]) {
            [del adWillDismissFullScreenContent:(GADRewardedAd *)self];
        }
        if ([del respondsToSelector:@selector(adDidDismissFullScreenContent:)]) {
            [del adDidDismissFullScreenContent:(GADRewardedAd *)self];
        }
    }
}

%end


%hook GADAdLoader

- (void)loadRequest:(id)request {
    BALog(@"[GoogleAdMob] Intercepted GADAdLoader loadRequest -> Reporting fail to delegate");
    id<GADAdLoaderDelegate> del = nil;
    @try {
        del = [self valueForKey:@"delegate"];
    } @catch (id e) {}

    if (del && [del respondsToSelector:@selector(adLoader:didFailToReceiveAdWithError:)]) {
        NSError *err = [NSError errorWithDomain:@"com.google.admob"
                                           code:1
                                       userInfo:@{NSLocalizedDescriptionKey: @"No fill / Ad blocked by block-ads"}];
        [del adLoader:(GADAdLoader *)self didFailToReceiveAdWithError:err];
    }
}

%end

%end // GoogleMobileAdsHooks


// --- 2. Amazon Publisher Services (DTB / APS) ---
%group AmazonAPSHooks

%hook APSAdRequest
- (void)loadAd:(id)arg1 {
    BALog(@"[AmazonAPS] Blocked APSAdRequest loadAd");
}
%end

%hook DTBAdLoader
- (void)loadAd:(id)arg1 {
    BALog(@"[AmazonAPS] Blocked DTBAdLoader loadAd");
}
%end

%end // AmazonAPSHooks


// --- 3. AppLovin (MAX / ALS) ---
%group AppLovinHooks

%hook MAAdView

- (void)loadAd {
    BALog(@"[AppLovin] Blocked MAAdView loadAd");
}

- (CGSize)intrinsicContentSize {
    return CGSizeZero;
}

- (CGSize)sizeThatFits:(CGSize)size {
    return CGSizeZero;
}

- (void)setHidden:(BOOL)hidden {
    %orig(YES);
}

- (void)setAlpha:(CGFloat)alpha {
    %orig(0.0);
}

- (void)didMoveToSuperview {
    %orig;
    self.hidden = YES;
    self.alpha = 0.0;
    self.frame = CGRectZero;
}

%end

%hook MARewardedAd
- (void)showAd {
    BALog(@"[AppLovin] Blocked MARewardedAd showAd");
}
- (void)showAdForPlacement:(id)arg1 {
    BALog(@"[AppLovin] Blocked MARewardedAd showAdForPlacement: %@", arg1);
}
%end

%hook MAInterstitialAd
- (void)showAd {
    BALog(@"[AppLovin] Blocked MAInterstitialAd showAd");
}
- (void)showAdForPlacement:(id)arg1 {
    BALog(@"[AppLovin] Blocked MAInterstitialAd showAdForPlacement: %@", arg1);
}
%end

%hook ALAdService
- (void)loadNextAd:(id)arg1 andNotify:(id)arg2 {
    BALog(@"[AppLovin] Blocked ALAdService loadNextAd");
}
%end

%end // AppLovinHooks


// --- 4. Unity Ads ---
%group UnityAdsHooks

%hook UnityAds
+ (void)show:(id)arg1 {
    BALog(@"[UnityAds] Blocked UnityAds show");
}
+ (void)show:(id)arg1 showOptions:(id)arg2 {
    BALog(@"[UnityAds] Blocked UnityAds showWithOptions");
}
+ (void)load:(id)arg1 {
    BALog(@"[UnityAds] Blocked UnityAds load");
}
+ (BOOL)isReady {
    BALog(@"[UnityAds] isReady called -> Return NO");
    return NO;
}
+ (BOOL)isReady:(id)arg1 {
    BALog(@"[UnityAds] isReady: called -> Return NO");
    return NO;
}
%end

%end // UnityAdsHooks


// --- 5. IronSource ---
%group IronSourceHooks

%hook IronSource
+ (void)showISDemandOnlyInterstitial:(id)arg1 {
    BALog(@"[IronSource] Blocked showISDemandOnlyInterstitial");
}
+ (void)showInterstitialWithViewController:(id)arg1 {
    BALog(@"[IronSource] Blocked showInterstitialWithViewController");
}
+ (void)showRewardedVideoWithViewController:(id)arg1 {
    BALog(@"[IronSource] Blocked showRewardedVideoWithViewController");
}
+ (BOOL)hasInterstitial {
    BALog(@"[IronSource] hasInterstitial called -> Return NO");
    return NO;
}
+ (BOOL)hasRewardedVideo {
    BALog(@"[IronSource] hasRewardedVideo called -> Return NO");
    return NO;
}
%end

%end // IronSourceHooks


#pragma mark - =========================================================================
#pragma mark - TẦNG 2: CHẶN MẠNG TOÀN CỤC (UNIVERSAL NETWORK / DNS AD-BLOCKING)
#pragma mark - =========================================================================

static BOOL isAdUrlString(NSString *urlString) {
    if (!urlString) return NO;
    static NSArray *adDomains = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        adDomains = @[
            @"googleads.g.doubleclick.net",
            @"pagead2.googlesyndication.com",
            @"adservice.google.com",
            @"pubads.g.doubleclick.net",
            @"admob.com",
            @"unity3d.com/api/ad",
            @"auction.unityads.unity3d.com",
            @"applvn.com",
            @"applovin.com",
            @"ironsrc.com",
            @"supersonicads.com",
            @"vungle.com",
            @"amazon-adsystem.com",
            @"c.amazon-adsystem.com",
            @"ib.adnxs.com",
            @"ads.mopub.com",
            @"prebid.org",
            @"tude.io"
        ];
    });

    for (NSString *domain in adDomains) {
        if ([urlString rangeOfString:domain options:NSCaseInsensitiveSearch].location != NSNotFound) {
            return YES;
        }
    }
    return NO;
}

%group UniversalNetworkHooks

%hook NSURLSession
- (NSURLSessionDataTask *)dataTaskWithRequest:(NSURLRequest *)request completionHandler:(void (^)(NSData *data, NSURLResponse *response, NSError *error))completionHandler {
    NSString *urlString = request.URL.absoluteString;
    if (isAdUrlString(urlString)) {
        BALog(@"[NetworkFilter] BLOCKED Ad URL: %@", urlString);
        if (completionHandler) {
            NSError *blockedError = [NSError errorWithDomain:NSURLErrorDomain
                                                        code:NSURLErrorCannotConnectToHost
                                                    userInfo:@{NSLocalizedDescriptionKey: @"Blocked Ad Request by block-ads"}];
            void (^customBlock)(NSData *, NSURLResponse *, NSError *) = ^(NSData *d, NSURLResponse *r, NSError *e) {
                completionHandler(nil, nil, blockedError);
            };
            return %orig(request, customBlock);
        }
        return nil;
    }
    return %orig;
}
%end

%end // UniversalNetworkHooks


#pragma mark - =========================================================================
#pragma mark - CONSTRUCTOR (KHỞI ĐỘNG VÀ KÍCH HOẠT THEO TÌNH HUỐNG)
#pragma mark - =========================================================================

%ctor {
    @autoreleasepool {
        NSString *bundleId = [[NSBundle mainBundle] bundleIdentifier];
        BALog(@"[Init] Dylib loaded into process: %@ (BundleID: %@)",
              [[NSProcessInfo processInfo] processName], bundleId);
        BALog(@"[Init] Log file saved at Documents: %@", [BALogger logFilePath]);

        // 1. Kích hoạt hook Google Mobile Ads nếu có SDK trong app
        if (objc_getClass("GADBannerView") || objc_getClass("GADInterstitialAd") || objc_getClass("GADMobileAds")) {
            %init(GoogleMobileAdsHooks);
            BALog(@"[Init] Active: GoogleMobileAdsHooks");
        }

        // 2. Kích hoạt hook Amazon APS nếu có SDK trong app
        if (objc_getClass("APSAdRequest") || objc_getClass("DTBAdLoader")) {
            %init(AmazonAPSHooks);
            BALog(@"[Init] Active: AmazonAPSHooks");
        }

        // 3. Kích hoạt hook AppLovin nếu có SDK trong app
        if (objc_getClass("MAAdView") || objc_getClass("ALAdService")) {
            %init(AppLovinHooks);
            BALog(@"[Init] Active: AppLovinHooks");
        }

        // 4. Kích hoạt hook Unity Ads nếu có SDK trong app
        if (objc_getClass("UnityAds")) {
            %init(UnityAdsHooks);
            BALog(@"[Init] Active: UnityAdsHooks");
        }

        // 5. Kích hoạt hook IronSource nếu có SDK trong app
        if (objc_getClass("IronSource")) {
            %init(IronSourceHooks);
            BALog(@"[Init] Active: IronSourceHooks");
        }

        // 6. Kích hoạt bộ lọc mạng toàn cục (chặn request ad level network)
        %init(UniversalNetworkHooks);
        BALog(@"[Init] Active: UniversalNetworkHooks (Network/DNS level)");
    }
}
