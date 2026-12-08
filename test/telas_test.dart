import 'package:material_ui/material_ui.dart';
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

  // CT-F8-07 e defeito D-07: girar troca a barra de abas de lugar, e antes isso recriava a aba.
  testWidgets('girar a tela não recria a aba: o filtro do relatório continua', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 900); // em pé
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const App());
    await tester.tap(find.text('Entrar como Coordenador'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Relatório'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Todas as escolas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Escola Estadual Rio Azul').last);
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(900, 420); // deitado: abas na barra lateral
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Escola Estadual Rio Azul'), findsWidgets);
    expect(find.text('Todas as escolas'), findsNothing);
  });

  // Defeito D-09: no tablet, aba com pouco conteúdo ficava no meio da altura da tela.
  testWidgets('tablet: o conteúdo da aba começa no topo, ao lado da barra lateral', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1280);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const App());
    await tester.tap(find.text('Entrar como Coordenador'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cadastros').last);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(tester.getTopLeft(find.text('Escolas')).dy, lessThan(250));
  });
}
