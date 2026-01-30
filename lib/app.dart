import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:finpulse/core/theme/theme_provider.dart';
import 'package:finpulse/core/router/app_router.dart';

class FinPulseApp extends StatelessWidget {
  const FinPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,

          // ✅ Router handles ALL navigation
          routerConfig: AppRouter.router,

          themeMode: themeProvider.themeMode,

          theme: ThemeData(
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF5F7FA),
            fontFamily: 'SF Pro Display',
            useMaterial3: true,
          ),

          darkTheme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0F172A),
            cardColor: const Color(0xFF1E293B),
            fontFamily: 'SF Pro Display',
            useMaterial3: true,
          ),
        );
      },
    );
  }
}