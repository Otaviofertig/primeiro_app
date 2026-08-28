import 'package:flutter/foundation.dart';

/// Natureza da grandeza medida.
///
/// Só a categoria de negócio mora aqui; o ícone que a representa é decidido
/// pelo design system (`themes/app_theme.dart`), não pelo modelo.
enum TipoSensor { temperatura, pressao, vibracao, energia, fluxo, nivel }

/// Ponto de telemetria monitorado no chão de fábrica.
///
/// Imutável e `const`: em vez de guardar a leitura corrente num campo mutável,
/// o modelo sabe **calcular** a leitura de um determinado ciclo de coleta em
/// [leituraNoCiclo]. A tela só precisa incrementar o número do ciclo, e todos
/// os cartões se atualizam juntos.
@immutable
class SensorModel {
  const SensorModel({
    required this.nome,
    required this.setor,
    required this.tipo,
    required this.leituraBase,
    required this.unidade,
    required this.amplitude,
    required this.ativo,
  });

  /// Identificação do ponto monitorado.
  final String nome;

  /// Área da planta onde o sensor está instalado.
  final String setor;

  /// Grandeza medida.
  final TipoSensor tipo;

  /// Valor de referência da grandeza, em torno do qual a leitura oscila.
  final double leituraBase;

  /// Unidade de medida já pronta para exibição (`°C`, `Bar`, `kWh`…).
  final String unidade;

  /// Oscilação máxima esperada para cima ou para baixo da [leituraBase].
  final double amplitude;

  /// `true` quando o sensor está respondendo ao CLP.
  final bool ativo;

  /// Leitura do sensor no [ciclo] informado de coleta.
  ///
  /// A variação é determinística — deriva do nome do sensor e do ciclo — para
  /// que cada cartão oscile de forma independente sem precisar de sorteio nem
  /// de estado guardado no modelo. Sensor mudo devolve sempre a base.
  double leituraNoCiclo(int ciclo) {
    if (!ativo) return leituraBase;

    final fase = (nome.length + ciclo) % 6;
    return leituraBase + ((fase - 2.5) / 2.5) * amplitude;
  }

  /// Malha de sensores simulada — faz o papel da API de telemetria.
  static List<SensorModel> simulados() => const [
    SensorModel(
      nome: 'Temperatura Motor A',
      setor: 'Usinagem — Linha 1',
      tipo: TipoSensor.temperatura,
      leituraBase: 74.5,
      unidade: '°C',
      amplitude: 2.4,
      ativo: true,
    ),
    SensorModel(
      nome: 'Pressão Caldeira 02',
      setor: 'Utilidades',
      tipo: TipoSensor.pressao,
      leituraBase: 12.4,
      unidade: 'Bar',
      amplitude: 0.6,
      ativo: true,
    ),
    SensorModel(
      nome: 'Vibração Tear T-14',
      setor: 'Tecelagem',
      tipo: TipoSensor.vibracao,
      leituraBase: 0.2,
      unidade: 'mm/s',
      amplitude: 0.05,
      ativo: false,
    ),
    SensorModel(
      nome: 'Consumo Painel QGBT-3',
      setor: 'Subestação',
      tipo: TipoSensor.energia,
      leituraBase: 450,
      unidade: 'kWh',
      amplitude: 18,
      ativo: true,
    ),
    SensorModel(
      nome: 'Fluxo Hidráulico PH-300',
      setor: 'Estamparia',
      tipo: TipoSensor.fluxo,
      leituraBase: 15,
      unidade: 'L/min',
      amplitude: 1.2,
      ativo: true,
    ),
    SensorModel(
      nome: 'Nível Solução Química',
      setor: 'Tinturaria',
      tipo: TipoSensor.nivel,
      leituraBase: 15,
      unidade: '%',
      amplitude: 0.8,
      ativo: false,
    ),
    SensorModel(
      nome: 'Temperatura Estufa E-03',
      setor: 'Acabamento',
      tipo: TipoSensor.temperatura,
      leituraBase: 118,
      unidade: '°C',
      amplitude: 3.5,
      ativo: true,
    ),
    SensorModel(
      nome: 'Pressão Ar Comprimido',
      setor: 'Utilidades',
      tipo: TipoSensor.pressao,
      leituraBase: 6.8,
      unidade: 'Bar',
      amplitude: 0.3,
      ativo: true,
    ),
    SensorModel(
      nome: 'Vibração Redutor R-27',
      setor: 'Transporte interno',
      tipo: TipoSensor.vibracao,
      leituraBase: 1.1,
      unidade: 'mm/s',
      amplitude: 0.2,
      ativo: true,
    ),
    SensorModel(
      nome: 'Fluxo Bomba BC-11',
      setor: 'Tratamento de efluentes',
      tipo: TipoSensor.fluxo,
      leituraBase: 92,
      unidade: 'L/min',
      amplitude: 6,
      ativo: true,
    ),
  ];
}
