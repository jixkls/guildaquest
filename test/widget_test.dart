import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildaquest/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(const GuildaQuestApp());
    await tester.pumpAndSettle();
  }

  Future<void> submitLogin(WidgetTester tester, String user, String pass) async {
    await tester.enterText(find.widgetWithText(TextFormField, 'Usuário'), user);
    await tester.enterText(find.widgetWithText(TextFormField, 'Senha'), pass);
    await tester.tap(find.text('Entrar como Admin'));
    // _submit simula um pequeno atraso de autenticação (400ms)
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
  }

  group('tela de login', () {
    testWidgets('campos vazios bloqueiam o envio com mensagens', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.text('Entrar como Admin'));
      await tester.pumpAndSettle();

      expect(find.text('Usuário é obrigatório.'), findsOneWidget);
      expect(find.text('Senha é obrigatória.'), findsOneWidget);
    });

    testWidgets('senha curta é rejeitada pelo validador', (tester) async {
      await pumpApp(tester);

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Usuário'), 'admin');
      await tester.enterText(find.widgetWithText(TextFormField, 'Senha'), '123');
      await tester.tap(find.text('Entrar como Admin'));
      await tester.pumpAndSettle();

      expect(find.text('Senha deve ter pelo menos 6 caracteres.'), findsOneWidget);
    });

    testWidgets('credenciais erradas mostram erro e não navegam', (tester) async {
      await pumpApp(tester);

      await submitLogin(tester, 'admin', 'senhaerrada');

      expect(find.text('Usuário ou senha inválidos.'), findsOneWidget);
      // Continua no login: o painel (com o Cofre da guilda) não foi alcançado.
      expect(find.text('Cofre da guilda'), findsNothing);
    });

    testWidgets('credenciais corretas navegam para o painel', (tester) async {
      await pumpApp(tester);

      await submitLogin(tester, 'admin', 'guilda123');

      // Home com abas Painel/Atalhos; o Painel é a aba inicial.
      expect(find.text('Atalhos'), findsOneWidget);
      expect(find.text('Aventureiros'), findsOneWidget);
    });
  });
}
