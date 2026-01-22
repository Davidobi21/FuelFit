import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:logging/logging.dart';
import 'package:opennutritracker/core/data/data_source/user_data_source.dart';
import 'package:opennutritracker/core/data/repository/config_repository.dart';
import 'package:opennutritracker/core/domain/entity/app_theme_entity.dart';
import 'package:opennutritracker/core/presentation/main_screen.dart';
import 'package:opennutritracker/core/presentation/widgets/image_full_screen.dart';
import 'package:opennutritracker/core/presentation/widgets/splash_screen.dart';
import 'package:opennutritracker/core/styles/color_schemes.dart';
import 'package:opennutritracker/core/styles/fonts.dart';
import 'package:opennutritracker/core/utils/env.dart';
import 'package:opennutritracker/core/utils/locale_provider.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/logger_config.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/core/utils/theme_mode_provider.dart';
import 'package:opennutritracker/features/activity_detail/activity_detail_screen.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_screen.dart';
import 'package:opennutritracker/features/add_meal/presentation/create_meal_screen.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_food_screen.dart';
import 'package:opennutritracker/features/add_meal/presentation/food_detail_screen.dart';
import 'package:opennutritracker/features/add_activity/presentation/add_activity_screen.dart';
import 'package:opennutritracker/features/edit_meal/presentation/edit_meal_screen.dart';
import 'package:opennutritracker/features/onboarding/onboarding_screen.dart';
import 'package:opennutritracker/features/scanner/scanner_screen.dart';
import 'package:opennutritracker/features/meal_detail/meal_detail_screen.dart';
import 'package:opennutritracker/features/settings/settings_screen.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LoggerConfig.intiLogger();

  // Start app with providers
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(
          create: (_) => ThemeModeProvider(appTheme: AppThemeEntity.light)),
      ChangeNotifierProvider(create: (_) => LocaleProvider()),
    ],
    child: const _RootApp(),
  ));
}

class _RootApp extends StatefulWidget {
  const _RootApp({super.key});

  @override
  State<_RootApp> createState() => _RootAppState();
}

class _RootAppState extends State<_RootApp> {
  bool _initialized = false;
  bool _isUserInitialized = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final log = Logger('main');

    final startTime = DateTime.now();

    await initLocator();

    final configRepo = locator<ConfigRepository>();

    final hasAcceptedAnonymousData =
        await configRepo.getConfigHasAcceptedAnonymousData();
    final savedAppTheme = await configRepo.getConfigAppTheme();

    // Check if user is initialized from EITHER Hive OR Supabase
    final hasHiveData = await locator<UserDataSource>().hasUserData();
    final hasSupabaseSession =
        Supabase.instance.client.auth.currentSession != null;
    final isUserInitialized = hasHiveData || hasSupabaseSession;

    log.info(
        'User initialization check: Hive=$hasHiveData, Supabase=$hasSupabaseSession, Final=$isUserInitialized');

    // Update the ThemeModeProvider to the saved preference
    final themeProvider =
        Provider.of<ThemeModeProvider>(context, listen: false);
    themeProvider.updateTheme(savedAppTheme);

    // Initialize Sentry if required
    if (kReleaseMode && hasAcceptedAnonymousData) {
      log.info('Starting Sentry reporting ...');
      await SentryFlutter.init((options) {
        options.dsn = Env.sentryDns;
        options.tracesSampleRate = 1.0;
      });
    }

    // Ensure the splash screen remains visible for at least 4 seconds
    final elapsed = DateTime.now().difference(startTime);
    const minDisplay = Duration(seconds: 4);
    if (elapsed < minDisplay) {
      await Future.delayed(minDisplay - elapsed);
    }

    setState(() {
      _isUserInitialized = isUserInitialized;
      _initialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);

    // While not initialized show a simple splash screen with light theme.
    if (!_initialized) {
      return MaterialApp(
        onGenerateTitle: (context) => S.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        locale: localeProvider.locale,
        theme: ThemeData(
            useMaterial3: true,
            colorScheme: lightColorScheme,
            textTheme: appTextTheme),
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        home: SplashScreen(),
      );
    }

    // Once initialized, show the main app which will use the ThemeModeProvider
    return OpenNutriTrackerApp(userInitialized: _isUserInitialized);
  }
}

class OpenNutriTrackerApp extends StatelessWidget {
  final bool userInitialized;

  const OpenNutriTrackerApp({super.key, required this.userInitialized});

  @override
  Widget build(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);

    return MaterialApp(
      onGenerateTitle: (context) => S.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      locale: localeProvider.locale,
      theme: ThemeData(
          useMaterial3: true,
          colorScheme: lightColorScheme,
          textTheme: appTextTheme),
      darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: darkColorScheme,
          textTheme: appTextTheme),
      themeMode: Provider.of<ThemeModeProvider>(context).themeMode,
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      initialRoute: userInitialized
          ? NavigationOptions.mainRoute
          : NavigationOptions.onboardingRoute,
      routes: {
        NavigationOptions.mainRoute: (context) => const MainScreen(),
        NavigationOptions.onboardingRoute: (context) =>
            const OnboardingScreen(),
        NavigationOptions.settingsRoute: (context) => const SettingsScreen(),
        NavigationOptions.addMealRoute: (context) => const AddMealScreen(),
        NavigationOptions.scannerRoute: (context) => const ScannerScreen(),
        NavigationOptions.mealDetailRoute: (context) =>
            const MealDetailScreen(),
        NavigationOptions.editMealRoute: (context) => const EditMealScreen(),
        NavigationOptions.addActivityRoute: (context) =>
            const AddActivityScreen(),
        NavigationOptions.activityDetailRoute: (context) =>
            const ActivityDetailScreen(),
        NavigationOptions.imageFullScreenRoute: (context) =>
            const ImageFullScreen(),
        NavigationOptions.createMealRoute: (context) =>
            const CreateMealScreen(),
        NavigationOptions.addFoodRoute: (context) => const AddFoodScreen(),
        NavigationOptions.foodDetailRoute: (context) =>
            const FoodDetailScreen(),
      },
    );
  }
}
