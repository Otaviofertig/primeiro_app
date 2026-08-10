/// Utilidades de formatação usadas na apresentação dos dados do catálogo.
library;

/// Formata um valor numérico no padrão monetário brasileiro (ex.: `R$ 1.890,00`).
///
/// Implementado à mão para o projeto não depender do pacote `intl`.
String formatarReal(double valor) {
  final partes = valor.toStringAsFixed(2).split('.');
  final inteiro = partes[0];
  final centavos = partes[1];

  final comSeparador = StringBuffer();
  for (var i = 0; i < inteiro.length; i++) {
    final faltam = inteiro.length - i;
    if (i > 0 && faltam % 3 == 0) {
      comSeparador.write('.');
    }
    comSeparador.write(inteiro[i]);
  }

  return 'R\$ $comSeparador,$centavos';
}

/// Devolve o texto no plural correto conforme a quantidade.
///
/// Ex.: `pluralizar(1, 'item', 'itens')` -> `1 item`.
String pluralizar(int quantidade, String singular, String plural) {
  return '$quantidade ${quantidade == 1 ? singular : plural}';
}
