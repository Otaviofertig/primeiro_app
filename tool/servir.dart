// Servidor HTTP mínimo para abrir o build web do supervisório no navegador.
//
// O `web/index.html` do projeto é apenas um template: ele só vira uma página
// utilizável depois de `flutter build web`, e mesmo assim não abre por
// `file://` — o navegador bloqueia o carregamento dos módulos. Este script
// serve a pasta do build por HTTP usando só a biblioteca padrão do Dart.
//
// Uso:
//   flutter build web
//   dart run tool/servir.dart            # http://localhost:8080
//   dart run tool/servir.dart 9000       # outra porta

import 'dart:io';

/// Tipos de conteúdo dos arquivos gerados pelo build web.
const Map<String, String> _tipos = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.wasm': 'application/wasm',
  '.css': 'text/css; charset=utf-8',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.gif': 'image/gif',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
  '.woff': 'font/woff',
  '.woff2': 'font/woff2',
  '.bin': 'application/octet-stream',
  '.map': 'application/json; charset=utf-8',
};

Future<void> main(List<String> args) async {
  final porta = args.isNotEmpty ? int.tryParse(args.first) ?? 8080 : 8080;
  final raiz = Directory('build/web');

  if (!raiz.existsSync()) {
    stderr.writeln(
      'Pasta build/web não encontrada.\n'
      'Rode "flutter build web" antes de servir o app.',
    );
    exitCode = 1;
    return;
  }

  final servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, porta);
  stdout.writeln('Supervisório servido em http://localhost:$porta');
  stdout.writeln('Ctrl+C para encerrar.');

  await for (final requisicao in servidor) {
    await _responder(requisicao, raiz);
  }
}

Future<void> _responder(HttpRequest requisicao, Directory raiz) async {
  final resposta = requisicao.response;

  try {
    final arquivo = _resolver(requisicao.uri.path, raiz);

    if (arquivo == null) {
      resposta.statusCode = HttpStatus.notFound;
      resposta.headers.contentType = ContentType.text;
      resposta.write('404 — ${requisicao.uri.path}');
      await resposta.close();
      return;
    }

    final extensao = _extensao(arquivo.path);
    resposta.headers.set(
      HttpHeaders.contentTypeHeader,
      _tipos[extensao] ?? 'application/octet-stream',
    );
    // O build é servido durante o desenvolvimento: nada de cache.
    resposta.headers.set(HttpHeaders.cacheControlHeader, 'no-store');

    if (extensao == '.html') {
      // O build para o GitHub Pages usa <base href="/primeiro_app/">, que
      // quebraria ao servir na raiz. Aqui o base volta a ser "/".
      final html = arquivo.readAsStringSync().replaceAll(
        RegExp(r'<base href="[^"]*">'),
        '<base href="/">',
      );
      resposta.write(html);
    } else {
      await resposta.addStream(arquivo.openRead());
    }

    await resposta.close();
  } catch (erro) {
    stderr.writeln('Falha ao servir ${requisicao.uri.path}: $erro');
    resposta.statusCode = HttpStatus.internalServerError;
    await resposta.close();
  }
}

/// Traduz o caminho pedido em um arquivo dentro da pasta do build.
///
/// Devolve `null` quando o arquivo não existe ou escapa da pasta servida.
File? _resolver(String caminho, Directory raiz) {
  final relativo = caminho == '/' || caminho.isEmpty
      ? 'index.html'
      : Uri.decodeComponent(caminho.substring(1));

  final base = raiz.absolute.uri.normalizePath();
  final alvo = base.resolve(relativo).normalizePath();

  // Impede que "../" alcance arquivos fora do build.
  if (!alvo.toString().startsWith(base.toString())) return null;

  final arquivo = File.fromUri(alvo);
  if (arquivo.existsSync()) return arquivo;

  // Rotas sem arquivo caem no index.html (navegação da própria aplicação).
  final indice = File.fromUri(base.resolve('index.html'));
  return indice.existsSync() ? indice : null;
}

String _extensao(String caminho) {
  final ponto = caminho.lastIndexOf('.');
  return ponto == -1 ? '' : caminho.substring(ponto).toLowerCase();
}
