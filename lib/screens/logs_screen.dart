import 'package:flutter/material.dart';

import 'package:primeiro_app/models/ocorrencia_model.dart';
import 'package:primeiro_app/screens/filtro_screen.dart';
import 'package:primeiro_app/themes/app_theme.dart';
import 'package:primeiro_app/widgets/botao_acao.dart';
import 'package:primeiro_app/widgets/linha_ocorrencia.dart';

/// Tela 3 — Histórico de logs de ocorrência.
///
/// Concentra os três pontos de ciclo de vida do desafio:
///
/// - **Carregamento.** O [initState] dispara um `Future.delayed` de 2 s
///   simulando a consulta ao servidor de logs; enquanto ele não volta, a tela
///   mostra um `CircularProgressIndicator` centralizado.
/// - **Navegação assíncrona.** O botão de filtro empilha a [FiltroScreen] e
///   **aguarda** (`await`) o valor devolvido no `pop`, aplica o filtro e
///   confirma a ação num `SnackBar`.
/// - **Estado por item.** O `trailing` de cada `ListTile` reconhece o alarme
///   daquela ocorrência específica, trocando só aquele item da lista.
///
/// A lista usa `ListView.builder`: com 60 registros — ou 60 mil — só as linhas
/// visíveis chegam a existir na árvore de widgets.
class LogsScreen extends StatefulWidget {
  const LogsScreen({super.key});

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  /// Atraso simulado da consulta ao servidor de logs.
  static const Duration _atrasoDaConsulta = Duration(seconds: 2);

  /// Histórico completo, do mais recente para o mais antigo.
  List<OcorrenciaModel> _ocorrencias = const [];

  /// Gravidade selecionada na tela de filtro. `null` = mostrar tudo.
  Gravidade? _filtro;

  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregarOcorrencias();
  }

  Future<void> _carregarOcorrencias() async {
    setState(() => _carregando = true);

    await Future.delayed(_atrasoDaConsulta);

    // Durante a espera o usuário pode ter voltado: sem este guarda, o
    // `setState` cairia num State já descartado.
    if (!mounted) return;

    setState(() {
      _ocorrencias = OcorrenciaModel.simuladas();
      _carregando = false;
    });
  }

  /// Recorte visível do histórico conforme o filtro corrente.
  List<OcorrenciaModel> get _visiveis {
    final filtro = _filtro;
    if (filtro == null) return _ocorrencias;

    return _ocorrencias
        .where((ocorrencia) => ocorrencia.gravidade == filtro)
        .toList();
  }

  Future<void> _escolherFiltro() async {
    // Navegação assíncrona: a rota devolve a gravidade escolhida no `pop`.
    final escolhida = await Navigator.push<Gravidade>(
      context,
      MaterialPageRoute(builder: (_) => const FiltroScreen()),
    );

    if (!mounted || escolhida == null) return;

    setState(() => _filtro = escolhida);

    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Exibindo apenas logs do tipo: ${escolhida.rotulo}'),
        ),
      );
  }

  void _limparFiltro() {
    setState(() => _filtro = null);

    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Filtro removido: exibindo todos os logs.'),
        ),
      );
  }

  /// Alterna o reconhecimento de uma ocorrência específica.
  ///
  /// Troca apenas o item correspondente por uma nova instância — a lista
  /// permanece uma coleção de valores imutáveis e o `setState` redesenha só a
  /// linha afetada.
  void _alternarReconhecimento(OcorrenciaModel ocorrencia) {
    final indice = _ocorrencias.indexWhere(
      (item) => item.codigo == ocorrencia.codigo,
    );
    if (indice < 0) return;

    setState(() {
      _ocorrencias = List.of(_ocorrencias)
        ..[indice] = ocorrencia.copyWith(reconhecida: !ocorrencia.reconhecida);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Logs de ocorrência'),
        actions: [
          IconButton(
            tooltip: 'Filtrar por gravidade',
            icon: const Icon(Icons.filter_list),
            onPressed: _carregando ? null : _escolherFiltro,
          ),
        ],
      ),
      body: SafeArea(
        child: _carregando
            ? const _Carregando()
            : _Historico(
                ocorrencias: _visiveis,
                totalGeral: _ocorrencias.length,
                filtro: _filtro,
                onFiltrar: _escolherFiltro,
                onLimparFiltro: _limparFiltro,
                onReconhecer: _alternarReconhecimento,
              ),
      ),
    );
  }
}

/// Estado de carregamento: indicador centralizado durante os 2 s simulados.
class _Carregando extends StatelessWidget {
  const _Carregando();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: AppTheme.espacoLg),
          Text(
            'Consultando o servidor de logs…',
            style: tema.textTheme.bodyMedium?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Histórico carregado: cabeçalho de filtro + lista construída sob demanda.
class _Historico extends StatelessWidget {
  const _Historico({
    required this.ocorrencias,
    required this.totalGeral,
    required this.filtro,
    required this.onFiltrar,
    required this.onLimparFiltro,
    required this.onReconhecer,
  });

  final List<OcorrenciaModel> ocorrencias;
  final int totalGeral;
  final Gravidade? filtro;
  final VoidCallback onFiltrar;
  final VoidCallback onLimparFiltro;
  final ValueChanged<OcorrenciaModel> onReconhecer;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppTheme.espacoLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BotaoAcao(
                rotulo: 'Filtrar por gravidade',
                icone: Icons.filter_list,
                variante: VarianteBotao.secundario,
                onPressed: onFiltrar,
              ),
              const SizedBox(height: AppTheme.espacoMd),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      filtro == null
                          ? '$totalGeral ocorrências registradas'
                          : '${ocorrencias.length} de $totalGeral · '
                                'filtro: ${filtro!.rotulo}',
                      style: tema.textTheme.labelLarge?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (filtro != null)
                    TextButton.icon(
                      onPressed: onLimparFiltro,
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Limpar'),
                    ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: ocorrencias.isEmpty
              ? Center(
                  child: Text(
                    'Nenhuma ocorrência nesta gravidade.',
                    style: tema.textTheme.bodyMedium,
                  ),
                )
              // Só as linhas dentro do viewport são construídas.
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.espacoLg,
                    0,
                    AppTheme.espacoLg,
                    AppTheme.espacoXl,
                  ),
                  itemCount: ocorrencias.length,
                  itemBuilder: (context, indice) => Padding(
                    padding: const EdgeInsets.only(bottom: AppTheme.espacoMd),
                    child: LinhaOcorrencia(
                      ocorrencia: ocorrencias[indice],
                      onReconhecer: onReconhecer,
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
