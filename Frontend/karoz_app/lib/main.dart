// ============================================================
// main.dart - نسخة نهائية
// SuperAdmin / Admin / Student / Pending routes
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'core/providers/providers.dart';
import 'core/providers/language_provider.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/screens/auth_screens.dart';
import 'features/dashboard/presentation/screens/admin_dashboard.dart';
import 'features/dashboard/presentation/screens/student_dashboard.dart';
import 'features/students/presentation/screens/students_screen.dart';
import 'features/quizzes/presentation/screens/quiz_screens.dart';
import 'features/results/presentation/screens/results_screens.dart';
import 'features/graduates/presentation/screens/graduates_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor:        Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  runApp(const KarozApp());
}

class KarozApp extends StatelessWidget {
  const KarozApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => StudentsProvider()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
        ChangeNotifierProvider(create: (_) => ResultsProvider()),
      ],
      child: Consumer<LanguageProvider>(
        builder: (_, langProvider, __) {
          return MaterialApp(
            title: ' معهد الكاروز للدراسات الكتابية (إعدادي وثانوي) | Karoz Institute Biblical Studies (prep and sec)',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.theme,

            locale: langProvider.locale,
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            localeResolutionCallback: (_, __) => langProvider.locale,

            home: const SplashScreen(),

            onGenerateRoute: (settings) {
              switch (settings.name) {


              // ─── Auth ───────────────────────────────────
                case '/login':
                  return _fade(const LoginScreen());

                case '/register':
                  return _fade(const RegisterScreen());

                case '/pending':
                  return _fade(const PendingScreen());

              // ─── Super Admin ────────────────────────────
                case '/super-dashboard':
                  return _fade(const SuperAdminDashboardScreen());

              // ─── Admin (مرحلة) ──────────────────────────
                case '/admin-dashboard':
                  return _fade(const AdminDashboardScreen());

              // ─── Student ────────────────────────────────
                case '/student-dashboard':
                  return _fade(const StudentDashboardScreen());

              // ─── Students Management ────────────────────
                case '/students':
                case '/add-student':
                  return _fade(const StudentsScreen());

              // ─── Quizzes ────────────────────────────────
                case '/create-quiz':
                  return _fade(const CreateQuizScreen());

                case '/quizzes':
                  return _fade(const QuizzesListScreen());

                case '/quiz-submissions':
                  final args = settings.arguments as Map<String, dynamic>;
                  return _fade(QuizSubmissionsScreen(
                    quizId: args['quizId'] as int,
                    quizTitle: args['quizTitle'] as String,
                  ));

                case '/solve-quiz':
                  final args = settings.arguments as Map<String, dynamic>;
                  return _fade(SolveQuizScreen(
                    quizId:    args['quizId'] as int,
                    studentId: args['studentId'] as int,
                  ));

              // ─── Results (Admin only) ───────────────────
                case '/term1-result':
                  final args = settings.arguments as Map<String, dynamic>;
                  return _fade(Term1ReportScreen(
                    studentId: args['studentId'] as int,
                    termId:    args['termId'] as int,
                  ));

                case '/term2-result':
                  final args = settings.arguments as Map<String, dynamic>;
                  return _fade(Term2ReportScreen(
                    studentId: args['studentId'] as int,
                    termId:    args['termId'] as int,
                  ));

                case '/year-result':
                  final args = settings.arguments as Map<String, dynamic>;
                  return _fade(YearResultScreen(
                    studentId: args['studentId'] as int,
                    levelId:   args['levelId'] as int,
                  ));

                case '/grade-essay':
                  final args = settings.arguments as Map<String, dynamic>;
                  return _fade(EssayGradingScreen(
                    studentId: args['studentId'] as int,
                    quizId:    args['quizId'] as int,
                  ));

              // ─── Graduates ──────────────────────────────
                case '/graduates':
                  return _fade(const GraduatesScreen());

                default:
                  return _fade(const Scaffold(
                    body: Center(child: Text('Page not found')),
                  ));
              }
            },
          );
        },
      ),
    );
  }

  PageRouteBuilder _fade(Widget page) => PageRouteBuilder(
    pageBuilder:       (_, __, ___) => page,
    transitionsBuilder: (_, anim, __, child) =>
        FadeTransition(opacity: anim, child: child),
    transitionDuration: const Duration(milliseconds: 280),
  );
}
