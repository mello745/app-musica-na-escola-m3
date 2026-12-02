import 'package:material_ui/material_ui.dart';

import '../dados/datas.dart';
import '../dados/modelos.dart';
import '../logica/cadastros.dart';
import '../logica/painel.dart';
import 'cadastros.dart';
import 'comum.dart';

/// Início do coordenador: o resumo da semana e o que precisa de atenção.
class PainelTela extends StatefulWidget {
  const PainelTela({super.key, required this.usuario});

  final Usuario usuario;

  @override
  State<PainelTela> createState() => _PainelTelaState();
}

class _PainelTelaState extends State<PainelTela> {
  @override
  Widget build(BuildContext context) {
    final vm = PainelViewModel();
    final dia = hoje();
    final r = vm.resumo(dia);
    const nenhum = 'Nenhum no momento.';
    final atrasados = vm.atrasados(dia).map((i) =>
        '• ${i.tipo} ${i.patrimonio}: ${vm.nome(i.responsavelId)}, devolução em ${i.devolucao!.formatada}');
    final faltosos = vm.faltosos().map((f) => '• ${f.aluno.nome}: ${f.turma.titulo}, ${f.escola.nome}');

    return ListaDeCartoes(itens: [
      Cartao(
        titulo: 'Esta semana',
        subtitulo: '${r.segunda.formatada} a ${dia.formatada}',
        detalhesComoTexto: true,
        detalhes: [
          'Aulas realizadas: ${r.realizadas}',
          'Aulas não realizadas: ${r.naoRealizadas}',
          'Sem registro ainda (inclui as de hoje): ${r.semRegistro}',
        ].join('\n'),
      ),
      Cartao(
        titulo: 'Instrumentos com devolução atrasada',
        subtitulo: 'Toque para abrir os instrumentos',
        detalhesComoTexto: true,
        detalhes: atrasados.isEmpty ? nenhum : atrasados.join('\n'),
        // Tocar nos atrasados abre a lista de instrumentos, onde se registra a devolução.
        aoTocar: () async {
          await abrir(context, const ListaCadastroTela(tipo: TipoCadastro.instrumentos));
          setState(() {});
        },
      ),
      Cartao(
        titulo: 'Alunos com 3 faltas seguidas',
        subtitulo: 'Nas 3 últimas aulas realizadas da turma. Vale avisar a escola.',
        detalhesComoTexto: true,
        detalhes: faltosos.isEmpty ? nenhum : faltosos.join('\n'),
      ),
    ]);
  }
}
