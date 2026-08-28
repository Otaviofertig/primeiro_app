import 'package:flutter/material.dart';

import 'package:primeiro_app/screens/dashboard_screen.dart';
import 'package:primeiro_app/themes/app_theme.dart';
import 'package:primeiro_app/widgets/botao_acao.dart';
import 'package:primeiro_app/widgets/campo_formulario.dart';

/// Tela 1 — Portal de acesso do supervisório.
///
/// É `StatefulWidget` por duas razões de ciclo de vida:
///
/// 1. **Controladores de texto.** Os dois `TextEditingController` são criados
///    aqui e destruídos em [dispose]. Sem isso, cada visita à tela deixaria um
///    controlador vivo escutando o campo — vazamento clássico.
/// 2. **Visibilidade da senha.** O olho do campo alterna um `bool` com
///    `setState`.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  /// Identifica o `Form` para disparar a validação dos campos.
  final _chaveDoFormulario = GlobalKey<FormState>();

  final _usuario = TextEditingController();
  final _senha = TextEditingController();

  bool _senhaVisivel = false;

  @override
  void dispose() {
    // Recursos abertos no ciclo de vida desta tela: liberados antes de
    // `super.dispose()`, na ordem inversa da criação.
    _senha.dispose();
    _usuario.dispose();
    super.dispose();
  }

  void _entrar() {
    // `validate()` roda os validadores de todos os campos do formulário.
    if (!(_chaveDoFormulario.currentState?.validate() ?? false)) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DashboardScreen(operador: _usuario.text.trim()),
      ),
    );
  }

  /// Validador comum aos dois campos: exige conteúdo e recebe a mensagem já
  /// pronta, para não ter que concordar gênero em tempo de execução.
  String? _obrigatorio(String? valor, String mensagem) {
    if (valor == null || valor.trim().isEmpty) return mensagem;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.espacoXl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _chaveDoFormulario,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.precision_manufacturing_outlined,
                      size: 72,
                      color: tema.colorScheme.primary,
                    ),
                    const SizedBox(height: AppTheme.espacoLg),
                    Text(
                      'Supervisão Industrial',
                      textAlign: TextAlign.center,
                      style: tema.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppTheme.espacoSm),
                    Text(
                      'Acesso ao monitoramento de máquinas e ao histórico '
                      'de ocorrências da planta.',
                      textAlign: TextAlign.center,
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppTheme.espacoXxl),
                    CampoFormulario(
                      rotulo: 'Usuário',
                      dica: 'matricula.operador',
                      icone: Icons.badge_outlined,
                      controlador: _usuario,
                      acaoDoTeclado: TextInputAction.next,
                      validador: (valor) =>
                          _obrigatorio(valor, 'Informe o usuário.'),
                    ),
                    const SizedBox(height: AppTheme.espacoLg),
                    CampoFormulario(
                      rotulo: 'Senha',
                      icone: Icons.lock_outline,
                      controlador: _senha,
                      ocultarTexto: !_senhaVisivel,
                      acaoDoTeclado: TextInputAction.done,
                      onSubmetido: (_) => _entrar(),
                      validador: (valor) =>
                          _obrigatorio(valor, 'Informe a senha.'),
                      sufixo: IconButton(
                        tooltip: _senhaVisivel ? 'Ocultar senha' : 'Ver senha',
                        icon: Icon(
                          _senhaVisivel
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () {
                          setState(() => _senhaVisivel = !_senhaVisivel);
                        },
                      ),
                    ),
                    const SizedBox(height: AppTheme.espacoXl),
                    BotaoAcao(
                      rotulo: 'Entrar no supervisório',
                      icone: Icons.login,
                      onPressed: _entrar,
                    ),
                    const SizedBox(height: AppTheme.espacoLg),
                    Text(
                      'Protótipo acadêmico — qualquer usuário e senha '
                      'preenchidos liberam o acesso.',
                      textAlign: TextAlign.center,
                      style: tema.textTheme.labelSmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
