import 'package:flutter/material.dart';

import 'package:primeiro_app/screens/home_screen.dart';
import 'package:primeiro_app/theme/app_theme.dart';

void main() {
  runApp(const AppCatalogo());
}

/// Raiz do catálogo digital de suprimentos industriais.
///
/// É um `StatefulWidget` porque guarda o tema escolhido pelo usuário: o botão
/// da `AppBar` chama [_alternarTema], que executa `setState` e faz o
/// `MaterialApp` reconstruir o app inteiro com o outro `ThemeData`.
class AppCatalogo extends StatefulWidget {
  const AppCatalogo({super.key});

  @override
  State<AppCatalogo> createState() => _AppCatalogoState();
}

class _AppCatalogoState extends State<AppCatalogo> {
  bool _temaEscuro = false;

  void _alternarTema() {
    setState(() => _temaEscuro = !_temaEscuro);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Suprindus — Catálogo Industrial',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.claro,
      darkTheme: AppTheme.escuro,
      themeMode: _temaEscuro ? ThemeMode.dark : ThemeMode.light,
      home: HomeScreen(
        temaEscuro: _temaEscuro,
        onAlternarTema: _alternarTema,
      ),
    );
  }
}
