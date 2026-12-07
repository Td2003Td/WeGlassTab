# 微信液态玻璃底栏（AxsWeGlassTab）

把微信主界面底部四个 Tab（微信 / 通讯录 / 发现 / 我）替换成悬浮的液态玻璃样式。
基于开源项目 MetalTabbar 的视觉效果思路重新实现，**不依赖其未开源的 GlassKit**。

## 目标环境

| 项目 | 值 |
| --- | --- |
| 微信版本 | 8.0.79 |
| 越狱环境 | 巨魔 TrollStore（rootless） |
| 最低系统 | iOS 15.0 |
| 注入 Bundle | com.tencent.xin |
| 架构 | arm64 / arm64e |
| SDK | 16.5 |

## 实现说明

- **iOS 15 无原生玻璃 API**：苹果的 `UIGlassEffect` 是 iOS 26+ 才有的。
  本插件在 iOS 15 上用 `UIBlurEffect(SystemUltraThinMaterial)` + 圆角 + 高光描边
  + 悬浮阴影模拟玻璃质感。效果接近，但不是 Metal 实时折射。
- **不硬编码私有类名**：hook 微信公开确认的根控制器 `MMTabBarController`，
  在 `viewDidLayoutSubviews` / `viewWillAppear` 后附加玻璃层。
  玻璃层通过遍历 `UITabBarButton` 定位 item 容器，兼容微信底栏结构变化。
- **保留原生功能**：只改外观，不动红点、未读数、图标和点击逻辑。
- **默认启用**：本工程无设置面板，安装即生效。

## 编译

需要 Mac + Theos（rootless 环境）：

```sh
cd AxsWeGlassTab
make package THEOS_PACKAGE_SCHEME=rootless
```

产物在 `packages/`。用巨魔 TrollStore 安装 deb（需先经 Sideloadly/爱思等重签，
或用支持 deb 的巨魔注入方式）。

## 已知限制 / 必须真机验证

1. **未在真机编译和验证**：当前沙箱无 iOS SDK / Theos，只做了静态结构检查。
   `%hook MMTabBarController` 能否命中 8.0.79，必须真机 dump 头文件确认。
2. **微信 8.0.81 起官方内置液态玻璃**：但仅限 iPhone Duo 折叠屏机型；
   直板 iPhone + iOS 15 仍是无玻璃状态，本插件针对的就是这种场景。
3. **版本更新可能失效**：微信升级若改了 `MMTabBarController` 类名或底栏结构，需重新适配。
4. **效果为模拟**：iOS 15 上无法做到 iOS 26 的实时背景折射，仅为磨砂玻璃近似。

## 命名空间

所有自定义类 / 函数均带插件标识 `AxsWeGlassTab` / `axs_weglasstab_`，
不复用通用名，符合个人插件约定。

## 许可

MIT。视觉思路参考 SHTM 的 MetalTabbar 开源项目。
