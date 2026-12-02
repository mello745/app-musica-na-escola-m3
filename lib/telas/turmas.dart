import 'package:material_ui/material_ui.dart';

import '../dados/datas.dart';
import '../dados/modelos.dart';
import '../logica/turmas.dart';
import 'aulas.dart';
import 'comum.dart';

/// Aba Turmas do acadêmico: toca numa turma para ver o histórico (F6).
class TurmasTela extends StatelessWidget {
  const TurmasTela({super.key, required this.usuario});

  final Usuario usuario;

  @override
  Widget build(BuildContext context) {
    final turmas = TurmasViewModel().turmasDoAcademico(usuario.id);
    return ListaDeCartoes(
      vazio: 'Você ainda não tem turmas',
      itens: [
        for (final item in turmas)
          Cartao(
            titulo: item.turma.titulo,
            subtitulo: item.escola.nome,
            detalhes: '${maiuscula(nomeDoDia(item.turma.diaSemana))} · ${item.turma.horaInicio} – ${item.turma.horaFim} · '
                '${item.alunos} ${item.alunos == 1 ? 'aluno' : 'alunos'}',
            aoTocar: () => abrir(context, HistoricoTela(usuario: usuario, turma: item.turma)),
          ),
      ],
    );
  }
}

/// F6 Histórico da turma. Tocar numa aula abre a tela Aula (as regras de edição continuam valendo).
class HistoricoTela extends StatefulWidget {
  const HistoricoTela({super.key, required this.usuario, required this.turma});

  final Usuario usuario;
  final Turma turma;

  @override
  State<HistoricoTela> createState() => _HistoricoTelaState();
}

class _HistoricoTelaState extends State<HistoricoTela> {
  @override
  Widget build(BuildContext context) {
    final itens = TurmasViewModel().historico(widget.turma.id);
    return Scaffold(
      appBar: AppBar(title: Text(widget.turma.titulo)),
      body: ListaDeCartoes(
        vazio: 'Nenhuma aula registrada ainda',
        itens: [
          for (final item in itens)
            _CartaoHistorico(
              item: item,
              aoTocar: () async {
                await abrir(context, AulaTela(usuario: widget.usuario, turmaId: widget.turma.id, data: item.aula.data));
                setState(() {}); // mostra uma edição recém-salva
              },
            ),
        ],
      ),
    );
  }
}

class _CartaoHistorico extends StatelessWidget {
  const _CartaoHistorico({required this.item, required this.aoTocar});

  final ItemHistorico item;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final aula = item.aula;
    final realizada = aula.status == StatusAula.realizada;
    return Cartao(
      titulo: '${maiuscula(nomeDoDia(aula.data.weekday))}, ${aula.data.formatada}',
      aoTocar: aoTocar,
      conteudo: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(realizada ? 'Realizada' : 'Não realizada',
              style: TextStyle(
                  fontSize: Medidas.legenda,
                  fontWeight: FontWeight.bold,
                  color: realizada ? Cores.realizada : Cores.textoSecundario)),
          const SizedBox(height: 4),
          Text(realizada ? aula.conteudo : 'Motivo: ${aula.motivo}'),
          if (aula.observacoes.trim().isNotEmpty)
            Text(aula.observacoes, style: const TextStyle(fontSize: Medidas.legenda, color: Cores.textoSecundario)),
          if (realizada)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('${item.presentes} de ${item.total} presentes',
                  style: const TextStyle(fontSize: Medidas.legenda, color: Cores.primaria, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }
}
