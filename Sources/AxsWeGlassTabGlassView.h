#pragma once

#import <UIKit/UIKit.h>

// 自绘的液态玻璃底栏容器。iOS 15 无原生 UIGlassEffect，
// 使用 UIBlurEffect + 渐变描边 + 选中胶囊模拟悬浮玻璃效果。
@interface AxsWeGlassTabGlassView : UIView

// 在指定 tabBar 上附加/更新玻璃层。内部保证幂等，重复调用不会叠加多次。
+ (void)axs_weglasstab_attachToTabBar:(UITabBar *)tabBar;

// 从 tabBar 上移除玻璃层（保留原生底栏）。
+ (void)axs_weglasstab_detachFromTabBar:(UITabBar *)tabBar;

@end
