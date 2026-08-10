import 'package:flutter/material.dart';

import 'package:primeiro_app/models/categoria.dart';
import 'package:primeiro_app/models/produto.dart';

/// Fonte de dados do protótipo.
///
/// Em produção estes itens viriam de uma API do ERP; aqui ficam em memória para
/// manter o foco no que o desafio pede (estrutura de interface e estado).
class Catalogo {
  Catalogo._();

  static const String nomeDistribuidora = 'Suprindus';
  static const String cidade = 'Jaraguá do Sul • SC';

  /// Todos os itens disponíveis para orçamento.
  static const List<Produto> produtos = [
    Produto(
      id: 'MOT-W22-3CV',
      nome: 'Motor Elétrico Trifásico W22 3 cv',
      marca: 'WEG',
      categoria: Categoria.motores,
      preco: 1890.00,
      unidade: 'un',
      resumo: 'Alto rendimento IR3, carcaça 90L, 4 polos.',
      descricao:
          'Motor de indução trifásico da linha W22 IR3 Premium, indicado para '
          'bombas, compressores e esteiras da indústria têxtil e metalmecânica. '
          'Rotor de gaiola, isolamento classe F e rolamentos blindados '
          'preparados para regime contínuo em ambiente de chão de fábrica.',
      especificacoes: {
        'Potência': '3 cv (2,2 kW)',
        'Tensão': '220/380 V',
        'Rotação': '1.730 rpm (4 polos)',
        'Carcaça': 'IEC 90L em ferro fundido',
        'Grau de proteção': 'IP55',
        'Rendimento': 'IR3 Premium',
      },
      icone: Icons.settings,
      avaliacao: 4.8,
      estoque: 24,
      prazoEntrega: '2 dias úteis',
      destaque: true,
    ),
    Produto(
      id: 'MOT-MONO-1CV',
      nome: 'Motor Monofásico 1 cv com Capacitor',
      marca: 'WEG',
      categoria: Categoria.motores,
      preco: 890.50,
      unidade: 'un',
      resumo: 'Partida por capacitor, ideal para bancadas.',
      descricao:
          'Motor monofásico de partida a capacitor para máquinas de pequeno '
          'porte, bancadas de manutenção e ventiladores. Dispensa inversor e '
          'opera em rede residencial ou de escritório industrial.',
      especificacoes: {
        'Potência': '1 cv (0,75 kW)',
        'Tensão': '127/220 V',
        'Rotação': '3.450 rpm (2 polos)',
        'Carcaça': 'IEC 80 em alumínio',
        'Grau de proteção': 'IP55',
      },
      icone: Icons.rotate_right,
      avaliacao: 4.5,
      estoque: 12,
    ),
    Produto(
      id: 'INV-CFW300-2CV',
      nome: 'Inversor de Frequência CFW300 2 cv',
      marca: 'WEG',
      categoria: Categoria.automacao,
      preco: 1450.00,
      unidade: 'un',
      resumo: 'Controle V/f e vetorial, painel removível.',
      descricao:
          'Inversor compacto para controle de velocidade de motores trifásicos '
          'em transportadores, extrusoras e teares. Traz interface removível, '
          'função de frenagem CC e comunicação Modbus RTU para integração com '
          'o supervisório da planta.',
      especificacoes: {
        'Corrente nominal': '7,0 A',
        'Alimentação': '200-240 V monofásica',
        'Saída': 'Trifásica 0-240 V',
        'Controle': 'Escalar V/f e vetorial VVW',
        'Comunicação': 'Modbus RTU (RS-485)',
        'Frequência': '0 a 400 Hz',
      },
      icone: Icons.tune,
      avaliacao: 4.9,
      estoque: 8,
      prazoEntrega: '3 dias úteis',
      destaque: true,
    ),
    Produto(
      id: 'SSW-07-17A',
      nome: 'Soft-Starter SSW07 17 A',
      marca: 'WEG',
      categoria: Categoria.automacao,
      preco: 2380.00,
      unidade: 'un',
      resumo: 'Partida suave e proteção térmica do motor.',
      descricao:
          'Chave de partida estática que elimina o pico de corrente no arranque '
          'de motores de bombas e ventiladores industriais, reduzindo o esforço '
          'mecânico da transmissão e o afundamento de tensão na rede.',
      especificacoes: {
        'Corrente nominal': '17 A',
        'Tensão de linha': '220-575 V',
        'Rampa de tensão': '1 a 99 s',
        'Proteções': 'Sobrecarga, falta de fase e rotor bloqueado',
        'Grau de proteção': 'IP20',
      },
      icone: Icons.speed,
      avaliacao: 4.7,
      estoque: 3,
    ),
    Produto(
      id: 'SEN-IND-M12',
      nome: 'Sensor Indutivo M12 PNP NA',
      marca: 'Sense',
      categoria: Categoria.automacao,
      preco: 118.90,
      unidade: 'un',
      resumo: 'Detecção de metais a 4 mm, corpo niquelado.',
      descricao:
          'Sensor de proximidade indutivo para contagem de peças e fim de curso '
          'em linhas de montagem. Saída PNP normalmente aberta, compatível com '
          'as entradas digitais dos CLPs usados na região.',
      especificacoes: {
        'Distância sensora': '4 mm (não blindado)',
        'Alimentação': '10-30 Vcc',
        'Saída': 'PNP normalmente aberta',
        'Frequência de comutação': '500 Hz',
        'Grau de proteção': 'IP67',
      },
      icone: Icons.sensors,
      avaliacao: 4.4,
      estoque: 60,
      prazoEntrega: '1 dia útil',
    ),
    Produto(
      id: 'ROL-6205-2Z',
      nome: 'Rolamento Rígido de Esferas 6205-2Z',
      marca: 'SKF',
      categoria: Categoria.transmissao,
      preco: 42.90,
      unidade: 'un',
      resumo: 'Blindado nas duas faces, pré-lubrificado.',
      descricao:
          'Rolamento de uma carreira de esferas com blindagem metálica dupla, '
          'aplicação universal em motores, redutores e eixos de máquinas '
          'têxteis. Fornecido pré-lubrificado com graxa de longa duração.',
      especificacoes: {
        'Diâmetro interno': '25 mm',
        'Diâmetro externo': '52 mm',
        'Largura': '15 mm',
        'Rotação máxima': '14.000 rpm',
        'Carga dinâmica': '14,8 kN',
      },
      icone: Icons.circle_outlined,
      avaliacao: 4.9,
      estoque: 240,
      prazoEntrega: '1 dia útil',
    ),
    Produto(
      id: 'RED-COAX-1-20',
      nome: 'Redutor Coaxial 1:20 Flange B5',
      marca: 'Nord',
      categoria: Categoria.transmissao,
      preco: 3260.00,
      unidade: 'un',
      resumo: 'Carcaça em ferro fundido, banho de óleo.',
      descricao:
          'Redutor de velocidade coaxial de dois estágios para acionamento de '
          'transportadores e misturadores. Engrenagens helicoidais retificadas '
          'e vedação reforçada para operação em ambiente com fiapos e poeira.',
      especificacoes: {
        'Redução': '1:20',
        'Torque de saída': '180 N·m',
        'Fixação': 'Flange B5',
        'Lubrificação': 'Banho de óleo mineral',
        'Montagem': 'Horizontal ou vertical',
      },
      icone: Icons.settings_ethernet,
      avaliacao: 4.6,
      estoque: 0,
      prazoEntrega: '15 dias úteis (sob encomenda)',
    ),
    Produto(
      id: 'COR-HTD-8M',
      nome: 'Correia Sincronizadora HTD 8M 30 mm',
      marca: 'Gates',
      categoria: Categoria.transmissao,
      preco: 96.40,
      unidade: 'm',
      resumo: 'Perfil curvilíneo, alma de fibra de vidro.',
      descricao:
          'Correia dentada de perfil HTD para transmissão sincronizada sem '
          'escorregamento, usada em teares e máquinas de corte. Vendida por '
          'metro linear, com corte sob medida no balcão.',
      especificacoes: {
        'Perfil': 'HTD 8M',
        'Largura': '30 mm',
        'Tração': 'Fibra de vidro',
        'Cobertura': 'Neoprene resistente a óleo',
        'Temperatura': '-30 °C a 100 °C',
      },
      icone: Icons.linear_scale,
      avaliacao: 4.3,
      estoque: 150,
    ),
    Produto(
      id: 'CON-CWB25',
      nome: 'Contator Tripolar CWB25 24 Vcc',
      marca: 'WEG',
      categoria: Categoria.eletrica,
      preco: 168.00,
      unidade: 'un',
      resumo: '25 A em AC-3, contato auxiliar NA integrado.',
      descricao:
          'Contator para comando de motores em painéis de força e automação. '
          'Bobina em 24 Vcc para acionamento direto por saída de CLP e fixação '
          'em trilho DIN de 35 mm.',
      especificacoes: {
        'Corrente AC-3': '25 A',
        'Potência máxima': '7,5 kW em 380 V',
        'Bobina': '24 Vcc',
        'Contatos auxiliares': '1 NA integrado',
        'Fixação': 'Trilho DIN 35 mm',
      },
      icone: Icons.electrical_services,
      avaliacao: 4.7,
      estoque: 45,
      prazoEntrega: '1 dia útil',
    ),
    Produto(
      id: 'DIS-CM-3P100A',
      nome: 'Disjuntor Caixa Moldada 3P 100 A',
      marca: 'WEG',
      categoria: Categoria.eletrica,
      preco: 512.75,
      unidade: 'un',
      resumo: 'Curva térmica ajustável, 25 kA de ruptura.',
      descricao:
          'Disjuntor em caixa moldada para proteção geral de quadros de '
          'distribuição industrial. Disparador termomagnético com ajuste de '
          'corrente, permitindo adequar a proteção à carga instalada.',
      especificacoes: {
        'Polos': '3',
        'Corrente nominal': '100 A',
        'Capacidade de ruptura': '25 kA em 380 V',
        'Ajuste térmico': '70 a 100 A',
        'Norma': 'IEC 60947-2',
      },
      icone: Icons.power_settings_new,
      avaliacao: 4.8,
      estoque: 18,
      destaque: true,
    ),
    Produto(
      id: 'CAB-FLEX-25',
      nome: 'Cabo Flexível 2,5 mm² 750 V — rolo 100 m',
      marca: 'Cobrecom',
      categoria: Categoria.eletrica,
      preco: 389.00,
      unidade: 'rolo',
      resumo: 'Cobre eletrolítico, isolação antichama.',
      descricao:
          'Cabo unipolar flexível para instalações de força e comando em '
          'eletrodutos. Isolação em PVC 70 °C antichama, atendendo às exigências '
          'de segurança contra propagação de incêndio em galpões.',
      especificacoes: {
        'Seção': '2,5 mm²',
        'Tensão': '750 V',
        'Condutor': 'Cobre eletrolítico classe 5',
        'Isolação': 'PVC/A 70 °C antichama',
        'Comprimento': 'Rolo de 100 m',
      },
      icone: Icons.cable,
      avaliacao: 4.5,
      estoque: 30,
    ),
    Produto(
      id: 'EPI-LUV-NBR',
      nome: 'Luva Tricotada com Banho Nitrílico',
      marca: 'Danny',
      categoria: Categoria.epi,
      preco: 12.90,
      unidade: 'par',
      resumo: 'Pega firme em peças oleosas, CA válido.',
      descricao:
          'Luva de segurança para manuseio de peças metálicas e componentes '
          'lubrificados. O banho nitrílico na palma garante aderência sem '
          'perder a sensibilidade tátil exigida na montagem fina.',
      especificacoes: {
        'Material': 'Poliéster tricotado + nitrila',
        'Tamanhos': 'P, M, G e GG',
        'Resistência': 'Abrasão nível 3 (EN 388)',
        'Certificado': 'CA 28.978',
        'Embalagem': 'Vendida por par',
      },
      icone: Icons.back_hand,
      avaliacao: 4.2,
      estoque: 500,
      prazoEntrega: '1 dia útil',
    ),
    Produto(
      id: 'EPI-OCU-AE',
      nome: 'Óculos de Proteção Antiembaçante',
      marca: '3M',
      categoria: Categoria.epi,
      preco: 28.50,
      unidade: 'un',
      resumo: 'Lente incolor com proteção UV e AR.',
      descricao:
          'Óculos de segurança de lente única em policarbonato, com tratamento '
          'antiembaçante para uso em setores quentes e antirrisco para '
          'prolongar a vida útil no chão de fábrica.',
      especificacoes: {
        'Lente': 'Policarbonato incolor',
        'Tratamento': 'Antiembaçante e antirrisco',
        'Proteção': 'UVA/UVB 99,9%',
        'Certificado': 'CA 15.649',
        'Peso': '24 g',
      },
      icone: Icons.visibility,
      avaliacao: 4.6,
      estoque: 320,
      prazoEntrega: '1 dia útil',
    ),
    Produto(
      id: 'EPI-PLUG-SIL',
      nome: 'Protetor Auricular Plug de Silicone',
      marca: '3M',
      categoria: Categoria.epi,
      preco: 9.90,
      unidade: 'par',
      resumo: 'Atenuação de 16 dB, com cordão.',
      descricao:
          'Protetor auditivo tipo plug reutilizável, com três flanges de '
          'silicone e cordão de segurança. Indicado para setores de estamparia '
          'e tecelagem, onde o ruído contínuo exige proteção permanente.',
      especificacoes: {
        'Atenuação (NRRsf)': '16 dB',
        'Material': 'Silicone flexível',
        'Reutilizável': 'Sim, lavável',
        'Certificado': 'CA 5.745',
        'Acessório': 'Cordão de poliéster',
      },
      icone: Icons.hearing,
      avaliacao: 4.1,
      estoque: 800,
      prazoEntrega: '1 dia útil',
    ),
  ];

  /// Filtra o catálogo por categoria; `null` devolve a lista completa.
  static List<Produto> porCategoria(Categoria? categoria) {
    if (categoria == null) return produtos;
    return produtos.where((p) => p.categoria == categoria).toList();
  }

  /// Busca um produto pelo código; útil para recarregar o item do carrinho.
  static Produto porId(String id) {
    return produtos.firstWhere((p) => p.id == id);
  }
}
