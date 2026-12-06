import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'apresentacao/telas/tela_principal.dart';
import 'nucleo/tema/tema_app.dart';


class AplicativoFinancas extends StatelessWidget {
  const AplicativoFinancas({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Minhas Finanças',
      debugShowCheckedModeBanner: false,
      theme: TemaApp.escuro(),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const TelaPrincipal(),
    );
  }
}
