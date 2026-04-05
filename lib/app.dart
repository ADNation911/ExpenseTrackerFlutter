import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/finance_repository.dart';
import 'screens/finance_shell.dart';
import 'state/finance_store.dart';
import 'theme/app_theme.dart';

class PersonalFinanceCompanionApp extends StatelessWidget {
  const PersonalFinanceCompanionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FinanceStore(
        repository: FinanceRepository(),
      )..load(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Finance Companion',
        theme: AppTheme.light(),
        home: const FinanceShell(),
      ),
    );
  }
}

