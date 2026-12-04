import 'package:material_ui/material_ui.dart';

import 'barbearia_api.dart';
import 'telas/acesso_tela.dart';
import 'telas/agenda_tela.dart';
import 'tema.dart';

void main() {
  runApp(const BarbeariaApp());
}

class BarbeariaApp extends StatelessWidget {
  const BarbeariaApp({super.key, this.api});

  final BarbeariaApi? api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Barbearia',
      theme: temaBarbearia(),
      home: _Principal(api: api ?? BarbeariaApi()),
    );
  }
}

class _Principal extends StatefulWidget {
  const _Principal({required this.api});

  final BarbeariaApi api;

  @override
  State<_Principal> createState() => _PrincipalState();
}

class _PrincipalState extends State<_Principal> {
  void _atualizar() => setState(() {});

  void _sair() {
    widget.api.sair();
    _atualizar();
  }

  @override
  Widget build(BuildContext context) {
    final sessao = widget.api.sessao;
    return Scaffold(
      appBar: AppBar(
        title: Image.asset('assets/logo-barberis-branco.png', height: 32),
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              child: Image.asset('assets/logo-barberis-branco.png'),
            ),
            if (sessao != null) ...[
              ListTile(
                leading: const Icon(Icons.person),
                title: Text(sessao.nome),
                subtitle: Text(sessao.papel),
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Sair'),
                onTap: () {
                  Navigator.pop(context);
                  _sair();
                },
              ),
            ],
          ],
        ),
      ),
      body: SafeArea(
        child: sessao?.papel == 'Barbeiro'
            ? TelaAgenda(api: widget.api)
            : AcessoTela(
                api: widget.api,
                papel: 'Barbeiro',
                aoEntrar: _atualizar,
              ),
      ),
    );
  }
}
