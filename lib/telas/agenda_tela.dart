import 'package:material_ui/material_ui.dart';

import '../barbearia_api.dart';
import '../modelos.dart';

class TelaAgenda extends StatefulWidget {
  const TelaAgenda({super.key, required this.api});

  final BarbeariaApi api;

  @override
  State<TelaAgenda> createState() => _TelaAgendaState();
}

class _TelaAgendaState extends State<TelaAgenda> {
  final _data = TextEditingController();
  List<Agendamento> _agendamentos = [];
  BarbeariaDetalhe? _barbearia;
  int? _profissionalId;
  bool _carregando = false;
  String _mensagem = '';

  @override
  void initState() {
    super.initState();
    _carregarBarbearia();
  }

  @override
  void dispose() {
    _data.dispose();
    super.dispose();
  }

  Future<void> _carregarBarbearia() async {
    try {
      final barbearia = await widget.api.minhaBarbearia();
      if (!mounted) return;
      setState(() {
        _barbearia = barbearia;
        _mensagem = barbearia == null
            ? 'Cadastre sua barbearia pelo site.'
            : '';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _mensagem = 'Não foi possível carregar sua barbearia.');
    }
  }

  Future<void> _carregar() async {
    final profissionalId = _profissionalId;
    if (profissionalId == null) return;
    setState(() {
      _carregando = true;
      _mensagem = '';
    });
    try {
      final agendamentos = await widget.api.agenda(profissionalId, _data.text);
      if (!mounted) return;
      setState(() {
        _agendamentos = agendamentos;
        _carregando = false;
        if (agendamentos.isEmpty) _mensagem = 'Nenhum agendamento nesta data.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _mensagem = 'Não foi possível carregar a agenda.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Agenda do dia', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        if (_barbearia != null)
          DropdownButtonFormField<int>(
            initialValue: _profissionalId,
            decoration: const InputDecoration(labelText: 'Barbeiro'),
            items: [
              for (final barbeiro in _barbearia!.barbeiros)
                DropdownMenuItem(
                  value: barbeiro.id,
                  child: Text(barbeiro.nome),
                ),
            ],
            onChanged: (valor) => setState(() => _profissionalId = valor),
          ),
        const SizedBox(height: 8),
        TextField(
          controller: _data,
          decoration: const InputDecoration(labelText: 'Data (AAAA-MM-DD)'),
          keyboardType: TextInputType.datetime,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed:
              _carregando || _profissionalId == null || _data.text.isEmpty
              ? null
              : _carregar,
          child: const Text('Ver agenda'),
        ),
        if (_carregando)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: LinearProgressIndicator(),
          ),
        if (_mensagem.isNotEmpty) Text(_mensagem),
        for (final agendamento in _agendamentos)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Text(agendamento.hora),
            title: Text(
              '${agendamento.clienteNome} - ${agendamento.nomesServicos}',
            ),
            subtitle: Text(
              '${agendamento.clienteTelefone} · ${agendamento.status}',
            ),
          ),
      ],
    );
  }
}
