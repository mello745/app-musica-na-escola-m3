import 'package:material_ui/material_ui.dart';

import '../dados/modelos.dart';
import 'aulas.dart';
import 'cadastros.dart';
import 'comum.dart';
import 'painel.dart';
import 'perfil.dart';
import 'relatorio.dart';
import 'turmas.dart';

class _Aba {
  const _Aba(this.rotulo, this.titulo, this.icone, this.tela);

  final String rotulo;
  final String titulo;
  final IconData icone;
  final Widget Function(Usuario) tela;
}

/// A área do perfil logado. Cada perfil tem as suas abas, então o acadêmico nem tem caminho
/// para as telas do coordenador (F7, RN7). Em tela larga as abas vão para uma barra lateral.
class AreaTela extends StatefulWidget {
  const AreaTela({super.key, required this.usuario});

  final Usuario usuario;

  @override
  State<AreaTela> createState() => _AreaTelaState();
}

class _AreaTelaState extends State<AreaTela> {
  var _aba = 0;
  // Chave global por aba: ao girar a tela, a aba muda de lugar (barra de baixo ↔ barra lateral) sem ser
  // recriada, então não perde o filtro escolhido nem o aviso para recarregar quando uma tela por cima fecha.
  final _chaves = List.generate(3, (_) => GlobalKey());

  List<_Aba> get _abas => widget.usuario.perfil == Perfil.academico
      ? [
          _Aba('Início', 'Aulas de hoje', Icons.home_outlined, (u) => InicioTela(usuario: u)),
          _Aba('Agenda', 'Agenda', Icons.calendar_month_outlined, (u) => AgendaTela(usuario: u)),
          _Aba('Turmas', 'Turmas', Icons.groups_outlined, (u) => TurmasTela(usuario: u)),
        ]
      : [
          _Aba('Painel', 'Painel', Icons.dashboard_outlined, (u) => PainelTela(usuario: u)),
          _Aba('Cadastros', 'Cadastros', Icons.folder_outlined, (u) => const CadastrosTela()),
          _Aba('Relatório', 'Relatório', Icons.bar_chart, (u) => const RelatorioTela()),
        ];

  @override
  Widget build(BuildContext context) {
    final abas = _abas;
    final larga = telaLarga(context);
    // Uma chave por aba: a aba recarrega ao ser escolhida de novo, para mostrar o que mudou em outra tela.
    final corpo = KeyedSubtree(key: _chaves[_aba], child: abas[_aba].tela(widget.usuario));

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(abas[_aba].titulo),
            Text(widget.usuario.nome, style: const TextStyle(fontSize: Medidas.legenda, color: Cores.textoSecundario)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Trocar perfil',
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const PerfilTela())),
          ),
        ],
      ),
      body: larga
          ? Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [ // sem stretch, aba curta ficava no meio da altura
              NavigationRail(
                selectedIndex: _aba,
                onDestinationSelected: (i) => setState(() => _aba = i),
                labelType: NavigationRailLabelType.all,
                indicatorColor: Cores.primariaClara,
                destinations: [
                  for (final a in abas) NavigationRailDestination(icon: Icon(a.icone), label: Text(a.rotulo)),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: corpo),
            ])
          : corpo,
      bottomNavigationBar: larga
          ? null
          : NavigationBar(
              selectedIndex: _aba,
              onDestinationSelected: (i) => setState(() => _aba = i),
              indicatorColor: Cores.primariaClara,
              destinations: [for (final a in abas) NavigationDestination(icon: Icon(a.icone), label: a.rotulo)],
            ),
    );
  }
}
