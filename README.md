# MenuBarSpacingSlider

轻量级 macOS 原生 SwiftUI 小工具，用于可视化调节顶部菜单栏图标间距（`NSStatusItemSpacing`）与选中高亮边距（`NSStatusItemSelectionPadding`）。

设置值会直接写入系统当前主机全局偏好（`defaults -currentHost -globalDomain`），**无需后台常驻进程**，关机或重启后依然永久生效；调节满意后可直接退出甚至删除本应用。

## 功能特性

- **实时滑块与预设档位**：支持 `0`～`16 px` 精细滑动调节，内置 `0 / 2 / 4 / 8 / 恢复默认 (16)` 快捷预设。
- **双重实时预览**：
  - 窗口内像素对比条（系统默认 `16 px` vs 当前调节值）。
  - 顶部菜单栏真实 AppKit 临时预览图标（★ ❖）：通过 `--preview` 子进程注入 `UserDefaults.argumentDomain` 启动，绕过 `NSSystemStatusBar` 单进程生命周期内的缓存限制，退出主程序后自动移除。
- **自动匹配 / 自定义高亮边距**：可自动按间距推算 `NSStatusItemSelectionPadding`，或展开手动滑块（`0`～`10 px`）单独微调。
- **永久持久化、零后台残留**：写入 `~/Library/Preferences/ByHost/.GlobalPreferences.<UUID>.plist`，不依赖登录项或守护进程。
- **纯原生零依赖**：仅使用 Apple 原生 `SwiftUI` + `Cocoa`，只需 Xcode Command Line Tools 即可数秒完成编译打包。

## 兼容性与生效说明

- **支持系统**：macOS 14.0+（已在 Apple Silicon / macOS 27.3 Build 26C60 实测）。
- **生效方式**：AppKit 的 `NSSystemStatusBar` 会在每个进程首次读取间距后缓存该值，因此**已经运行中的第三方菜单栏应用**需要退出重开（或重新登录 / 重启 Mac）后才会按新间距重新排版；之后新启动的应用会自动使用新间距。
- **系统原生图标说明**：
  - 所有基于标准 AppKit `NSStatusItem` 的第三方菜单栏应用都会受 `NSStatusItemSpacing` 控制。
  - 在 macOS 27+ 新版菜单栏架构（`MenuBarAgent` / `ControlCenter`）下，Apple 自带系统图标（Wi-Fi、电池、控制中心、时钟、聚焦等）不再读取 `NSStatusItemSpacing`，间距保持系统固定值。

## 编译与运行

无需完整 Xcode，安装 Command Line Tools 即可构建标准 `.app` 包：

```bash
chmod +x scripts/build.sh
./scripts/build.sh
open build/MenuBarSpacingSlider.app
```

也可以直接使用 Swift Package Manager 编译：

```bash
swift build -c release
```

> 说明：仅通过 `swift run` 运行预览功能时，`PreviewRunner` 会直接以当前可执行文件路径拉起 `--preview` 子进程；若需完整 macOS 应用包行为（如独立窗口图标策略与 Bundle Metadata），建议使用 `./scripts/build.sh`。

## 手动命令行等效操作

如果不想打开图形界面，也可以直接在终端查看、设置或恢复默认：

```bash
# 查看当前配置
defaults -currentHost read -globalDomain NSStatusItemSpacing
defaults -currentHost read -globalDomain NSStatusItemSelectionPadding

# 例如设置为 3 px / 3 px（重启应用或重启 Mac 后生效）
defaults -currentHost write -globalDomain NSStatusItemSpacing -int 3
defaults -currentHost write -globalDomain NSStatusItemSelectionPadding -int 3

# 恢复 macOS 默认间距
defaults -currentHost delete -globalDomain NSStatusItemSpacing
defaults -currentHost delete -globalDomain NSStatusItemSelectionPadding
```

## 项目结构

```text
.
├── Package.swift
├── LICENSE
├── README.md
├── Resources/
│   └── Info.plist
├── Sources/
│   └── MenuBarSpacingSlider/
│       ├── DefaultsManager.swift         # defaults -currentHost 读写与重置
│       ├── MenuBarSpacingSliderApp.swift # 程序入口 (--preview 分发) 与 AppDelegate
│       ├── MenuBarSpacingView.swift      # SwiftUI 滑块与对比预览界面
│       ├── PreviewRunner.swift           # 顶部菜单栏临时预览图标子进程
│       └── SliderViewModel.swift         # 防抖持久化、预设与子进程生命周期管理
└── scripts/
    └── build.sh                          # 无 Xcode 依赖的一键编译打包与签名脚本
```

## License

[MIT](LICENSE)
