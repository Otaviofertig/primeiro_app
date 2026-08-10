// Testes do seletor de quantidade e do orçamento montado na Home.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:primeiro_app/data/catalogo.dart';
import 'package:primeiro_app/main.dart';
import 'package:primeiro_app/utils/formato.dart';

void main() {
  final produto = Catalogo.produtos.first;

  /// Abre a tela de detalhes do primeiro item do catálogo.
  Future<void> abrirDetalhes(WidgetTester tester) async {
    await tester.pumpWidget(const AppCatalogo());
    await tester.tap(find.text(produto.nome));
    await tester.pumpAndSettle();
  }

  testWidgets('o seletor de quantidade recalcula o subtotal com setState', (
    WidgetTester tester,
  ) async {
    await abrirDetalhes(tester);

    expect(find.text('Subtotal · 1 ${produto.unidade}'), findsOneWidget);
    expect(find.text(formatarReal(produto.preco)), findsWidgets);

    // Dois toques no "+" levam a quantidade de 1 para 3.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('Subtotal · 3 ${produto.unidade}'), findsOneWidget);
    expect(find.text(formatarReal(produto.preco * 3)), findsOneWidget);

    // E o "-" volta para 2.
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    expect(find.text('Subtotal · 2 ${produto.unidade}'), findsOneWidget);
  });

  testWidgets('adicionar ao orçamento devolve a quantidade para a Home', (
    WidgetTester tester,
  ) async {
    await abrirDetalhes(tester);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    await tester.tap(find.text('Adicionar ao orçamento'));
    await tester.pumpAndSettle();

    // A barra do rodapé e a faixa do cartão aparecem com o total.
    expect(find.text('2 itens'), findsOneWidget);
    expect(find.text(formatarReal(produto.preco * 2)), findsOneWidget);
    expect(
      find.text(
        '2 ${produto.unidade} no orçamento · '
        '${formatarReal(produto.preco * 2)}',
      ),
      findsOneWidget,
    );
  });

  testWidgets('enviar o orçamento limpa a barra do rodapé', (
    WidgetTester tester,
  ) async {
    await abrirDetalhes(tester);

    await tester.tap(find.text('Adicionar ao orçamento'));
    await tester.pumpAndSettle();
    expect(find.text('1 item'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Enviar'));
    await tester.pumpAndSettle();

    expect(find.text('1 item'), findsNothing);
    expect(find.textContaining('enviado ao comercial'), findsOneWidget);
  });
}
