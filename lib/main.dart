import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:opennutritracker/core/data/data_source/user_data_source.dart';
import 'package:opennutritracker/core/data/repository/config_repository.dart';
import 'package:opennutritracker/core/domain/entity/app_theme_entity.dart';
import 'package:opennutritracker/core/presentation/main_screen.dart';
import 'package:opennutritracker/core/presentation/widgets/image_full_screen.dart';
import 'package:opennutritracker/core/styles/color_schemes.dart';
import 'package:opennutritracker/core/styles/fonts.dart';
import 'package:opennutritracker/core/utils/app_navigator.dart';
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
import 'package:opennutritracker/features/exercise/run_workout_page.dart';
import 'package:opennutritracker/features/exercise/workout_detail_screen.dart';
import 'package:opennutritracker/features/onboarding/onboarding_screen.dart';
import 'package:opennutritracker/features/scanner/scanner_screen.dart';
import 'package:opennutritracker/features/meal_detail/meal_detail_screen.dart';
import 'package:opennutritracker/features/settings/settings_screen.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:opennutritracker/core/services/run_foreground_task_service.dart';
import 'package:opennutritracker/core/services/run_tracking_service.dart';

bool _preUserInitialized = false;
AppThemeEntity _preAppTheme = AppThemeEntity.light;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LoggerConfig.intiLogger();
  if (!kIsWeb) {
    FlutterForegroundTask.initCommunicationPort();
    await RunForegroundTaskService.init();
  }

  try {
    await initLocator().timeout(const Duration(seconds: 30));
    await locator<RunTrackingService>()
        .initialize()
        .timeout(const Duration(seconds: 8));
    final configRepo = locator<ConfigRepository>();
    _preAppTheme = await configRepo.getConfigAppTheme();
    final hasHiveData = await locator<UserDataSource>().hasUserData();
    final hasSupabaseSession =
        Supabase.instance.client.auth.currentSession != null;
    _preUserInitialized = hasHiveData || hasSupabaseSession;
  } catch (_) {
    _preUserInitialized = false;
    _preAppTheme = AppThemeEntity.light;
  }

  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(
          create: (_) => ThemeModeProvider(appTheme: _preAppTheme)),
      ChangeNotifierProvider(create: (_) => LocaleProvider()),
    ],
    child: OpenNutriTrackerApp(userInitialized: _preUserInitialized),
  ));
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
      navigatorKey: appNavigatorKey,
      locale: localeProvider.locale,
      theme: ThemeData(
          useMaterial3: true,
          colorScheme: lightColorScheme,
          textTheme: appTextTheme,
          scaffoldBackgroundColor: lightColorScheme.surface,
          appBarTheme: AppBarTheme(
            centerTitle: true,
            elevation: 0,
            scrolledUnderElevation: 0,
            backgroundColor: lightColorScheme.surface.withOpacity(0.78),
            foregroundColor: lightColorScheme.onSurface,
            titleTextStyle: appTextTheme.titleLarge?.copyWith(
              color: lightColorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
            iconTheme: const IconThemeData(size: 22),
          ),
          iconButtonTheme: IconButtonThemeData(
            style: IconButton.styleFrom(
              minimumSize: const Size.square(44),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          )),
      darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: darkColorScheme,
          textTheme: appTextTheme,
          scaffoldBackgroundColor: darkColorScheme.surface,
          appBarTheme: AppBarTheme(
            centerTitle: true,
            elevation: 0,
            scrolledUnderElevation: 0,
            backgroundColor: darkColorScheme.surface.withOpacity(0.78),
            foregroundColor: darkColorScheme.onSurface,
            titleTextStyle: appTextTheme.titleLarge?.copyWith(
              color: darkColorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
            iconTheme: const IconThemeData(size: 22),
          ),
          iconButtonTheme: IconButtonThemeData(
            style: IconButton.styleFrom(
              minimumSize: const Size.square(44),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          )),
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
        NavigationOptions.workoutDetailRoute: (context) =>
            const WorkoutDetailScreen(),
        NavigationOptions.runWorkoutRoute: (context) => const RunWorkoutPage(),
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
