import '../dados/modelos.dart';
import '../dados/repositorio.dart';

class ResumoTurma {
  const ResumoTurma(this.turma, this.escola, this.alunos);

  final Turma turma;
  final Escola escola;
  final int alunos;
}

/// Uma aula do histórico com a contagem da chamada (0 de 0 quando não foi realizada).
class ItemHistorico {
  const ItemHistorico(this.aula, this.presentes, this.total);

  final Aula aula;
  final int presentes;
  final int total;
}

/// F6: as turmas do acadêmico e o histórico de cada uma, para quem assume a turma saber o que já foi feito.
class TurmasViewModel {
  /// RN2: só as turmas do acadêmico, na ordem da semana.
  List<ResumoTurma> turmasDoAcademico(int academicoId) {
    final turmas = Repositorio.turmasDoAcademico(academicoId)
      ..sort((a, b) => a.diaSemana != b.diaSemana ? a.diaSemana - b.diaSemana : a.horaInicio.compareTo(b.horaInicio));
    return [
      for (final t in turmas) ResumoTurma(t, Repositorio.escola(t.escolaId)!, Repositorio.alunosDaTurma(t.id).length),
    ];
  }

  /// Aulas registradas da turma, da mais recente para a mais antiga.
  List<ItemHistorico> historico(int turmaId) => Repositorio.aulasDaTurma(turmaId).map((aula) {
        final presencas = Repositorio.presencasDaAula(aula.id);
        return ItemHistorico(aula, presencas.where((p) => p.presente).length, presencas.length);
      }).toList();
}
