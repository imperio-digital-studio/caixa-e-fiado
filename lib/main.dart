import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app_shell.dart';
import 'core/data/app_state.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final box = await Hive.openBox<String>('caixa_e_fiado_box');
  runApp(
    ProviderScope(
      overrides: [shopBoxProvider.overrideWithValue(box)],
      child: const CaixaEFiadoApp(),
    ),
  );
}

class CaixaEFiadoApp extends StatelessWidget {
  const CaixaEFiadoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Controle de Fiado e Caixa',
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: const AppShell(),
    );
  }
}
