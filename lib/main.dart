import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'providers/providers.dart';
import 'router/app_router.dart';
import 'l10n/app_localizations.dart';
import 'widgets/grid_pattern.dart';
import 'widgets/scanline_overlay.dart';
import 'widgets/bottom_nav.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // 锁定竖屏
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(
    const ProviderScope(
      child: AppInitializer(),
    ),
  );
}

/// 应用初始化包装器
///
/// 等待异步初始化（数据加载、设置恢复）完成后才渲染主界面。
class AppInitializer extends ConsumerStatefulWidget {
  const AppInitializer({super.key});

  @override
  ConsumerState<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends ConsumerState<AppInitializer> {
  @override
  void initState() {
    super.initState();
    // 触发异步初始化
    Future.microtask(() {
      ref.read(appInitProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final initAsync = ref.watch(appInitProvider);

    return initAsync.when(
      data: (_) => const IsoloAuthenticatorApp(),
      loading: () => const _SplashScreen(),
      error: (err, stack) {
        // 【错误处理】初始化失败不应阻止App启动
        return const IsoloAuthenticatorApp();
      },
    );
  }
}

/// 启动闪屏
class _SplashScreen extends ConsumerWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider).theme;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: theme.bgPrimary,
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(theme.primary),
          ),
        ),
      ),
    );
  }
}

/// 主应用
class IsoloAuthenticatorApp extends ConsumerWidget {
  const IsoloAuthenticatorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tProv = ref.watch(themeProvider);
    final langProv = ref.watch(languageProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'iSOLO Authenticator',
      debugShowCheckedModeBanner: false,
      theme: tProv.materialTheme,
      locale: langProv.locale,
      routerConfig: router,
      localizationsDelegates: [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('zh'),
      ],
    );
  }
}

// ============================================================
// 首页（底部导航 + 背景装饰）— StatefulShellRoute 壳
// ============================================================

/// 首页（带底部导航和舱壁背景）
///
/// 作为 StatefulShellRoute 的壳，接收 navigationShell 管理底部导航切换。
/// GridPattern / ScanlineOverlay 背景装饰在此统一绘制。
class HomeScreen extends ConsumerStatefulWidget {
  final StatefulNavigationShell navigationShell;

  const HomeScreen({super.key, required this.navigationShell});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifeState) {
    // 【生物锁】App 进入后台 → 锁定
    if (lifeState == AppLifecycleState.paused) {
      ref.read(authStateProvider).resetLock();
    }
  }

  /// 切换 Tab
  void _onTabTap(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
    // 通知各页面 tab 可见性变化
    ref.read(isScanTabActiveProvider.notifier).state = (index == 1);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider).theme;
    final currentIndex = widget.navigationShell.currentIndex;

    return Scaffold(
      backgroundColor: theme.bgPrimary,
      bottomNavigationBar: BottomNav(
        currentIndex: currentIndex,
        onTap: _onTabTap,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          double contentWidth = constraints.maxWidth;
          double leftPadding = 0;

          if (constraints.maxWidth > 768) {
            contentWidth = 768;
            leftPadding = (constraints.maxWidth - 768) / 2;
          }

          return Stack(
            children: [
              // 背景
              Positioned.fill(
                child: Container(color: theme.bgPrimary),
              ),
              const GridPattern(),
              const ScanlineOverlay(),
              // 内容区（桌面端居中限制宽度）
              Positioned.fill(
                left: leftPadding,
                right: constraints.maxWidth > 768 ? leftPadding : 0,
                child: Container(
                  width: contentWidth,
                  decoration: constraints.maxWidth > 768
                      ? BoxDecoration(
                          border: Border(
                            left: BorderSide(
                                color: theme.borderDefault, width: 1),
                            right: BorderSide(
                                color: theme.borderDefault, width: 1),
                          ),
                        )
                      : null,
                  child: widget.navigationShell,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
