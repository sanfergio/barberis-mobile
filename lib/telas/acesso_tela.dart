import 'package:material_ui/material_ui.dart';

import '../barbearia_api.dart';

class AcessoTela extends StatefulWidget {
  const AcessoTela({
    super.key,
    required this.api,
    required this.papel,
    required this.aoEntrar,
  });

  final BarbeariaApi api;
  final String papel;
  final VoidCallback aoEntrar;

  @override
  State<AcessoTela> createState() => _AcessoTelaState();
}

class _AcessoTelaState extends State<AcessoTela> {
  final _nome = TextEditingController();
  final _telefone = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();

  bool _modoCadastro = false;
  bool _carregando = false;
  String _mensagem = '';

  @override
  void dispose() {
    _nome.dispose();
    _telefone.dispose();
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  void _atualizar(VoidCallback alteracao) {
    if (mounted) setState(alteracao);
  }

  Future<void> _enviar() async {
    _atualizar(() {
      _carregando = true;
      _mensagem = '';
    });
    try {
      if (_modoCadastro) {
        await widget.api.cadastrar(
          widget.papel,
          nome: _nome.text,
          telefone: _telefone.text,
          email: _email.text,
          senha: _senha.text,
        );
      } else {
        await widget.api.entrar(widget.papel, _email.text, _senha.text);
      }
      _atualizar(() => _carregando = false);
      widget.aoEntrar();
    } on ApiException catch (erro) {
      _atualizar(() {
        _carregando = false;
        _mensagem = _mensagemErro(erro.status);
      });
    }
  }

  String _mensagemErro(int? status) {
    if (status == 401) {
      return 'E-mail ou senha inválidos para ${widget.papel.toLowerCase()}.';
    }
    if (status == 409) return 'Este e-mail já está cadastrado.';
    if (status == 400) return 'Dados inválidos. Confira os campos.';
    return 'Não foi possível concluir. Tente novamente.';
  }

  @override
  Widget build(BuildContext context) {
    final papel = widget.papel.toLowerCase();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(child: Image.asset('assets/logo-barberis.png', height: 80)),
        const SizedBox(height: 16),
        Text(
          _modoCadastro ? 'Cadastro de $papel' : 'Entrar como $papel',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        if (_modoCadastro) ...[
          TextField(
            key: const Key('nomeAcesso'),
            controller: _nome,
            decoration: const InputDecoration(labelText: 'Nome'),
            maxLength: 80,
          ),
          TextField(
            key: const Key('telefoneAcesso'),
            controller: _telefone,
            decoration: const InputDecoration(labelText: 'Telefone'),
            keyboardType: TextInputType.phone,
          ),
        ],
        TextField(
          key: const Key('emailAcesso'),
          controller: _email,
          decoration: const InputDecoration(labelText: 'E-mail'),
          keyboardType: TextInputType.emailAddress,
        ),
        TextField(
          key: const Key('senhaAcesso'),
          controller: _senha,
          decoration: const InputDecoration(labelText: 'Senha'),
          obscureText: true,
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _carregando ? null : _enviar,
          child: Text(_modoCadastro ? 'Cadastrar' : 'Entrar'),
        ),
        TextButton(
          onPressed: _carregando
              ? null
              : () => _atualizar(() {
                  _modoCadastro = !_modoCadastro;
                  _mensagem = '';
                }),
          child: Text(
            _modoCadastro ? 'Já tenho conta' : 'Ainda não tenho conta',
          ),
        ),
        if (_carregando)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: LinearProgressIndicator(),
          ),
        if (_mensagem.isNotEmpty)
          Text(
            _mensagem,
            key: const Key('erroAcesso'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    );
  }
}
