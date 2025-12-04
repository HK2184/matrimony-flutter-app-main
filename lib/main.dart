import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'Controller/screen_controller.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:bright_weddings/Controller/new_registration_controller.dart';
import 'View/Profile/ProfileDetails/profile_details.dart';
import 'View/Dashboard/dashboard_mob.dart';
import 'View/Dashboard/dashboard_demo.dart';
import 'Helper/size_config.dart';
import 'View/Login/home.dart';
import 'View/Discover/discover_page.dart';
import 'firebase_options.dart';
import 'View/Login/login_mobile.dart';
import 'View/Login/login_web.dart';
import 'View/Login/responsive_login.dart';
import 'View/Login/auth_wrapper.dart';
import 'View/Login/login_web_simple.dart';
import 'View/Login/login_fallback.dart';
import 'View/Login/login_original_firebase.dart';
import 'Controller/auth_controller.dart';
import 'Controller/edit_profile_controller.dart';
import 'Controller/profile_controller.dart';
import 'Controller/animation_controller.dart' as custom;
import 'theme/theme_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

// Firebase Analytics instance
late FirebaseAnalytics analytics;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for offline storage
  await Hive.initFlutter();

  bool firebaseInitialized = false;
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      // Initialize Firebase Analytics
      analytics = FirebaseAnalytics.instance;

      // Setup Crashlytics
      FlutterError.onError = (errorDetails) {
        FirebaseCrashlytics.instance.recordFlutterError(errorDetails);
      };
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };

      // Connect to emulators ONLY in debug mode
      if (kDebugMode) {
        try {
          // await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
          // FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
          // FirebaseStorage.instance.useStorageEmulator('localhost', 9199);
          // print("Connected to Firebase emulators");
        } catch (e) {
          print("Emulator connection error: $e");
        }
      }

      // Initialize Push Notifications
      await _initializePushNotifications();

      // Test Firebase Auth
      try {
        FirebaseAuth.instance.authStateChanges().listen((user) {
          // This listener helps initialize Firebase Auth properly
        });
        firebaseInitialized = true;
        print("Firebase and Firebase Auth initialized successfully");
      } catch (authError) {
        print("Firebase Auth initialization failed: $authError");
        firebaseInitialized = false;
      }
    }
  } catch (e) {
    print("Firebase initialization failed: $e");
    FirebaseCrashlytics.instance.recordError(e, StackTrace.current);
    firebaseInitialized = false;
  }

  // Initialize GetX controllers with error handling
  try {
    Get.put(ScreenController());
    Get.put(NewRegistrationController());
    Get.put(AuthController());
    Get.put(EditProfileController());
    Get.put(ProfileController());
    Get.put(custom.AnimationController());
    Get.put(ThemeController());
    print("Controllers initialized successfully");
  } catch (e) {
    print("Controller initialization error: $e");
    FirebaseCrashlytics.instance.recordError(e, StackTrace.current);
  }

  runApp(MyApp(firebaseEnabled: firebaseInitialized));
}

Future<void> _initializePushNotifications() async {
  try {
    final messaging = FirebaseMessaging.instance;

    // Request permission
    final settings = await messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission for notifications');

      // Get FCM token
      final token = await messaging.getToken();
      print('FCM Token: $token');

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('Got a message while in the foreground!');
        print('Message data: ${message.data}');
        if (message.notification != null) {
          print(
              'Message also contained a notification: ${message.notification}');
        }
      });
    }
  } catch (e) {
    print("Push notification initialization error: $e");
    FirebaseCrashlytics.instance.recordError(e, StackTrace.current);
  }
}

class MyApp extends StatefulWidget {
  final bool firebaseEnabled;

  const MyApp({super.key, this.firebaseEnabled = false});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Connectivity _connectivity;
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
  ConnectivityResult _currentConnection = ConnectivityResult.none;

  @override
  void initState() {
    super.initState();
    _connectivity = Connectivity();
    _initConnectivity();
  }

  Future<void> _initConnectivity() async {
    _connectivitySubscription =
        _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
  }

  void _updateConnectionStatus(List<ConnectivityResult> result) {
    final isConnected = !result.contains(ConnectivityResult.none);

    if (isConnected != (_currentConnection != ConnectivityResult.none)) {
      setState(() {
        _currentConnection =
            isConnected ? ConnectivityResult.wifi : ConnectivityResult.none;
      });

      print('Connectivity status: $result');
      if (!isConnected) {
        analytics.logEvent(
          name: 'offline_mode_detected',
          parameters: {'timestamp': DateTime.now().toString()},
        );
        Get.snackbar(
          'Offline',
          'You are offline. Some features may be limited.',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        analytics.logEvent(
          name: 'online_mode_detected',
          parameters: {'timestamp': DateTime.now().toString()},
        );
        Get.snackbar(
          'Online',
          'Connection restored!',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  @override
  void dispose() {
    _connectivitySubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (themeController) => GetMaterialApp(
        title: "Bright Weddings",
        theme: ThemeController.lightTheme,
        darkTheme: ThemeController.darkTheme,
        themeMode: themeController.themeMode,
        home: SizeConfigWrapper(child: AuthWrapper()),
        routes: {
          '/LoginMobile': (context) => LoginMobile(),
        },
        builder: EasyLoading.init(),
      ),
    );
  }
}

// Wrapper to handle SizeConfig initialization
class SizeConfigWrapper extends StatefulWidget {
  final Widget child;

  const SizeConfigWrapper({super.key, required this.child});

  @override
  State<SizeConfigWrapper> createState() => _SizeConfigWrapperState();
}

class _SizeConfigWrapperState extends State<SizeConfigWrapper> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final constraints = MediaQuery.of(context);
    SizeConfig.init(
      BoxConstraints(
        maxWidth: constraints.size.width,
        maxHeight: constraints.size.height,
      ),
      MediaQuery.of(context).orientation,
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
