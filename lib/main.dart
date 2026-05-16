import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/colors.dart';
import 'view_models/auth_view_model.dart';
import 'view_models/chat_view_model.dart';
import 'view_models/feed_view_model.dart';
import 'views/auth/login_view.dart';
import 'views/auth/register_view.dart';
import 'views/home/home_view.dart';
import 'views/splash/splash_view.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => FeedViewModel()),
        ChangeNotifierProvider(create: (_) => ChatViewModel()),
      ],
      child: const AnjosUrbanosApp(),
    ),
  );
}

class AnjosUrbanosApp extends StatelessWidget {
  const AnjosUrbanosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Anjos Urbanos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.cremeSuave,
        primaryColor: AppColors.vinho,
        fontFamily: 'Montserrat',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.vinho,
          primary: AppColors.vinho,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashView(),
        '/login': (context) => const LoginView(),
        '/cadastro': (context) => const RegisterView(),
        '/home': (context) => const HomeView(),
      },
    );
  }
}