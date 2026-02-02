import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart'; // ✅ обязательно

import 'package:finpulse/app.dart';
import 'package:finpulse/data/models/transaction.dart';
import 'package:finpulse/data/models/budget.dart';
import 'package:finpulse/data/local/hive_service.dart';

import 'package:finpulse/providers/transaction_provider.dart';
import 'package:finpulse/providers/budget_provider.dart';

import 'package:finpulse/data/repositories/transaction_repository.dart';
import 'package:finpulse/data/repositories/budget_repository.dart';
import 'package:finpulse/domain/services/transaction_service.dart';
import 'package:finpulse/core/theme/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 💵 ИНИЦИАЛИЗАЦИЯ ЛОКАЛИ ДЛЯ ДОЛЛАРА И ДАТ
  await initializeDateFormatting('en_US', null);

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  await Hive.initFlutter();

  Hive.registerAdapter(TransactionAdapter());
  Hive.registerAdapter(TransactionTypeAdapter());
  Hive.registerAdapter(BudgetAdapter());

  await HiveService.init();

  final transactionRepository = TransactionRepository();
  final transactionService = TransactionService(transactionRepository);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => TransactionProvider(transactionService),
        ),
        ChangeNotifierProvider(
          create: (_) => BudgetProvider(BudgetRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(),
        ),
      ],
      child: const FinPulseApp(),
    ),
  );
}