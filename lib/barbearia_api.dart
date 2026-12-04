import 'dart:convert';

import 'package:http/http.dart' as http;

import 'modelos.dart';

class ApiException implements Exception {
  ApiException(this.status, this.mensagem);

  final int? status;
  final String mensagem;

  @override
  String toString() => mensagem;
}

class BarbeariaApi {
  BarbeariaApi({String? baseUrl, http.Client? cliente})
    : baseUrl = baseUrl ?? _urlPadrao,
      _cliente = cliente ?? http.Client();

  static const _urlPadrao = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:5000',
  );
  static const _tempoLimite = Duration(seconds: 3);

  final String baseUrl;
  final http.Client _cliente;
  Sessao? sessao;

  Future<void> entrar(String papel, String email, String senha) async {
    final resposta = await _postJson('/api/auth/${papel.toLowerCase()}/login', {
      'email': email,
      'senha': senha,
    });
    sessao = Sessao.fromJson(resposta as Map<String, dynamic>);
  }

  Future<void> cadastrar(
    String papel, {
    required String nome,
    required String telefone,
    required String email,
    required String senha,
  }) async {
    final resposta = await _postJson(
      '/api/auth/${papel.toLowerCase()}/cadastro',
      {'nome': nome, 'telefone': telefone, 'email': email, 'senha': senha},
    );
    sessao = Sessao.fromJson(resposta as Map<String, dynamic>);
  }

  void sair() {
    sessao = null;
  }

  Future<BarbeariaDetalhe?> minhaBarbearia() async {
    final lista = await _get('/api/barbearias/minhas') as List;
    if (lista.isEmpty) return null;
    final id = (lista.first as Map<String, dynamic>)['id'] as int;
    final detalhe = await _get('/api/barbearias/$id') as Map<String, dynamic>;
    return BarbeariaDetalhe.fromJson(detalhe);
  }

  Future<List<Agendamento>> agenda(int profissionalId, String data) async {
    final lista = await _get('/api/agenda', {
      'profissionalId': '$profissionalId',
      'data': data,
    });
    return _agendamentos(lista);
  }

  List<Agendamento> _agendamentos(Object? lista) {
    return (lista as List)
        .map((item) => Agendamento.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Object?> _get(String caminho, [Map<String, String>? query]) async {
    final uri = Uri.parse('$baseUrl$caminho').replace(queryParameters: query);
    final resposta = await _executar(
      () => _cliente.get(uri, headers: _cabecalhos()),
    );
    return jsonDecode(resposta.body);
  }

  Future<Object?> _postJson(String caminho, Map<String, Object> corpo) async {
    final uri = Uri.parse('$baseUrl$caminho');
    final resposta = await _executar(
      () => _cliente.post(
        uri,
        headers: _cabecalhos(json: true),
        body: jsonEncode(corpo),
      ),
    );
    return resposta.body.isEmpty ? null : jsonDecode(resposta.body);
  }

  Map<String, String> _cabecalhos({bool json = false}) {
    return {
      if (json) 'Content-Type': 'application/json',
      if (sessao != null) 'Authorization': 'Bearer ${sessao!.token}',
    };
  }

  Future<http.Response> _executar(
    Future<http.Response> Function() chamada,
  ) async {
    final http.Response resposta;
    try {
      resposta = await chamada().timeout(_tempoLimite);
    } catch (_) {
      throw ApiException(null, 'Não foi possível conectar ao servidor.');
    }
    if (resposta.statusCode >= 400) {
      throw ApiException(
        resposta.statusCode,
        'Falha na comunicação com o servidor.',
      );
    }
    return resposta;
  }
}
