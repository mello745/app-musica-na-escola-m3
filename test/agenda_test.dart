import 'package:flutter_test/flutter_test.dart';
import 'package:musica_nas_escolas/dados/datas.dart';
import 'package:musica_nas_escolas/dados/modelos.dart';
import 'package:musica_nas_escolas/logica/agenda.dart';

// O Repositorio gera as aulas de exemplo a partir de hoje, então os testes usam datas relativas a hoje.
void main() {
  final agenda = AgendaViewModel();
  final dia = hoje();
  const ana = 2; // turmas 1 (segunda, 08:00) e 9 (terça, 08:00)

  test('semana agrupa por dia só com as turmas do acadêmico', () {
    final linhas = agenda.semana(ana, dia);
    expect(linhas.whereType<LinhaDia>().map((l) => l.data), [dia.segunda, dia.segunda.maisDias(1)]);
    expect(linhas.whereType<LinhaAula>().map((l) => l.aula.turma.id), [1, 9]);
    expect(linhas.first, isA<LinhaDia>());
  });

  test('aula passada vem com o registro', () {
    final aula = agenda.aulasDoDia(ana, dia.anterior(DateTime.monday)).single;
    expect(aula.registro?.status, StatusAula.realizada);
  });

  test('dia sem turma fica vazio', () {
    expect(agenda.aulasDoDia(ana, dia.proximo(DateTime.saturday)), isEmpty);
  });

  test('aulas do dia ordenadas por horário', () {
    // Bruno (3) tem quarta 09:30 e quinta 08:00; confere a ordem na semana.
    final aulas = agenda.semana(3, dia).whereType<LinhaAula>().map((l) => l.aula).toList();
    final ordenadas = [...aulas]..sort((a, b) =>
        a.data != b.data ? a.data.compareTo(b.data) : a.turma.horaInicio.compareTo(b.turma.horaInicio));
    expect(aulas, ordenadas);
  });
}
