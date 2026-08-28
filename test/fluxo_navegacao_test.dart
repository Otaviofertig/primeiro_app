import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:primeiro_app/main.dart';
import 'package:primeiro_app/screens/dashboard_screen.dart';
import 'package:primeiro_app/screens/filtro_screen.dart';
import 'package:primeiro_app/screens/login_screen.dart';
import 'package:primeiro_app/screens/logs_screen.dart';
import 'package:primeiro_app/themes/app_theme.dart';

/// Cobre o encadeamento das quatro telas: login → dashboard → logs → filtro,
/// e a volta do filtro trazendo o valor escolhido.
void main() {
  testWidgets('o app abre no portal de acesso', (tester) async {
    await tester.pumpWidget(const AppSupervisao());

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Supervisão Industrial'), findsOneWidget);
  });

  testWidgets('login vazio não navega e acusa os campos obrigatórios', (
    tester,
  ) async {
    await tester.pumpWidget(const AppSupervisao());

    await tester.tap(find.text('Entrar no supervisório'));
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsNothing);
    expect(find.text('Informe o usuário.'), findsOneWidget);
    expect(find.text('Informe a senha.'), findsOneWidget);
  });

  testWidgets('login preenchido empilha o dashboard com o operador', (
    tester,
  ) async {
    await tester.pumpWidget(const AppSupervisao());

    await tester.enterText(find.byType(TextFormField).first, 'otavio.fertig');
    await tester.enterText(find.byType(TextFormField).last, 'senha123');
    await tester.tap(find.text('Entrar no supervisório'));
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text('Turno de otavio.fertig'), findsOneWidget);
  });

  testWidgets('o dashboard monta a grade de sensores e abre os logs', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.claro,
        home: const DashboardScreen(operador: 'teste'),
      ),
    );

    expect(find.byType(GridView), findsOneWidget);
    // Ao menos os seis primeiros cartões da grade estão no viewport.
    expect(find.text('Temperatura Motor A'), findsOneWidget);
    expect(find.text('Pressão Caldeira 02'), findsOneWidget);

    await tester.tap(find.text('Logs de ocorrência'));
    // Tempo para a transição de rota e para o atraso simulado da tela 3.
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.byType(LogsScreen), findsOneWidget);
  });

  testWidgets('a tela de filtro devolve a gravidade escolhida no pop', (
    tester,
  ) async {
    String? retorno;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.claro,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                final escolhida = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FiltroScreen()),
                );
                retorno = escolhida?.rotulo;
              },
              child: const Text('abrir filtro'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('abrir filtro'));
    await tester.pumpAndSettle();

    expect(find.byType(FiltroScreen), findsOneWidget);

    await tester.tap(find.text('Crítico'));
    await tester.pumpAndSettle();

    expect(retorno, 'Crítico');
  });
}
