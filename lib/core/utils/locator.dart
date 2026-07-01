import 'dart:typed_data';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:get_it/get_it.dart';
import 'package:opennutritracker/core/data/data_source/config_data_source.dart';
import 'package:opennutritracker/core/data/data_source/intake_data_source.dart';
import 'package:opennutritracker/core/data/data_source/physical_activity_data_source.dart';
import 'package:opennutritracker/core/data/data_source/tracked_day_data_source.dart';
import 'package:opennutritracker/core/data/data_source/user_activity_data_source.dart';
import 'package:opennutritracker/core/data/data_source/user_data_source.dart';
import 'package:opennutritracker/features/nigerian_foods/data/nigerian_foods_data_source.dart';
import 'package:opennutritracker/features/daily_tracking/data/daily_tracking_data_source.dart';
import 'package:opennutritracker/features/water_tracking/data/water_tracking_data_source.dart';
import 'package:opennutritracker/core/data/repository/config_repository.dart';
import 'package:opennutritracker/core/data/repository/intake_repository.dart';
import 'package:opennutritracker/core/data/repository/physical_activity_repository.dart';
import 'package:opennutritracker/core/data/repository/tracked_day_repository.dart';
import 'package:opennutritracker/core/data/repository/user_activity_repository.dart';
import 'package:opennutritracker/core/data/repository/user_repository.dart';
import 'package:opennutritracker/core/domain/usecase/add_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/add_intake_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/add_tracked_day_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/add_user_activity_usercase.dart';
import 'package:opennutritracker/core/domain/usecase/add_user_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/delete_intake_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/delete_user_activity_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_intake_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_kcal_goal_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_macro_goal_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_physical_activity_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_tracked_day_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_user_activity_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_user_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/update_intake_usecase.dart';
import 'package:opennutritracker/core/utils/env.dart';
import 'package:opennutritracker/core/utils/hive_db_provider.dart';
import 'package:opennutritracker/core/utils/ont_image_cache_manager.dart';
import 'package:opennutritracker/core/utils/secure_app_storage_provider.dart';
import 'package:opennutritracker/core/services/health_data_service.dart';
import 'package:opennutritracker/core/services/home_refresh_service.dart';
import 'package:opennutritracker/core/services/run_tracking_service.dart';
import 'package:opennutritracker/features/activity_detail/presentation/bloc/activity_detail_bloc.dart';
import 'package:opennutritracker/features/add_activity/presentation/bloc/activities_bloc.dart';
import 'package:opennutritracker/features/add_activity/presentation/bloc/recent_activities_bloc.dart';
import 'package:opennutritracker/features/add_meal/data/data_sources/fdc_data_source.dart';
import 'package:opennutritracker/features/add_meal/data/data_sources/off_data_source.dart';
import 'package:opennutritracker/features/add_meal/data/data_sources/sp_fdc_data_source.dart';
import 'package:opennutritracker/features/add_meal/data/repository/products_repository.dart';
import 'package:opennutritracker/features/add_meal/domain/usecase/search_products_usecase.dart';
import 'package:opennutritracker/features/add_meal/presentation/bloc/add_meal_bloc.dart';
import 'package:opennutritracker/features/add_meal/presentation/bloc/food_bloc.dart';
import 'package:opennutritracker/features/add_meal/presentation/bloc/products_bloc.dart';
import 'package:opennutritracker/features/add_meal/presentation/bloc/recent_meal_bloc.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/calendar_day_bloc.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/diary_bloc.dart';
import 'package:opennutritracker/features/edit_meal/presentation/bloc/edit_meal_bloc.dart';
import 'package:opennutritracker/features/exercise/data/run_tracking_data_source.dart';
import 'package:opennutritracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:opennutritracker/features/meal_detail/presentation/bloc/meal_detail_bloc.dart';
import 'package:opennutritracker/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:opennutritracker/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:opennutritracker/features/scanner/domain/usecase/search_product_by_barcode_usecase.dart';
import 'package:opennutritracker/features/scanner/presentation/scanner_bloc.dart';
import 'package:opennutritracker/features/settings/domain/usecase/export_data_usecase.dart';
import 'package:opennutritracker/features/settings/domain/usecase/import_data_usecase.dart';
import 'package:opennutritracker/features/settings/presentation/bloc/export_import_bloc.dart';
import 'package:opennutritracker/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final locator = GetIt.instance;
bool _locatorInitialized = false;

