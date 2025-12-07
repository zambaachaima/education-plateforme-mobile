import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

// Providers
import 'providers/auth_provider.dart';
import 'providers/user_provider.dart';
import 'providers/course_provider.dart';
import 'providers/lesson_provider.dart';
import 'providers/quiz_provider.dart';
import 'providers/purchase_provider.dart';

// Screens
import 'screens/auth/auth_screen.dart';
import 'screens/main/main_screen.dart';

import 'screens/admin/admin_lesson_screen.dart';
import 'screens/admin/user_management_screen.dart';

import 'screens/course/course_list_screen.dart';
import 'screens/lesson/lesson_list_screen.dart';
import 'screens/quiz/quiz_list_screen.dart';
import 'screens/quiz/quiz_screen.dart';
import 'screens/quiz/quiz_history_screen.dart';

import 'screens/payment/payment_screen.dart';
import 'screens/payment/payment_callback_screen.dart';
import 'screens/payment/payment_cancelled_screen.dart';

const firebaseOptions = FirebaseOptions(
  apiKey: "AIzaSyAH8HDT-GIIguBq911qS0VUYNB6tKS-Vi4",
  authDomain: "plateforme-77970.firebaseapp.com",
  projectId: "plateforme-77970",
  storageBucket: "plateforme-77970.firebasestorage.app",
  messagingSenderId: "83537960935",
  appId: "1:83537960935:web:db14ec51145a485e3a6742",
  measurementId: "G-844N8CCP3D",
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);

  runApp(const LMSApp());
}

class LMSApp extends StatelessWidget {
  const LMSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => CourseProvider()),
        ChangeNotifierProvider(create: (_) => LessonProvider()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: "LMS Platform",
        theme: ThemeData(
          useMaterial3: true,
          textTheme: GoogleFonts.interTextTheme(),
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          scaffoldBackgroundColor: Colors.white,
        ),

        // 🔹 Page par défaut
        initialRoute: '/',

        // Routes principales fixes
        routes: {
          '/': (context) => const AuthScreen(),
          '/home': (context) => const MainScreen(),

          // Admin
          '/admin/users': (_) => const UserManagementScreen(),

          // User
          '/courses': (_) => const CourseListScreen(),
          '/quiz-history': (_) => const QuizHistoryScreen(),
        },

        // Routes dynamiques (avec paramètres)
        onGenerateRoute: (settings) {
          final uri = Uri.parse(settings.name!);

          // ADMIN: Lessons
          if (uri.pathSegments.length == 3 && uri.pathSegments[0] == 'admin' && uri.pathSegments[1] == 'lessons') {
          }

          // ADMIN: Quizzes
          if (uri.pathSegments.length == 3 && uri.pathSegments[0] == 'admin' && uri.pathSegments[1] == 'quizzes') {
            return MaterialPageRoute(builder: (_) => AdminQuizScreen(courseId: uri.pathSegments[2]));
          }

          // Lessons user
          if (uri.pathSegments.length == 2 && uri.pathSegments[0] == 'lesson') {
            return MaterialPageRoute(builder: (_) => LessonListScreen(courseId: uri.pathSegments[1]));
          }

          // Quiz list
          if (uri.pathSegments.length == 2 && uri.pathSegments[0] == 'quizzes') {
            return MaterialPageRoute(builder: (_) => QuizListScreen(courseId: uri.pathSegments[1]));
          }

          // Quiz play
          if (uri.pathSegments.length == 2 && uri.pathSegments[0] == 'quiz') {
            return MaterialPageRoute(builder: (_) => QuizScreen(quizId: uri.pathSegments[1]));
          }

          // Payment
          if (settings.name == '/payment') {
            final args = settings.arguments as Map?;
            return MaterialPageRoute(builder: (_) => PaymentScreen(courseId: args?['courseId']));
          }

          if (settings.name == '/payment/callback') {
            final args = settings.arguments as Map?;
            return MaterialPageRoute(builder: (_) => PaymentCallbackScreen(token: args?['token']));
          }

          if (settings.name == '/payment/cancelled') {
            return MaterialPageRoute(builder: (_) => const PaymentCancelledScreen());
          }

          return null;
        },
      ),
    );
  }
}
