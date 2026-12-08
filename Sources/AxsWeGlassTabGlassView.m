#import "AxsWeGlassTabGlassView.h"

static NSString * const AxsWeGlassTabGlassTag = @"AxsWeGlassTabGlassLayerTag";
static NSString * const AxsWeGlassTabThumbTag = @"AxsWeGlassTabThumbTag";
static CGFloat const AxsWeGlassTabCorner = 22.0;
static CGFloat const AxsWeGlassTabInset = 8.0;
static CGFloat const AxsWeGlassTabHeight = 56.0;

@implementation AxsWeGlassTabGlassView

// 找到 tabBar 内部承载 item 的那一层：遍历 subviews，取含 UITabBarButton 的父视图。
// 微信底栏可能是自定义 view，这里做兜底：找不到就用 tabBar 自身。
+ (UIView *)axs_weglasstab_itemContainerIn:(UIView *)tabBar {
    for (UIView *sub in tabBar.subviews) {
        NSString *cls = NSStringFromClass(sub.class);
        if ([cls containsString:@"TabBarButton"] || [cls containsString:@"UITabBarButton"]) {
            return sub.superview ?: tabBar;
        }
        for (UIView *deep in sub.subviews) {
            NSString *deepCls = NSStringFromClass(deep.class);
            if ([deepCls containsString:@"TabBarButton"]) {
                return sub;
            }
        }
    }
    return tabBar;
}

+ (UIVisualEffectView *)axs_weglasstab_makeBlur {
    UIBlurEffect *effect;
    if (@available(iOS 13.0, *)) {
        effect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial];
    } else {
        effect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleLight];
    }
    UIVisualEffectView *blur = [[UIVisualEffectView alloc] initWithEffect:effect];
    blur.layer.cornerRadius = AxsWeGlassTabCorner;
    blur.layer.masksToBounds = YES;
    blur.userInteractionEnabled = NO;
    return blur;
}

+ (void)axs_weglasstab_attachToTabBar:(UITabBar *)tabBar {
    if (!tabBar) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        // 幂等：已附加则只更新 frame
        for (UIView *v in tabBar.subviews) {
            if ([v.layer.name isEqualToString:AxsWeGlassTabGlassTag]) {
                CGRect b = tabBar.bounds;
                v.frame = CGRectMake(AxsWeGlassTabInset,
                                     b.size.height - AxsWeGlassTabHeight - AxsWeGlassTabInset,
                                     b.size.width - AxsWeGlassTabInset * 2,
                                     AxsWeGlassTabHeight);
                return;
            }
        }

        UIView *container = [self axs_weglasstab_itemContainerIn:tabBar];
        CGRect b = tabBar.bounds;
        CGRect glassFrame = CGRectMake(AxsWeGlassTabInset,
                                       b.size.height - AxsWeGlassTabHeight - AxsWeGlassTabInset,
                                       b.size.width - AxsWeGlassTabInset * 2,
                                       AxsWeGlassTabHeight);

        // 原生底栏背景清空，避免两层底色叠加
        tabBar.backgroundColor = [UIColor clearColor];
        tabBar.barTintColor = [UIColor clearColor];
        tabBar.backgroundImage = [UIImage new];
        tabBar.shadowImage = [UIImage new];
        if (@available(iOS 13.0, *)) {
            tabBar.standardAppearance.backgroundColor = [UIColor clearColor];
            tabBar.standardAppearance.backgroundImage = [UIImage new];
            tabBar.standardAppearance.shadowImage = [UIImage new];
            if (@available(iOS 15.0, *)) {
                tabBar.scrollEdgeAppearance = tabBar.standardAppearance;
            }
        }

        // 1) 悬浮阴影层（不裁剪）
        UIView *shadow = [[UIView alloc] initWithFrame:glassFrame];
        shadow.backgroundColor = [UIColor clearColor];
        shadow.layer.name = AxsWeGlassTabGlassTag;
        shadow.layer.cornerRadius = AxsWeGlassTabCorner;
        shadow.layer.shadowColor = [UIColor blackColor].CGColor;
        shadow.layer.shadowOpacity = 0.28;
        shadow.layer.shadowOffset = CGSizeMake(0, 6);
        shadow.layer.shadowRadius = 18;
        shadow.userInteractionEnabled = NO;
        [tabBar insertSubview:shadow atIndex:0];

        // 2) 玻璃模糊层
        UIVisualEffectView *blur = [self axs_weglasstab_makeBlur];
        blur.frame = shadow.bounds;
        blur.layer.name = AxsWeGlassTabGlassTag;
        [shadow addSubview:blur];

        // 3) 细描边，模拟玻璃高光边缘
        CAShapeLayer *border = [CAShapeLayer layer];
        border.frame = shadow.bounds;
        border.path = [UIBezierPath bezierPathWithRoundedRect:shadow.bounds
                                                cornerRadius:AxsWeGlassTabCorner].CGPath;
        border.strokeColor = [UIColor colorWithWhite:1.0 alpha:0.35].CGColor;
        border.fillColor = [UIColor clearColor].CGColor;
        border.lineWidth = 0.8;
        [shadow.layer addSublayer:border];

        // 4) 选中胶囊占位（随选中项移动，由 hook 驱动）
        UIView *thumb = [[UIView alloc] initWithFrame:CGRectZero];
        thumb.layer.name = AxsWeGlassTabThumbTag;
        thumb.layer.cornerRadius = AxsWeGlassTabCorner - 6;
        thumb.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.22];
        thumb.hidden = YES;
        thumb.userInteractionEnabled = NO;
        [shadow addSubview:thumb];

        // 把原生 item 容器上移到玻璃层之上、居中
        container.frame = glassFrame;
    });
}

+ (void)axs_weglasstab_detachFromTabBar:(UITabBar *)tabBar {
    dispatch_async(dispatch_get_main_queue(), ^{
        for (UIView *v in tabBar.subviews) {
            if ([v.layer.name isEqualToString:AxsWeGlassTabGlassTag]) {
                [v removeFromSuperview];
            }
        }
    });
}

@end
