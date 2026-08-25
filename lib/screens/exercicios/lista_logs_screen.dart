import 'package:flutter/material.dart';

/// Exercício 1 — O Otimizador de Listas (refatoração).
///
/// A versão original montava a lista com `SingleChildScrollView` + `Column`,
/// mapeando os 100 registros para widgets de uma vez só: todos os `Card`
/// nasciam em memória no instante em que a tela abria, mesmo os que estavam
/// centenas de pixels abaixo da dobra.
///
/// Aqui o `ListView.builder` assume o trabalho. Ele só chama o [itemBuilder]
/// para os índices que cabem no *viewport* (mais um pequeno respiro acima e
/// abaixo, o `cacheExtent`), destrói o que sai de cena e reaproveita os
/// elementos ao rolar. O custo deixa de crescer com o tamanho da lista e passa
/// a depender só do tamanho da tela.
class ListaLogsScreen extends StatelessWidget {
  const ListaLogsScreen({super.key});

  /// Quantidade de registros simulados vindos do chão de fábrica.
  static const int _totalRegistros = 100;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Logs Industriais'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      // `itemCount` informa o tamanho da lista sem materializar nada;
      // `itemBuilder` é chamado sob demanda, item a item.
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _totalRegistros,
        itemBuilder: (context, indice) {
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: Icon(
                Icons.history_toggle_off,
                color: Colors.green.shade700,
              ),
              title: Text('Registro de Máquina #${indice + 1}'),
              subtitle: const Text('Status: renderizado sob demanda'),
            ),
          );
        },
      ),
    );
  }
}
