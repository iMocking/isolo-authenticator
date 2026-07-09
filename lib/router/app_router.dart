import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/providers.dart';
import '../pages/token_list_page.dart';
import '../pages/token_detail_page.dart';
import '../pages/scan_page.dart';
import '../pages/settings_page.dart';
import '../pages/profile_page.dart';
import '../pages/lock_screen_page.dart';
import '../main.dart';

/// 路由名称常量
class RouteNames {
  static const lock = 'lock';
  static const tokens = 'tokens';
  static const tokenDetail = 'token-detail';
  static const scan = 'scan';
  static const settings = 'settings';
  static const profile = 'profile';
}

/// GoRouter 路由配置 Provider
///
/// 【CTO】架构决策：
/// - 使用 go_router 替代 Navigator 1.0，提供声明式路由和类型安全参数
/// - AuthStateNotifier 作为 refreshListenable，认证状态变更时触发重定向
/// - 生物锁未解锁时强制跳转到 /lock 页面
/// - 使用 StatefulShellRoute 实现底部导航栏的持久化页面状态
final routerProvider = Provider<GoRouter>((ref) {
  final authNotifier = ref.watch(authStateProvider);

  return GoRouter(
    refreshListenable: authNotifier,
    initialLocation: '/tokens',
    debugLogDiagnostics: false,

    redirect: (context, state) {
      // 通过 ProviderScope 容器读取最新认证状态
      final container = ProviderScope.containerOf(context, listen: false);
      final authState = container.read(authStateSnapshotProvider);
      final location = state.matchedLocation;

      final isLockRoute = location.startsWith('/lock');

      // 【错误场景】生物锁已启用但未解锁 → 重定向到锁屏
      if (authState.isLocked && !isLockRoute) {
        return '/lock';
      }

      // 【错误场景】已解锁但在锁屏页 → 重定向到首页
      if (!authState.isLocked && isLockRoute) {
        return '/tokens';
      }

      return null;
    },

    routes: [
      // 锁屏（独立于底部导航之外）
      GoRoute(
        path: '/lock',
        name: RouteNames.lock,
        builder: (context, state) => const LockScreenPage(),
      ),

      // 底部导航壳路由（含四个 Tab 页面）
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return HomeScreen(navigationShell: navigationShell);
        },
        branches: [
          // Tab 0: 令牌列表
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tokens',
                name: RouteNames.tokens,
                builder: (context, state) => const TokenListPage(),
                routes: [
                  GoRoute(
                    path: ':id',
                    name: RouteNames.tokenDetail,
                    builder: (context, state) {
                      final id = state.pathParameters['id'] ?? '';
                      return TokenDetailPage(tokenId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          // Tab 1: 扫码
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/scan',
                name: RouteNames.scan,
                builder: (context, state) => const ScanPage(),
              ),
            ],
          ),
          // Tab 2: 设置
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                name: RouteNames.settings,
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
          // Tab 3: 档案
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                name: RouteNames.profile,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
    ],

    // 错误页面
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('页面未找到: ${state.error?.message ?? state.matchedLocation}'),
      ),
    ),
  );
});
