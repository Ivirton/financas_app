import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'aplicativo.dart';
import 'apresentacao/provedores/financas_provedor.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('pt_BR');

  runApp(
    ChangeNotifierProvider(
      create: (_) => FinancasProvedor()..iniciar(),
      child: const AplicativoFinancas(),
    ),
  );
}
