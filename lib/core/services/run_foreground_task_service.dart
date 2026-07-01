import 'package:flutter/foundation.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:opennutritracker/core/utils/app_navigator.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';

const int _runServiceId = 4041;
const String _notificationIconMeta = 'fuelfit_notification_icon';

@pragma('vm:entry-point')
void runForegroundTaskStartCallback() {
  if (kIsWeb) {
    return;
  }
  FlutterForegroundTask.setTaskHandler(_RunTaskHandler());
}

class _RunTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {}

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}

  @override
  void onNotificationPressed() {
    FlutterForegroundTask.sendDataToMain('onNotificationPressed');
  }
}

class RunForegroundTaskService {
  static bool _callbackRegistered = false;

  static Future<void> init() async {
    if (kIsWeb) {
      return;
    }
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'fuelfit_run_tracking_v2',
        channelName: 'Run tracking',
        channelDescription: 'Shows ongoing run tracking updates.',
        channelImportance: NotificationChannelImportance.DEFAULT,
        priority: NotificationPriority.DEFAULT,
        enableVibration: true,
        playSound: false,
        showWhen: false,
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: true,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(5000),
        autoRunOnBoot: false,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
  }

  static Future<bool> isRunning() {
    if (kIsWeb) {
      return Future.value(false);
    }
    return FlutterForegroundTask.isRunningService;
  }

  static Future<void> start({
    required String title,
    required String text,
  }) async {
    if (kIsWeb) {
      return;
    }
    await FlutterForegroundTask.startService(
      serviceId: _runServiceId,
      serviceTypes: const [
        ForegroundServiceTypes.location,
        ForegroundServiceTypes.health,
      ],
      notificationTitle: title,
      notificationText: text,
      notificationIcon: const NotificationIcon(
        metaDataName: _notificationIconMeta,
      ),
      notificationInitialRoute: NavigationOptions.runWorkoutRoute,
      callback: runForegroundTaskStartCallback,
    );
    _registerTaskCallback();
  }

  static Future<void> update({
    required String title,
    required String text,
  }) async {
    if (kIsWeb) {
      return;
    }
    if (!await isRunning()) return;
    await FlutterForegroundTask.updateService(
      notificationTitle: title,
      notificationText: text,
      notificationIcon: const NotificationIcon(
        metaDataName: _notificationIconMeta,
      ),
      notificationInitialRoute: NavigationOptions.runWorkoutRoute,
    );
  }

  static Future<void> stop() async {
    if (kIsWeb) {
      return;
    }
    if (!await isRunning()) return;
    await FlutterForegroundTask.stopService();
    if (_callbackRegistered) {
      FlutterForegroundTask.removeTaskDataCallback(_onTaskData);
      _callbackRegistered = false;
    }
  }

  static void _registerTaskCallback() {
    if (kIsWeb) {
      return;
    }
    if (_callbackRegistered) return;
    _callbackRegistered = true;
    FlutterForegroundTask.addTaskDataCallback(_onTaskData);
  }

  static void _onTaskData(Object data) {
    if (data == 'onNotificationPressed') {
      appNavigatorKey.currentState
          ?.pushNamed(NavigationOptions.runWorkoutRoute);
    }
  }
}
