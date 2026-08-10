// Testes da pilha de navegação entre a Home e a tela de detalhes.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:primeiro_app/data/catalogo.dart';
import 'package:primeiro_app/main.dart';
import 'package:primeiro_app/screens/detalhes_screen.dart';

void main() {
  final primeiro = Catalogo.produtos.first;

  testWidgets('tocar no cartão empilha a tela de detalhes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AppCatalogo());

    await tester.tap(find.text(primeiro.nome));
    await tester.pumpAndSettle();

    // A ficha técnica só existe na segunda tela.
    expect(find.text('Ficha técnica'), findsOneWidget);
    expect(find.text('Cód. ${primeiro.id}'), findsOneWidget);
  });

  testWidgets('o botão Voltar devolve o curtido para a Home', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AppCatalogo());

    await tester.tap(find.text(primeiro.nome));
    await tester.pumpAndSettle();

    // Curte o item na tela de detalhes. O finder é restrito à segunda tela
    // porque a Home continua montada atrás dela na pilha de navegação.
    await tester.tap(
      find.descendant(
        of: find.byType(DetalhesScreen),
        matching: find.byIcon(Icons.favorite_border),
      ),
    );
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(DetalhesScreen),
        matching: find.byIcon(Icons.favorite),
      ),
      findsWidgets,
    );

    // ...e volta pelo botão da AppBar, que chama Navigator.pop com o
    // resultado: a Home aplica o retorno e atualiza o contador de curtidos.
    await tester.tap(find.byTooltip('Voltar ao catálogo'));
    await tester.pumpAndSettle();

    expect(find.text('Ficha técnica'), findsNothing);
    expect(find.text('Curtidos (1)'), findsOneWidget);
  });
}
