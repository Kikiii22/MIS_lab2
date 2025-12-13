import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:mis_lab2/services/firebase.dart';
import 'package:mis_lab2/services/notification_service.dart';

import 'firebase_options.dart';
import 'screens/category_list_screen.dart';
import 'screens/meal_list_screen.dart';
import 'screens/meal_details_screen.dart';

/// 🔔 Background notification handler (REQUIRED)
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// 🔥 Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  /// 🔔 Register background handler
  FirebaseMessaging.onBackgroundMessage(
    _firebaseMessagingBackgroundHandler,
  );
  await NotificationService.init();

  // Initialize Firebase Messaging
  await FirebaseMessagingService.init();
  runApp(const MealRecipesApp());
}

class MealRecipesApp extends StatelessWidget {
  const MealRecipesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meal App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.pink),
      initialRoute: '/',
      routes: {
        '/': (context) => const CategoriesScreen(),
        MealsScreen.routeName: (context) => const MealsScreen(),
        MealDetailScreen.routeName: (context) => const MealDetailScreen(),
      },
    );
  }
}
