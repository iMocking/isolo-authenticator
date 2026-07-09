## 用户端体验优化实施计划

### 核心目标
修复所有直接影响用户操作体验的问题，按优先级分三阶段实施。

---

### 第一阶段（高优先级 — 用户可见的功能缺陷）

#### 1.1 生物锁 PIN 码回落机制
**涉及文件：** `lib/pages/lock_screen_page.dart`、`lib/providers/auth_state.dart`

**当前问题：** 设备不支持生物识别时，用户永久锁在锁屏外；生物识别失败 3 次后强制冷却 30 秒，无替代解锁方式。

**修改方案：**
- 在 `AuthState` 中添加 `pinHash` 字段（SHA256 哈希存储，不存明文）
- 在 `AuthStateNotifier` 中添加 `setPin(String)`、`verifyPin(String) → bool` 方法
- 在 `LockScreenPage` 的构建方法中增加以下分支：
  - 设备不支持生物识别 → 显示 PIN 码设置/输入界面
  - 冷却期间 → 显示"使用 PIN 码解锁"按钮
  - 生物识别失败后 → 显示"用 PIN 码重试"入口
- 在 Settings 页面添加"设置 PIN 码"开关

**用户体验改进：** ✅ 消除永久锁定风险 ✅ 冷却期仍有解锁途径

#### 1.2 设置页"清除所有令牌"功能实现
**涉及文件：** `lib/pages/settings_page.dart`

**当前问题：** "PURGE ALL TOKENS"按钮无任何交互，点击无反应。

**修改方案：**
- 修改 `_danger()` 方法，添加 `VoidCallback? onTap` 参数
- 在 `settings_page.dart` 中调用处传入 `onTap` 回调
- 弹出确认对话框（参考 scan_page 的 Dialog 模式）：
  - "确定要清除所有令牌吗？此操作不可撤销"
  - 确认后调用 `appState.purgeAll()` + 显示 SnackBar 反馈

**用户体验改进：** ✅ 破坏性操作可执行 ✅ 有确认防护 ✅ 有操作反馈

#### 1.3 语言设置持久化
**涉及文件：** `lib/providers/language_provider.dart`、`lib/models/settings_state.dart`、`lib/providers/providers.dart`

**当前问题：** 每次重启语言重置为中文，用户设置的语言偏好不保存。

**修改方案：**
- `SettingsState` 添加 `languageCode` 字段（默认 `'zh'`）
- `SettingsState.toJson/fromJson` 序列化/反序列化该字段
- `LanguageProvider.loadFromStorage()` 读取 `AppState.settings.languageCode`
- `LanguageProvider.setLocale()` 调用 `appState.updateSetting(languageCode: ...)`
- 初始化链在 `initializeApp` 中恢复语言

**用户体验改进：** ✅ 语言偏好跨启动保持 ✅ 切换语言后即时持久化

#### 1.4 生物锁设置运行时即时生效
**涉及文件：** `lib/pages/settings_page.dart`、`lib/providers/providers.dart`

**当前问题：** 在 Settings 页面切换生物锁开关，只持久化不通知 AuthState，必须重启才生效。

**修改方案：**
- 在 `settings_page.dart` 的 `biometricLock` 切换回调中，除 `toggleSetting` 外增加 `authStateProvider.setBiometricEnabled(value)`
- 即：Toggle ON → 立即启用生物锁（下次进入后台即锁定）；Toggle OFF → 立即解锁

**用户体验改进：** ✅ 开关即时生效 ✅ 符合用户直觉

#### 1.5 Profile 页面按钮功能实现
**涉及文件：** `lib/pages/profile_page.dart`

**当前问题：** "编辑档案"和"导出数据"按钮点击无反应。

**修改方案：**
- "编辑档案" → 弹出对话框，可修改 `codename` 字段
- "导出数据" → 使用 `share_plus` 包（或系统分享）导出 JSON 格式的令牌和档案数据（需新增 `share_plus` 依赖或使用 Clipboard 方式）
- 简化方案：导出为文本复制到剪贴板，显示 SnackBar 提示

**用户体验改进：** ✅ 按钮可点击 ✅ 功能可用

---

### 第二阶段（中优先级 — 体验质量提升）

#### 2.1 Comiket 亮色主题对比度修复
**涉及文件：** `lib/theme/comiket_theme.dart`

