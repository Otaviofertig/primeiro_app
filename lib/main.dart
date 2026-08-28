import 'package:flutter/material.dart';

import 'package:primeiro_app/screens/login_screen.dart';
import 'package:primeiro_app/themes/app_theme.dart';

void main() {
  runApp(const AppSupervisao());
}

/// Raiz do supervisório industrial.
///
/// Só faz duas coisas, e de propósito: instalar o design system no
/// `MaterialApp` — é daqui que todas as telas herdam cor, raio e tipografia —
/// e apontar a primeira rota para o portal de acesso.
class AppSupervisao extends StatelessWidget {
  const AppSupervisao({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Supervisão Industrial',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.claro,
      darkTheme: AppTheme.escuro,
      themeMode: ThemeMode.system,
      home: const LoginScreen(),
    );
  }
}
