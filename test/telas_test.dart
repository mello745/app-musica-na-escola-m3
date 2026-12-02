import 'package:flutter_test/flutter_test.dart';
import 'package:musica_nas_escolas/app.dart';

// Fumaça das telas: os dois perfis entram e veem a primeira aba (F1, F2 e Painel).
void main() {
  testWidgets('acadêmico escolhe o nome e vê as aulas de hoje', (tester) async {
    await tester.pumpWidget(const App());
    await tester.tap(find.text('Entrar como Acadêmico'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ana Beatriz Souza'));
    await tester.pumpAndSettle();
    expect(find.text('Aulas de hoje'), findsOneWidget);
    expect(find.text('Turmas'), findsOneWidget); // aba do acadêmico
    expect(find.text('Cadastros'), findsNothing); // RN7: sem caminho para as telas do coordenador
  });

  testWidgets('coordenador entra no painel e abre o relatório', (tester) async {
    await tester.pumpWidget(const App());
    await tester.tap(find.text('Entrar como Coordenador'));
    await tester.pumpAndSettle();
    expect(find.text('Esta semana'), findsOneWidget);
    await tester.tap(find.text('Relatório'));
    await tester.pumpAndSettle();
    expect(find.text('Aulas e público atendido'), findsOneWidget);
  });
}
