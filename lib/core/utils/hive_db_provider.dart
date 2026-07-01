import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:opennutritracker/core/data/data_source/user_activity_dbo.dart';
import 'package:opennutritracker/core/data/dbo/app_theme_dbo.dart';
import 'package:opennutritracker/core/data/dbo/config_dbo.dart';
import 'package:opennutritracker/core/data/dbo/intake_dbo.dart';
import 'package:opennutritracker/core/data/dbo/intake_type_dbo.dart';
import 'package:opennutritracker/core/data/dbo/physical_activity_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_dbo.dart';
import 'package:opennutritracker/core/data/dbo/meal_nutriments_dbo.dart';
import 'package:opennutritracker/core/data/dbo/tracked_day_dbo.dart';
import 'package:opennutritracker/core/data/dbo/user_dbo.dart';
import 'package:opennutritracker/core/data/dbo/user_gender_dbo.dart';
import 'package:opennutritracker/core/data/dbo/user_pal_dbo.dart';
import 'package:opennutritracker/core/data/dbo/user_weight_goal_dbo.dart';

class HiveDBProvider extends ChangeNotifier {
  static const configBoxName = 'ConfigBox';
  static const intakeBoxName = 'IntakeBox';
  static const userActivityBoxName = 'UserActivityBox';
  static const userBoxName = 'UserBox';
  static const trackedDayBoxName = 'TrackedDayBox';

  late Box<ConfigDBO> configBox;
  late Box<IntakeDBO> intakeBox;
  late Box<UserActivityDBO> userActivityBox;
  late Box<UserDBO> userBox;
  late Box<TrackedDayDBO> trackedDayBox;

  Future<void> initHiveDB(Uint8List encryptionKey) async {
    await Hive.initFlutter();

    void registerAdapterIfNeeded<T>(TypeAdapter<T> adapter) {
      if (!Hive.isAdapterRegistered(adapter.typeId)) {
        Hive.registerAdapter(adapter);
      }
    }

    registerAdapterIfNeeded(ConfigDBOAdapter());
    registerAdapterIfNeeded(IntakeDBOAdapter());
    registerAdapterIfNeeded(MealDBOAdapter());
    registerAdapterIfNeeded(MealNutrimentsDBOAdapter());
    registerAdapterIfNeeded(MealSourceDBOAdapter());
    registerAdapterIfNeeded(IntakeTypeDBOAdapter());
    registerAdapterIfNeeded(UserDBOAdapter());
    registerAdapterIfNeeded(UserGenderDBOAdapter());
    registerAdapterIfNeeded(UserWeightGoalDBOAdapter());
    registerAdapterIfNeeded(UserPALDBOAdapter());
    registerAdapterIfNeeded(TrackedDayDBOAdapter());
    registerAdapterIfNeeded(UserActivityDBOAdapter());
    registerAdapterIfNeeded(PhysicalActivityDBOAdapter());
    registerAdapterIfNeeded(PhysicalActivityTypeDBOAdapter());
    registerAdapterIfNeeded(AppThemeDBOAdapter());

    configBox = await Hive.openBox(configBoxName);
    intakeBox = await Hive.openBox(intakeBoxName);
    userActivityBox = await Hive.openBox(userActivityBoxName);
    userBox = await Hive.openBox(userBoxName);
    trackedDayBox = await Hive.openBox(trackedDayBoxName);
  }

  static generateNewHiveEncryptionKey() => Hive.generateSecureKey();
}
