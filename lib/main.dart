import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:finpulse/app.dart';
import 'package:finpulse/data/models/transaction.dart';
import 'package:finpulse/data/local/hive_service.dart';
import 'package:finpulse/providers/transaction_provider.dart';
import 'package:finpulse/data/repositories/transaction_repository.dart';
import 'package:finpulse/core/theme/theme_provider.dart'; // 👈 ДОБАВИЛИ

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  await Hive.initFlutter();
  Hive.registerAdapter(TransactionAdapter());
  Hive.registerAdapter(TransactionTypeAdapter());

  await HiveService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => TransactionProvider(TransactionRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(),
        ),
      ],
      child: const FinPulseApp(),
    ),
  );
}