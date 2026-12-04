class Sessao {
  Sessao({
    required this.token,
    required this.nome,
    required this.papel,
    this.telefone,
  });

  final String token;
  final String nome;
  final String papel;
  final String? telefone;

  factory Sessao.fromJson(Map<String, dynamic> json) => Sessao(
    token: json['token'] as String,
    nome: json['nome'] as String,
    papel: json['papel'] as String,
    telefone: json['telefone'] as String?,
  );
}

class AgendamentoItem {
  AgendamentoItem({required this.nome});

  final String nome;

  factory AgendamentoItem.fromJson(Map<String, dynamic> json) => AgendamentoItem(
    nome: json['nome'] as String,
  );
}

class Agendamento {
  Agendamento({
    required this.id,
    required this.clienteNome,
    required this.clienteTelefone,
    required this.servicos,
    required this.total,
    required this.dataHoraInicio,
    required this.status,
  });

  final int id;
  final String clienteNome;
  final String clienteTelefone;
  final List<AgendamentoItem> servicos;
  final num total;
  final String dataHoraInicio;
  final String status;

  String get nomesServicos => servicos.map((s) => s.nome).join(', ');

  String get data => dataHoraInicio.substring(0, 10);

  String get hora => dataHoraInicio.substring(11, 16);

  factory Agendamento.fromJson(Map<String, dynamic> json) => Agendamento(
    id: json['id'] as int,
    clienteNome: json['clienteNome'] as String,
    clienteTelefone: json['clienteTelefone'] as String,
    servicos: (json['servicos'] as List<dynamic>)
        .map((s) => AgendamentoItem.fromJson(s as Map<String, dynamic>))
        .toList(),
    total: json['total'] as num,
    dataHoraInicio: json['dataHoraInicio'] as String,
    status: json['status'] as String,
  );
}

class Profissional {
  Profissional({required this.id, required this.nome});

  final int id;
  final String nome;

  factory Profissional.fromJson(Map<String, dynamic> json) =>
      Profissional(id: json['id'] as int, nome: json['nome'] as String);
}

class BarbeariaDetalhe {
  BarbeariaDetalhe({
    required this.id,
    required this.nome,
    required this.barbeiros,
  });

  final int id;
  final String nome;
  final List<Profissional> barbeiros;

  factory BarbeariaDetalhe.fromJson(Map<String, dynamic> json) =>
      BarbeariaDetalhe(
        id: json['id'] as int,
        nome: json['nome'] as String,
        barbeiros: (json['barbeiros'] as List)
            .map((item) => Profissional.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
}