Future<void> initLocator() async {
  if (_locatorInitialized) {
    return;
  }
  // Init secure storage and Hive database;
  final secureAppStorageProvider = SecureAppStorageProvider();
  final hiveDBProvider = HiveDBProvider();
  Uint8List encryptionKey;
  try {
    encryptionKey = await secureAppStorageProvider
        .getHiveEncryptionKey()
        .timeout(const Duration(seconds: 6));
  } catch (e) {
    encryptionKey = await secureAppStorageProvider.getHiveEncryptionKey();
  }
  await hiveDBProvider.initHiveDB(encryptionKey);

  // Backend
  try {
    await Supabase.initialize(
      url: Env.supabaseProjectUrl,
      anonKey: Env.supabaseProjectAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce, // Use PKCE flow for better security
      ),
    );
  } catch (_) {
    // Ignore if already initialized (e.g. hot restart or retry)
  }
  if (!locator.isRegistered<SupabaseClient>()) {
    locator.registerLazySingleton<SupabaseClient>(
        () => Supabase.instance.client);
  }

  // Cache manager
  locator
      .registerLazySingleton<CacheManager>(() => OntImageCacheManager.instance);

  // Health data service
  if (!locator.isRegistered<HealthDataService>()) {
    locator.registerLazySingleton<HealthDataService>(() => HealthDataService());
  }
  if (!locator.isRegistered<HomeRefreshService>()) {
    locator.registerLazySingleton<HomeRefreshService>(
        () => HomeRefreshService());
  }

  // BLoCs
  if (!locator.isRegistered<OnboardingBloc>()) {
    locator.registerLazySingleton<OnboardingBloc>(
        () => OnboardingBloc(locator(), locator()));
  }
  if (!locator.isRegistered<HomeBloc>()) {
    locator.registerLazySingleton<HomeBloc>(() => HomeBloc(
        locator(),
        locator(),
        locator(),
        locator(),
        locator(),
        locator(),
        locator(),
        locator(),
        locator(),
        locator()));
  }
  if (!locator.isRegistered<DiaryBloc>()) {
    locator.registerLazySingleton(() => DiaryBloc(locator(), locator()));
  }
  if (!locator.isRegistered<CalendarDayBloc>()) {
    locator.registerLazySingleton(() => CalendarDayBloc(
        locator(), locator(), locator(), locator(), locator(), locator()));
  }
  if (!locator.isRegistered<ProfileBloc>()) {
    locator.registerLazySingleton<ProfileBloc>(
        () => ProfileBloc(locator(), locator(), locator(), locator(), locator()));
  }
  if (!locator.isRegistered<SettingsBloc>()) {
    locator.registerLazySingleton(() =>
        SettingsBloc(locator(), locator(), locator(), locator(), locator()));
  }
  if (!locator.isRegistered<ExportImportBloc>()) {
    locator.registerFactory(() => ExportImportBloc(locator(), locator()));
  }

  if (!locator.isRegistered<ActivitiesBloc>()) {
    locator.registerFactory<ActivitiesBloc>(() => ActivitiesBloc(locator()));
  }
  if (!locator.isRegistered<RecentActivitiesBloc>()) {
    locator.registerFactory<RecentActivitiesBloc>(
        () => RecentActivitiesBloc(locator()));
  }
  if (!locator.isRegistered<ActivityDetailBloc>()) {
    locator.registerFactory<ActivityDetailBloc>(() => ActivityDetailBloc(
        locator(), locator(), locator(), locator(), locator()));
  }
  if (!locator.isRegistered<MealDetailBloc>()) {
    locator.registerFactory<MealDetailBloc>(
        () => MealDetailBloc(locator(), locator(), locator(), locator()));
  }
  if (!locator.isRegistered<ScannerBloc>()) {
    locator.registerFactory<ScannerBloc>(() => ScannerBloc(locator(), locator()));
  }
  if (!locator.isRegistered<EditMealBloc>()) {
    locator.registerFactory<EditMealBloc>(() => EditMealBloc(locator()));
  }
  if (!locator.isRegistered<AddMealBloc>()) {
    locator.registerFactory<AddMealBloc>(() => AddMealBloc(locator()));
  }
  if (!locator.isRegistered<ProductsBloc>()) {
    locator
        .registerFactory<ProductsBloc>(() => ProductsBloc(locator(), locator()));
  }
  if (!locator.isRegistered<FoodBloc>()) {
    locator.registerFactory<FoodBloc>(() => FoodBloc(locator(), locator()));
  }
  if (!locator.isRegistered<RecentMealBloc>()) {
    locator.registerFactory(() => RecentMealBloc(locator(), locator()));
  }

  // UseCases
  if (!locator.isRegistered<GetConfigUsecase>()) {
    locator.registerLazySingleton<GetConfigUsecase>(
        () => GetConfigUsecase(locator()));
  }
  if (!locator.isRegistered<AddConfigUsecase>()) {
    locator.registerLazySingleton<AddConfigUsecase>(
        () => AddConfigUsecase(locator()));
  }
  if (!locator.isRegistered<GetUserUsecase>()) {
    locator
        .registerLazySingleton<GetUserUsecase>(() => GetUserUsecase(locator()));
  }
  if (!locator.isRegistered<AddUserUsecase>()) {
    locator
        .registerLazySingleton<AddUserUsecase>(() => AddUserUsecase(locator()));
  }
  if (!locator.isRegistered<SearchProductsUseCase>()) {
    locator.registerLazySingleton<SearchProductsUseCase>(
        () => SearchProductsUseCase(locator()));
  }
  if (!locator.isRegistered<SearchProductByBarcodeUseCase>()) {
    locator.registerLazySingleton<SearchProductByBarcodeUseCase>(
        () => SearchProductByBarcodeUseCase(locator()));
  }
  if (!locator.isRegistered<GetIntakeUsecase>()) {
    locator.registerLazySingleton<GetIntakeUsecase>(
        () => GetIntakeUsecase(locator()));
  }
  if (!locator.isRegistered<AddIntakeUsecase>()) {
    locator.registerLazySingleton<AddIntakeUsecase>(
        () => AddIntakeUsecase(locator()));
  }
  if (!locator.isRegistered<DeleteIntakeUsecase>()) {
    locator.registerLazySingleton<DeleteIntakeUsecase>(
        () => DeleteIntakeUsecase(locator()));
  }
  if (!locator.isRegistered<UpdateIntakeUsecase>()) {
    locator.registerLazySingleton<UpdateIntakeUsecase>(
        () => UpdateIntakeUsecase(locator()));
  }
  if (!locator.isRegistered<GetUserActivityUsecase>()) {
    locator.registerLazySingleton<GetUserActivityUsecase>(
        () => GetUserActivityUsecase(locator()));
  }
  if (!locator.isRegistered<AddUserActivityUsecase>()) {
    locator.registerLazySingleton<AddUserActivityUsecase>(
        () => AddUserActivityUsecase(locator()));
  }
  if (!locator.isRegistered<DeleteUserActivityUsecase>()) {
    locator.registerLazySingleton<DeleteUserActivityUsecase>(
        () => DeleteUserActivityUsecase(locator()));
  }
  if (!locator.isRegistered<GetPhysicalActivityUsecase>()) {
    locator.registerLazySingleton<GetPhysicalActivityUsecase>(
        () => GetPhysicalActivityUsecase(locator()));
  }
  if (!locator.isRegistered<GetTrackedDayUsecase>()) {
    locator.registerLazySingleton<GetTrackedDayUsecase>(
        () => GetTrackedDayUsecase(locator()));
  }
  if (!locator.isRegistered<AddTrackedDayUsecase>()) {
    locator.registerLazySingleton<AddTrackedDayUsecase>(
        () => AddTrackedDayUsecase(locator()));
  }
  if (!locator.isRegistered<GetKcalGoalUsecase>()) {
    locator.registerLazySingleton(
        () => GetKcalGoalUsecase(locator(), locator(), locator()));
  }
  if (!locator.isRegistered<GetMacroGoalUsecase>()) {
    locator.registerLazySingleton(() => GetMacroGoalUsecase(locator()));
  }
  if (!locator.isRegistered<ExportDataUsecase>()) {
    locator.registerLazySingleton(
        () => ExportDataUsecase(locator(), locator(), locator()));
  }
  if (!locator.isRegistered<ImportDataUsecase>()) {
    locator.registerLazySingleton(
        () => ImportDataUsecase(locator(), locator(), locator()));
  }

  // Repositories
  if (!locator.isRegistered<ConfigRepository>()) {
    locator.registerLazySingleton(() => ConfigRepository(locator()));
  }
  if (!locator.isRegistered<UserRepository>()) {
    locator
        .registerLazySingleton<UserRepository>(() => UserRepository(locator()));
  }
  if (!locator.isRegistered<IntakeRepository>()) {
    locator.registerLazySingleton<IntakeRepository>(
        () => IntakeRepository(locator()));
  }
  if (!locator.isRegistered<ProductsRepository>()) {
    locator.registerLazySingleton<ProductsRepository>(
        () => ProductsRepository(locator(), locator(), locator()));
  }
  if (!locator.isRegistered<UserActivityRepository>()) {
    locator.registerLazySingleton<UserActivityRepository>(
        () => UserActivityRepository(locator()));
  }
  if (!locator.isRegistered<PhysicalActivityRepository>()) {
    locator.registerLazySingleton<PhysicalActivityRepository>(
        () => PhysicalActivityRepository(locator()));
  }
  if (!locator.isRegistered<TrackedDayRepository>()) {
    locator.registerLazySingleton<TrackedDayRepository>(
        () => TrackedDayRepository(locator()));
  }

  // DataSources
  if (!locator.isRegistered<ConfigDataSource>()) {
    locator.registerLazySingleton(
        () => ConfigDataSource(hiveDBProvider.configBox));
  }
  if (!locator.isRegistered<UserDataSource>()) {
    locator.registerLazySingleton<UserDataSource>(
        () => UserDataSource(hiveDBProvider.userBox));
  }
  if (!locator.isRegistered<IntakeDataSource>()) {
    locator.registerLazySingleton<IntakeDataSource>(
        () => IntakeDataSource(hiveDBProvider.intakeBox));
  }
  if (!locator.isRegistered<UserActivityDataSource>()) {
    locator.registerLazySingleton<UserActivityDataSource>(
        () => UserActivityDataSource(hiveDBProvider.userActivityBox));
  }
  if (!locator.isRegistered<PhysicalActivityDataSource>()) {
    locator.registerLazySingleton<PhysicalActivityDataSource>(
        () => PhysicalActivityDataSource());
  }
  if (!locator.isRegistered<OFFDataSource>()) {
    locator.registerLazySingleton<OFFDataSource>(() => OFFDataSource());
  }
  if (!locator.isRegistered<FDCDataSource>()) {
    locator.registerLazySingleton<FDCDataSource>(() => FDCDataSource());
  }
  if (!locator.isRegistered<SpFdcDataSource>()) {
    locator.registerLazySingleton<SpFdcDataSource>(() => SpFdcDataSource());
  }
  if (!locator.isRegistered<TrackedDayDataSource>()) {
    locator.registerLazySingleton<TrackedDayDataSource>(
        () => TrackedDayDataSource(hiveDBProvider.trackedDayBox));
  }
  if (!locator.isRegistered<NigerianFoodsDataSource>()) {
    locator.registerLazySingleton<NigerianFoodsDataSource>(
        () => NigerianFoodsDataSource(locator()));
  }
  if (!locator.isRegistered<DailyTrackingDataSource>()) {
    locator.registerLazySingleton<DailyTrackingDataSource>(
        () => DailyTrackingDataSource(locator()));
  }
  if (!locator.isRegistered<RunTrackingDataSource>()) {
    locator.registerLazySingleton<RunTrackingDataSource>(
        () => RunTrackingDataSource(locator()));
  }
  if (!locator.isRegistered<WaterTrackingDataSource>()) {
    locator.registerLazySingleton<WaterTrackingDataSource>(
        () => WaterTrackingDataSource(locator()));
  }

  if (!locator.isRegistered<RunTrackingService>()) {
    locator.registerLazySingleton<RunTrackingService>(
        () => RunTrackingService(locator()));
  }

  await _initializeConfig(locator());
  _locatorInitialized = true;
}

Future<void> _initializeConfig(ConfigDataSource configDataSource) async {
  if (!await configDataSource.configInitialized()) {
    configDataSource.initializeConfig();
  }
}
