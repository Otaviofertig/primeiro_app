import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:primeiro_app/models/ocorrencia_model.dart';
import 'package:primeiro_app/themes/app_theme.dart';
import 'package:primeiro_app/screens/logs_screen.dart';

/// Cobre o ciclo de vida da tela de logs: carregamento simulado, filtro com
/// retorno assíncrono, `SnackBar` de confirmação e o estado por item.
void main() {
  testWidgets('mostra o indicador de carregamento por 2 s e depois a lista', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.claro, home: const LogsScreen()),
    );

    // Enquanto o Future.delayed do initState não volta:
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(ListView), findsNothing);

    // Ainda dentro dos 2 s o indicador continua na tela.
    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Passado o atraso, a lista assume.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(ListView), findsOneWidget);
    expect(find.text('60 ocorrências registradas'), findsOneWidget);
  });

  testWidgets('o filtro volta da tela 4 e o SnackBar confirma a categoria', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.claro, home: const LogsScreen()),
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Filtrar por gravidade'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Alerta'));
    await tester.pumpAndSettle();

    expect(find.text('Exibindo apenas logs do tipo: Alerta'), findsOneWidget);
    // 60 registros divididos igualmente entre as três gravidades.
    expect(find.text('20 de 60 · filtro: Alerta'), findsOneWidget);
  });

  testWidgets('o trailing reconhece só a ocorrência tocada', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.claro, home: const LogsScreen()),
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.check_circle), findsNothing);

    await tester.tap(find.byIcon(Icons.check_circle_outline).first);
    await tester.pump();

    // Exatamente um item passou a reconhecido.
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.textContaining('Reconhecida'), findsOneWidget);
  });

  test('o histórico simulado distribui as gravidades igualmente', () {
    final ocorrencias = OcorrenciaModel.simuladas();

    expect(ocorrencias.length, 60);
    for (final gravidade in Gravidade.values) {
      expect(
        ocorrencias.where((o) => o.gravidade == gravidade).length,
        20,
        reason: 'a faixa ${gravidade.rotulo} deve ter um terço dos registros',
      );
    }
  });
}
