import '../dados/datas.dart';
import '../dados/modelos.dart';
import '../dados/repositorio.dart';

/// Uma aula prevista numa data. [registro] é a aula salva nesse dia, ou null se ainda está pendente.
class AulaAgendada {
  const AulaAgendada(this.turma, this.escola, this.data, this.registro);

  final Turma turma;
  final Escola escola;
  final DateTime data;
  final Aula? registro;
}

/// Linhas da lista da agenda: o cabeçalho de cada dia, seguido das aulas dele.
sealed class LinhaAgenda {
  const LinhaAgenda();
}

class LinhaDia extends LinhaAgenda {
  const LinhaDia(this.data);
  final DateTime data;
}

class LinhaAula extends LinhaAgenda {
  const LinhaAula(this.aula);
  final AulaAgendada aula;
}

/// Monta as aulas do acadêmico a partir das turmas dele (F2 Início e F3 Agenda).
/// Não guarda estado: as telas pedem de novo ao voltar, para mostrar o que acabou de ser registrado.
class AgendaViewModel {
  List<AulaAgendada> aulasDoDia(int academicoId, DateTime data) {
    final turmas = Repositorio.turmasDoAcademico(academicoId).where((t) => t.diaSemana == data.weekday).toList()
      ..sort((a, b) => a.horaInicio.compareTo(b.horaInicio));
    return [
      for (final t in turmas)
        AulaAgendada(t, Repositorio.escola(t.escolaId)!, data, Repositorio.aulaDaTurmaNaData(t.id, data)),
    ];
  }

  /// A semana de [hoje], de segunda a domingo. Dias sem aula não aparecem.
  List<LinhaAgenda> semana(int academicoId, DateTime hoje) => [
        for (var i = 0; i < 7; i++)
          ...switch (aulasDoDia(academicoId, hoje.segunda.maisDias(i))) {
            [] => const <LinhaAgenda>[],
            final aulas => [LinhaDia(hoje.segunda.maisDias(i)), ...aulas.map(LinhaAula.new)],
          },
      ];
}
