import '../dados/datas.dart';
import '../dados/modelos.dart';
import '../dados/repositorio.dart';

/// De segunda até hoje. [semRegistro] = aulas previstas nas turmas ativas que ninguém registrou (inclui as de hoje).
class ResumoSemana {
  const ResumoSemana(this.segunda, this.realizadas, this.naoRealizadas, this.semRegistro);

  final DateTime segunda;
  final int realizadas;
  final int naoRealizadas;
  final int semRegistro;
}

class AlunoFaltoso {
  const AlunoFaltoso(this.aluno, this.turma, this.escola);

  final Aluno aluno;
  final Turma turma;
  final Escola escola;
}

/// Painel do coordenador: resumo da semana e os avisos que pedem uma ação.
class PainelViewModel {
  ResumoSemana resumo(DateTime hoje) {
    final segunda = hoje.segunda;
    final aulas = Repositorio.aulasNoPeriodo(segunda, hoje);
    var semRegistro = 0;
    for (var dia = segunda; !dia.isAfter(hoje); dia = dia.maisDias(1)) {
      semRegistro += Repositorio.turmas()
          .where((t) => t.ativa && t.diaSemana == dia.weekday && Repositorio.aulaDaTurmaNaData(t.id, dia) == null)
          .length;
    }
    return ResumoSemana(
      segunda,
      aulas.where((a) => a.status == StatusAula.realizada).length,
      aulas.where((a) => a.status == StatusAula.naoRealizada).length,
      semRegistro,
    );
  }

  String nome(int? usuarioId) => usuarioId == null ? '' : Repositorio.usuario(usuarioId)?.nome ?? '';

  List<Instrumento> atrasados(DateTime hoje) =>
      Repositorio.instrumentos().where((i) => i.ativo && i.atrasado(hoje)).toList()
        ..sort((a, b) => a.devolucao!.compareTo(b.devolucao!));

  /// Alunos ativos que faltaram às 3 últimas aulas realizadas da turma.
  List<AlunoFaltoso> faltosos() => [
        for (final turma in Repositorio.turmas().where((t) => t.ativa)) ..._faltososDa(turma),
      ]..sort((a, b) => a.aluno.nome.compareTo(b.aluno.nome));

  List<AlunoFaltoso> _faltososDa(Turma turma) {
    final ultimas = Repositorio.aulasDaTurma(turma.id).where((a) => a.status == StatusAula.realizada).take(3).toList();
    if (ultimas.length < 3) return const [];
    final presencas = ultimas.expand((a) => Repositorio.presencasDaAula(a.id)).toList();
    final escola = Repositorio.escola(turma.escolaId)!;
    bool faltouTodas(Aluno aluno) {
      final dele = presencas.where((p) => p.alunoId == aluno.id).toList();
      return dele.length == 3 && dele.every((p) => !p.presente);
    }

    return [for (final aluno in Repositorio.alunosDaTurma(turma.id)) if (faltouTodas(aluno)) AlunoFaltoso(aluno, turma, escola)];
  }
}
