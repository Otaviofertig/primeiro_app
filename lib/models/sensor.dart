/// Leitura de um sensor do chão de fábrica.
///
/// Modelo puro de dados: não conhece widgets nem formatação de tela, o que
/// mantém a responsabilidade única e permite reaproveitá-lo em outras telas.
class Sensor {
  const Sensor({
    required this.nome,
    required this.valor,
    required this.ativo,
  });

  /// Identificação do ponto monitorado.
  final String nome;

  /// Última leitura, já com a unidade de medida.
  final String valor;

  /// `true` quando o sensor está respondendo ao CLP.
  final bool ativo;
}