**当前问题：** 亮色主题下 `fgTertiary`、`fgSecondary`、`primary` 等颜色在浅色背景上对比度不足（WCAG AA 不通过）。

**修改方案：**
- 加深 `fgPrimary`：#4A3F5C → #2D243F
- 加深 `fgSecondary`：#7C6F8F → #5A4D6F
- 加深 `fgTertiary`：#A89BBC → #7B6E8F
- 加深 `borderDefault` primary pink 0.15 → 0.25 alpha
- 优化 `primary` 在浅色背景上的使用（按钮背景加深）

**用户体验改进：** ✅ 文本可读性提升 ✅ 无障碍达标

#### 2.2 Storage 错误日志添加
**涉及文件：** `lib/services/storage_service.dart`

**当前问题：** 所有 `catch (_) {}` 静默吞噬异常，无法调试存储问题。

**修改方案：**
- 将全部空 catch 替换为 `catch (e, st) { debugPrint('[Storage] $e\n$st'); }`
- 保留"不阻塞应用"策略不变，仅增加可见性

**用户体验改进：** ✅ 开发调试方便 ✅ 用户数据问题可追溯

#### 2.3 Google Fonts 预加载优化
**涉及文件：** `lib/main.dart`

**当前问题：** 首次启动时 Google Fonts 网络下载导致白屏/布局偏移。

**修改方案：**
- 在 `main()` 中 `WidgetsFlutterBinding.ensureInitialized()` 后添加：
```dart
await GoogleFonts.prefetchFromFonts([
  GoogleFonts.orbitron(),
  GoogleFonts.rajdhani(),
  GoogleFonts.chakraPetch(),
  GoogleFonts.mPlusRounded1c(),
  GoogleFonts.jetBrainsMono(),
]).catchError((_) {}); // 网络失败不阻塞启动
```

**用户体验改进：** ✅ 首屏字体加载平滑 ✅ 网络错误不影响启动

#### 2.4 SnackBar 延迟操作安全优化
**涉及文件：** `lib/pages/scan_page.dart`

**当前问题：** `Future.delayed` 无取消机制，Widget 销毁后闭包仍保持引用。

**修改方案：**
- 在 `_ScanPageState` 中添加 `CancellableOperation` 或 `Disposable` 定时器
- 在 `dispose()` 中取消待处理的延迟操作
- 或在 `_ScanPageState` 中使用 `Timer? _processingTimer` 替代 `Future.delayed`

**用户体验改进：** ✅ 减少内存泄漏 ✅ 页面切换更安全

---

### 第三阶段（低优先级 — 工程规范）

#### 3.1 Build artifacts gitignore
- 创建/更新 `.gitignore` 添加 `android/app/build/` 和 `android/build/`

#### 3.2 analysis_options.yaml 启用严格模式
- 添加 `strict-casts: true`、`strict-inference: true`、`strict-raw-types: true`

---

### 文件变更汇总

| 文件 | 改动类型 | 涉及阶段 |
|------|---------|---------|
| `lib/pages/lock_screen_page.dart` | 重构 — 添加 PIN 界面 | 一 |
| `lib/providers/auth_state.dart` | 扩展 — 添加 PIN 方法 | 一 |
| `lib/pages/settings_page.dart` | 修复 — 清除按钮 + 生物锁即时生效 | 一 |
| `lib/providers/language_provider.dart` | 修复 — 读写持久化 | 一 |
| `lib/models/settings_state.dart` | 扩展 — 添加 languageCode 字段 | 一 |
| `lib/providers/providers.dart` | 修复 — 初始化恢复语言 | 一 |
| `lib/pages/profile_page.dart` | 实现 — 按钮功能 | 一 |
| `lib/theme/comiket_theme.dart` | 修复 — 颜色对比度 | 二 |
| `lib/services/storage_service.dart` | 修复 — 添加错误日志 | 二 |
| `lib/main.dart` | 优化 — Google Fonts 预加载 | 二 |
| `lib/pages/scan_page.dart` | 优化 — Timer 安全 | 二 |
| `.gitignore` | 新增 — build artifacts | 三 |
| `analysis_options.yaml` | 优化 — 严格模式 | 三 |

### 测试验证
- 每个阶段完成后执行 `flutter analyze` 确保零 Error
- 执行现有单元测试：`flutter test`
- 手动验证：生物锁流程、设置持久化、主题切换
