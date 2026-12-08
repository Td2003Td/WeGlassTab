#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "AxsWeGlassTabConfig.h"
#import "AxsWeGlassTabPrivate.h"
#import "AxsWeGlassTabGlassView.h"

// ============================================================
// 全版本适配策略：
// 1) hook 系统基类 UITabBarController —— 微信所有版本的根控制器
//    都继承自它，类名变化也不会失效。
// 2) 运行时探测实际底栏视图：优先取 .tabBar，取不到则遍历
//    view 层级找最像 tabBar 的视图。不硬编码微信私有类名。
// 3) 只在微信进程（plist 过滤 com.tencent.xin）内生效。
// ============================================================

static UIView *axs_weglasstab_findTabBar(id controller) {
    UIView *tabBar = nil;

    // 优先：系统 tabBar 属性
    if ([controller respondsToSelector:@selector(tabBar)]) {
        id t = [controller performSelector:@selector(tabBar)];
        if ([t isKindOfClass:[UIView class]]) {
            tabBar = (UIView *)t;
        }
    }

    // 兜底：遍历视图层级，按类名/高度特征找底栏
    if (!tabBar && [controller isKindOfClass:[UIViewController class]]) {
        UIView *root = ((UIViewController *)controller).view;
        CGFloat w = root.bounds.size.width;
        CGFloat h = root.bounds.size.height;
        for (UIView *sub in root.subviews) {
            NSString *cls = NSStringFromClass(sub.class);
            CGRect f = sub.frame;
            BOOL looksLikeBar =
                ([cls containsString:@"TabBar"] || [cls containsString:@"Tabbar"]) &&
                f.size.width >= w * 0.8 &&
                f.origin.y >= h * 0.75 &&
                f.size.height <= h * 0.2;
            if (looksLikeBar) {
                tabBar = sub;
                break;
            }
        }
    }
    return tabBar;
}

%hook UITabBarController

- (void)viewDidLayoutSubviews {
    %orig;
    if (![[AxsWeGlassTabConfig axs_weglasstab_shared] axs_weglasstab_isEnabled]) {
        return;
    }
    UIView *tabBarView = axs_weglasstab_findTabBar(self);
    if ([tabBarView isKindOfClass:[UITabBar class]]) {
        [AxsWeGlassTabGlassView axs_weglasstab_attachToTabBar:(UITabBar *)tabBarView];
    }
}

- (void)viewWillAppear:(BOOL)animated {
    %orig(animated);
    if (![[AxsWeGlassTabConfig axs_weglasstab_shared] axs_weglasstab_isEnabled]) {
        return;
    }
    UIView *tabBarView = axs_weglasstab_findTabBar(self);
    if ([tabBarView isKindOfClass:[UITabBar class]]) {
        [AxsWeGlassTabGlassView axs_weglasstab_attachToTabBar:(UITabBar *)tabBarView];
    }
}

%end

%ctor {
    @autoreleasepool {
        // 仅注入微信进程时加载（plist 过滤器已限定 bundle）。
        [AxsWeGlassTabConfig axs_weglasstab_shared];
        NSLog(@"[AxsWeGlassTab] loaded — full-version UITabBarController hook, iOS 15+");
    }
}
