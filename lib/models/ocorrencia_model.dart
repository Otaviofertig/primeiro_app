import 'package:flutter/foundation.dart';

/// Grau de severidade de uma ocorrência do chão de fábrica.
///
/// É a categoria usada pela tela de filtro: cada valor do enum é uma opção
/// oferecida ao supervisor e devolvida no `Navigator.pop`.
enum Gravidade {
  critico(
    'Crítico',
    'Parada de linha ou risco imediato — exige intervenção agora.',
  ),
  alerta(
    'Alerta',
    'Leitura fora da faixa ideal — acompanhar antes que vire parada.',
  ),
  info('Info', 'Registro operacional de rotina, sem impacto na produção.');

  const Gravidade(this.rotulo, this.descricao);

  /// Nome exibido ao usuário (e usado no texto do `SnackBar`).
  final String rotulo;

  /// Explicação curta mostrada na tela de filtro.
  final String descricao;
}

/// Uma ocorrência registrada pelo supervisório.
///
/// Modelo puro de negócio: imutável, sem nenhuma dependência de widget, cor ou
/// formatação. Quem quiser mudar o estado de reconhecimento pede uma nova
/// instância com [copyWith] — assim a lista da tela continua sendo uma
/// coleção de valores e o `setState` fica explícito.
@immutable
class OcorrenciaModel {
  const OcorrenciaModel({
    required this.codigo,
    required this.maquina,
    required this.mensagem,
    required this.gravidade,
    required this.registradoEm,
    this.reconhecida = false,
  });

  /// Identificador do registro no supervisório (ex.: `OC-1042`).
  final String codigo;

  /// Ativo que gerou o evento.
  final String maquina;

  /// Descrição técnica do que aconteceu.
  final String mensagem;

  /// Severidade usada na classificação e no filtro.
  final Gravidade gravidade;

  /// Momento do registro.
  final DateTime registradoEm;

  /// `true` depois que o operador reconhece (dá ciência) do alarme.
  final bool reconhecida;

  OcorrenciaModel copyWith({bool? reconhecida}) {
    return OcorrenciaModel(
      codigo: codigo,
      maquina: maquina,
      mensagem: mensagem,
      gravidade: gravidade,
      registradoEm: registradoEm,
      reconhecida: reconhecida ?? this.reconhecida,
    );
  }

  /// Histórico simulado do supervisório.
  ///
  /// Faz o papel do repositório que, em produção, viria de uma API. As
  /// gravidades se alternam em ciclo, então o total se distribui igualmente
  /// entre as três categorias e qualquer filtro sempre encontra resultado.
  static List<OcorrenciaModel> simuladas({int total = 60}) {
    final agora = DateTime.now();

    return List.generate(total, (indice) {
      final gravidade = Gravidade.values[indice % Gravidade.values.length];
      final mensagens = _mensagensPorGravidade[gravidade]!;

      return OcorrenciaModel(
        codigo: 'OC-${1000 + total - indice}',
        maquina: _maquinas[indice % _maquinas.length],
        mensagem: mensagens[indice % mensagens.length],
        gravidade: gravidade,
        registradoEm: agora.subtract(Duration(minutes: indice * 7)),
      );
    });
  }

  static const List<String> _maquinas = [
    'Motor WEG W22 — Linha 1',
    'Caldeira 02 — Utilidades',
    'Tear Circular T-14',
    'Prensa Hidráulica PH-300',
    'Compressor Parafuso CP-08',
    'Estufa Têxtil E-03',
    'Painel Elétrico QGBT-3',
    'Redutor Cicloidal R-27',
    'Esteira de Acabamento EA-05',
    'Bomba Centrífuga BC-11',
  ];

  static const Map<Gravidade, List<String>> _mensagensPorGravidade = {
    Gravidade.critico: [
      'Temperatura de mancal acima do limite de desarme.',
      'Sobrecorrente detectada — proteção atuou e parou o ativo.',
      'Pressão acima da faixa segura de operação.',
      'Perda de comunicação com o CLP por mais de 30 s.',
    ],
    Gravidade.alerta: [
      'Vibração no eixo acima da faixa recomendada.',
      'Consumo de energia 18% acima da média do turno.',
      'Nível de fluido hidráulico próximo do mínimo.',
      'Filtro de ar com perda de carga elevada.',
    ],
    Gravidade.info: [
      'Setpoint de temperatura ajustado pelo operador.',
      'Manutenção preventiva concluída e registrada.',
      'Início de turno — ativo liberado para produção.',
      'Leitura de telemetria sincronizada com o servidor.',
    ],
  };
}
