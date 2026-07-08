import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'providers/app_state.dart';
import 'providers/language_provider.dart';
import 'l10n/app_localizations.dart';
import 'pages/token_list_page.dart';
import 'pages/token_detail_page.dart';
import 'pages/scan_page.dart';
import 'pages/profile_page.dart';
import 'pages/settings_page.dart';
import 'widgets/bottom_nav.dart';
import 'widgets/grid_pattern.dart';
import 'widgets/scanline_overlay.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppThemeProvider()),
        ChangeNotifierProvider(create: (_) => AppState()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: Consumer2<AppThemeProvider, LanguageProvider>(
        builder: (context, themeProvider, languageProvider, _) {
          return MaterialApp(
            title: 'iSOLO Authenticator',
            debugShowCheckedModeBanner: false,
            theme: themeProvider.materialTheme,
            locale: languageProvider.locale,
            localizationsDelegates: const [
              AppLocalizationsDelegate(),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en'),
              Locale('zh'),
            ],
            initialRoute: '/',
            routes: {
              '/': (context) => const HomeScreen(),
              '/token-detail': (context) {
                final args = ModalRoute.of(context)!.settings.arguments
                    as String?;
                return TokenDetailPage(tokenId: args ?? '');
              },
            },
          );
        },
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    TokenListPage(),
    ScanPage(),
    SettingsPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<AppThemeProvider>(context).theme;

    return Scaffold(
      backgroundColor: theme.bgPrimary,
      bottomNavigationBar: BottomNav(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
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
              Positioned.fill(
                child: Container(color: theme.bgPrimary),
              ),
              const GridPattern(),
              const ScanlineOverlay(),
              Positioned.fill(
                left: leftPadding,
                right: constraints.maxWidth > 768 ? leftPadding : 0,
                child: Container(
                  width: contentWidth,
                  decoration: BoxDecoration(
                    border: constraints.maxWidth > 768
                        ? Border(
                            left: BorderSide(
                                color: theme.borderDefault, width: 1),
                            right: BorderSide(
                                color: theme.borderDefault, width: 1),
                          )
                        : null,
                  ),
                  child: IndexedStack(
                    index: _currentIndex,
                    children: _pages,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
