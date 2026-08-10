// Testes de widget do catálogo digital de suprimentos industriais.
//
// Rode com `flutter test`.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:primeiro_app/data/catalogo.dart';
import 'package:primeiro_app/main.dart';

void main() {
  testWidgets('a Home abre listando o catálogo', (WidgetTester tester) async {
    await tester.pumpWidget(const AppCatalogo());

    expect(find.text(Catalogo.nomeDistribuidora), findsOneWidget);
    expect(
      find.text('${Catalogo.produtos.length} itens encontrados'),
      findsOneWidget,
    );
  });

  testWidgets('o filtro de categoria reduz a lista com setState', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AppCatalogo());

    // O filtro fica numa faixa rolável na horizontal: é preciso trazê-lo à tela.
    await tester.ensureVisible(find.text('EPI'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('EPI'));
    await tester.pump();

    final quantidadeEpi = Catalogo.produtos
        .where((p) => p.categoria.rotulo == 'EPI')
        .length;
    expect(find.text('$quantidadeEpi itens encontrados'), findsOneWidget);
  });

  testWidgets('o botão da AppBar alterna o tema', (WidgetTester tester) async {
    await tester.pumpWidget(const AppCatalogo());

    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pump();

    expect(find.byIcon(Icons.light_mode), findsOneWidget);
  });
}
