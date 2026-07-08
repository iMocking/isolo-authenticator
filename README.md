# iSOLO Authenticator — 情报令

> NEXUS 赛博朋克风格 2FA 双因素认证器

一款基于 Flutter 构建的赛博朋克主题 TOTP 双因素认证（2FA）应用。支持多主题切换、中英双语本地化、XP 等级系统与成就徽章，带来沉浸式特工操作体验。

## 功能特性

- **TOTP 验证码生成** — 基于 RFC 6238 标准，Base32 密钥 + HMAC-SHA1，30 秒滚动刷新
- **多主题切换**
  - `NEON HUD` — 暗色霓虹赛博朋克（默认）
  - `METAL GEAR` — 暗色工业机械风
  - `PASTEL DREAM` — 亮色粉彩可爱风
- **中英双语** — 完整的中文（简体）与英文界面
- **特工档案系统**
  - 代号 / 等级 / 权限
  - XP 经验值 & 连续签到
  - 成就徽章收集
- **扫描界面** — 仿 HUD 扫码取景器（交互动画 + 网格线 + 扫描线）
- **系统设置**
  - 生物识别锁 / 自动锁定
  - 加密等级显示
  - 通知与剪贴板自动清除
  - 背景网格尺寸与透明度自定义
- **令牌管理** — 搜索过滤、详情页、验证日志

## 截图

| 令牌列表 | 扫码界面 | 个人档案 | 系统设置 |
|---------|---------|---------|---------|
| 展示 TOTP 验证码与倒计时环 | 仿赛博朋克 HUD 扫描框 | 特工数据与成就徽章 | 安全与显示偏好 |

## 技术栈

| 类别 | 技术 |
|------|------|
| 框架 | Flutter 3.x (Material 3) |
| 语言 | Dart 3.x |
| 状态管理 | Provider |
| 国际化 | 自建 `AppLocalizations` 方案 |
| 主题引擎 | 自定义 `AppTheme` 系统（3 套完整色彩体系） |
| 加密 | `crypto` 包（HMAC-SHA1） |
| 字体 | Orbitron / Rajdhani / JetBrains Mono / ChakraPetch / M PLUS Rounded 1c |
| 平台 | Android / iOS / Web / Desktop |

## 项目结构

```
lib/
├── main.dart                  # 应用入口 & 路由
├── l10n/
│   └── app_localizations.dart # 中英本地化
├── models/
│   ├── token.dart             # 令牌模型
│   ├── user_profile.dart      # 用户档案
│   ├── achievement.dart       # 成就徽章
│   ├── settings_state.dart    # 设置状态
│   ├── verification_log.dart  # 验证日志
│   └── enums.dart             # 枚举（主题/状态/颜色）
├── providers/
│   ├── app_state.dart         # 全局状态（令牌/档案/设置）
│   └── language_provider.dart # 语言切换
├── theme/
│   └── app_theme.dart         # 3 套完整主题定义
├── pages/
│   ├── token_list_page.dart   # 令牌列表（搜索 + TOTP 卡片）
│   ├── token_detail_page.dart # 令牌详情（验证日志）
│   ├── scan_page.dart         # 模拟扫码界面
│   ├── settings_page.dart     # 系统设置
│   └── profile_page.dart      # 特工档案
├── widgets/
│   ├── bottom_nav.dart        # 底部导航栏
│   ├── status_bar.dart        # 顶部状态栏
│   ├── token_card.dart        # TOTP 验证码卡片
│   ├── grid_pattern.dart      # 背景网格
│   └── scanline_overlay.dart  # 扫描线覆盖层
└── utils/
    └── otp_util.dart          # TOTP 核心算法
```

## 快速开始

### 前置条件

- [Flutter SDK](https://docs.flutter.dev/get-started/install) >= 3.12
- Dart SDK >= 3.12

### 运行

```bash
cd isolo_authenticator

# 获取依赖
flutter pub get

# 运行（默认设备）
flutter run

# 指定平台
flutter run -d chrome    # Web
flutter run -d windows   # Windows
flutter run -d ios       # iOS
```

### 构建

```bash
flutter build apk --release       # Android
flutter build ios --release       # iOS
flutter build web --release       # Web
flutter build windows --release   # Windows
```

## 主题预览

| 主题 | 主色 | 强调色 | 字体 |
|------|------|--------|------|
| **NEON HUD** | `#00F0FF` 青色 | `#FF2D95` 品红 | Orbitron + Rajdhani |
| **METAL GEAR** | `#F0A030` 琥珀 | `#4ECDC4` 青绿 | ChakraPetch |
| **PASTEL DREAM** | `#FF6B9D` 粉红 | `#A78BFA` 淡紫 | M PLUS Rounded 1c |

## 许可证

本项目仅供学习交流使用。
