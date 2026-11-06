import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/theme.dart';
import 'config/routes.dart';
import 'providers/profile_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/course_provider.dart';
import 'providers/quiz_provider.dart';
import 'services/ad_service.dart';
import 'services/entitlement_service.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/home_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/exam_screen.dart';
import 'screens/leaderboard_screen.dart';
import 'screens/invite_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/about_screen.dart';
import 'screens/shop_screen.dart';
import 'screens/badges_screen.dart';
import 'screens/activation_screen.dart';
import 'screens/study_materials_screen.dart';
import 'screens/career_paths_screen.dart';
import 'screens/subject_combination_screen.dart';

class JambCbtApp extends StatefulWidget {
  const JambCbtApp({super.key});

  @override
  State<JambCbtApp> createState() => _JambCbtAppState();
}

class _JambCbtAppState extends State<JambCbtApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Initialize offline cryptographic entitlement verification
    EntitlementService.instance.init();

    Future.delayed(const Duration(seconds: 2), () {
      // Never show ads if Premium is active
      if (mounted && !EntitlementService.instance.isPremium) {
        AdService.instance.handleAppOpened();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (!EntitlementService.instance.isPremium) {
        AdService.instance.handleAppOpened();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => CourseProvider()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
        ChangeNotifierProvider.value(value: EntitlementService.instance),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, _) {
          final isDarkMode = settingsProvider.settings.isDarkMode;
          AppColors.isDark = isDarkMode;
          return MaterialApp(
            title: 'JAMB CBT Premium',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
            builder: (context, child) => AppThemeScope(
              isDark: isDarkMode,
              child: child ?? const SizedBox.shrink(),
            ),
            initialRoute: AppRoutes.splash,
            routes: {
              AppRoutes.splash: (context) => const SplashScreen(),
              AppRoutes.onboarding: (context) => const OnboardingScreen(),
              AppRoutes.home: (context) => const HomeScreen(),
              AppRoutes.practice: (context) => const PracticeScreen(),
              AppRoutes.exam: (context) => const ExamScreen(),
              AppRoutes.leaderboard: (context) => const LeaderboardScreen(),
              AppRoutes.invite: (context) => const InviteScreen(),
              AppRoutes.settings: (context) => const SettingsScreen(),
              AppRoutes.about: (context) => const AboutScreen(),
              AppRoutes.shop: (context) => const ShopScreen(),
              AppRoutes.badges: (context) => const BadgesScreen(),
              AppRoutes.activation: (context) => const ActivationScreen(),
              AppRoutes.materials: (context) => const StudyMaterialsScreen(),
              AppRoutes.careerPaths: (context) => const CareerPathsScreen(),
              AppRoutes.subjectChecker: (context) =>
                  const SubjectCombinationScreen(),
            },
            onUnknownRoute: (settings) => MaterialPageRoute(
              builder: (_) => const Scaffold(
                body: Center(child: Text('Page not found')),
              ),
            ),
          );
        },
      ),
    );
  }
}
