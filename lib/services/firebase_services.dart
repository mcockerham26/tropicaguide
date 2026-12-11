import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class FirebaseServices {
  static final ValueNotifier<String> welcomeMessage = ValueNotifier(
    'Plan your next adventure!',
  );

  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<void> initialize() async {
    if (isAndroid) {
      try {
        FlutterError.onError =
            FirebaseCrashlytics.instance.recordFlutterFatalError;

        PlatformDispatcher.instance.onError = (error, stack) {
          FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
          return true;
        };

        debugPrint('Crashlytics initialized.');
      } catch (e) {
        debugPrint('Crashlytics unavailable: $e');
      }
    }

    unawaited(initializeAnalytics());
    unawaited(initializeRemoteConfig());

    if (isAndroid) {
      unawaited(initializeMessaging());
    }
  }

  static Future<void> initializeAnalytics() async {
    try {
      if (await FirebaseAnalytics.instance.isSupported()) {
        await FirebaseAnalytics.instance.logEvent(name: 'tropicaguide_started');
        debugPrint('Analytics initialized.');
      }
    } catch (e) {
      debugPrint('Analytics unavailable: $e');
    }
  }

  static Future<void> track(String event) async {
    try {
      if (await FirebaseAnalytics.instance.isSupported()) {
        await FirebaseAnalytics.instance.logEvent(name: event);
      }
    } catch (e) {
      debugPrint('Analytics event unavailable: $e');
    }
  }

  static Future<void> initializeRemoteConfig() async {
    try {
      final config = FirebaseRemoteConfig.instance;

      await config.setDefaults({
        'welcome_message': 'Plan your next adventure!',
      });

      await config.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: const Duration(minutes: 5),
        ),
      );

      await config.fetchAndActivate();

      welcomeMessage.value = config.getString('welcome_message');

      debugPrint('Remote Config initialized.');
    } catch (e) {
      debugPrint('Remote Config using local defaults: $e');
    }
  }

  static Future<void> initializeMessaging() async {
    try {
      final messaging = FirebaseMessaging.instance;

      final settings = await messaging.requestPermission();

      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        debugPrint('Notification permission denied.');
        return;
      }

      final token = await messaging.getToken();

      debugPrint(
        token == null
            ? 'Messaging token unavailable.'
            : 'Messaging token registered.',
      );

      FirebaseMessaging.onMessage.listen((message) {
        debugPrint('Foreground notification received.');
      });
    } catch (e) {
      debugPrint('Messaging unavailable: $e');
    }
  }
}
