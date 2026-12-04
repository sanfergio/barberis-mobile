import 'package:barbershop_mobile/barbearia_api.dart';
import 'package:barbershop_mobile/telas/acesso_tela.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeApi extends BarbeariaApi {
  FakeApi({this.statusEntrada});

  final int? statusEntrada;

  @override
  Future<void> entrar(String papel, String email, String senha) async {
    if (statusEntrada != null) throw ApiException(statusEntrada, 'erro');
  }
}

Future<void> montar(WidgetTester tester, FakeApi api) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AcessoTela(api: api, papel: 'Barbeiro', aoEntrar: () {}),
      ),
    ),
  );
}

void main() {
  testWidgets('AcessoTela_SenhaInvalidaMostraErro', (tester) async {
    await montar(tester, FakeApi(statusEntrada: 401));

    await tester.enterText(find.byKey(const Key('emailAcesso')), 'x@x.com');
    await tester.enterText(find.byKey(const Key('senhaAcesso')), 'errada');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    expect(
      find.text('E-mail ou senha inválidos para barbeiro.'),
      findsOneWidget,
    );
  });

  testWidgets('AcessoTela_CadastroMostraCampoNome', (tester) async {
    await montar(tester, FakeApi());
    expect(find.byKey(const Key('nomeAcesso')), findsNothing);

    await tester.tap(find.text('Ainda não tenho conta'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('nomeAcesso')), findsOneWidget);
  });
}
