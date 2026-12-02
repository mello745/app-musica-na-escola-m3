import 'package:flutter_test/flutter_test.dart';
import 'package:musica_nas_escolas/dados/modelos.dart';
import 'package:musica_nas_escolas/dados/repositorio.dart';
import 'package:musica_nas_escolas/logica/relatorio.dart';

// F8 e RN6. Usa janeiro de 2000, onde os dados de exemplo não têm aulas, para os totais serem conhecidos.
void main() {
  final vm = RelatorioViewModel();
  final inicio = DateTime(2000, 1, 1);
  final fim = DateTime(2000, 1, 31);

  void registrar(Turma turma, int dia, List<bool>? presentes) {
    final alunos = Repositorio.alunosDaTurma(turma.id);
    Repositorio.salvarAula(
      Aula(0, turma.id, turma.academicoId, DateTime(2000, 1, dia),
          presentes == null ? StatusAula.naoRealizada : StatusAula.realizada,
          conteudo: 'Conteúdo'),
      [for (var i = 0; i < (presentes?.length ?? 0); i++) Presenca(0, 0, alunos[i].id, presentes![i])],
    );
  }

  test('totais batem com as aulas do período e o filtro de escola', () {
    final t1 = Repositorio.turma(1)!;
    final t2 = Repositorio.turmas().firstWhere((t) => t.escolaId != t1.escolaId && t.academicoId != t1.academicoId);
    registrar(t1, 3, [true, true, true, false]);
    registrar(t1, 10, null);
    registrar(t2, 4, [true, true]);
    registrar(t1, 1, [true]); // 01/01 entra (limite do período); 01/02 abaixo fica fora
    Repositorio.salvarAula(
        Aula(0, t1.id, t1.academicoId, DateTime(2000, 2, 1), StatusAula.realizada, conteudo: 'Fora'), const []);

    final r = vm.gerar(inicio, fim, null);
    expect(r.realizadas, 3);
    expect(r.naoRealizadas, 1);
    expect(r.alunosAtendidos, 5); // 3 presentes em t1 (o do dia 01 é o mesmo aluno) + 2 em t2

    // RN6: só as realizadas contam horas.
    expect(r.horas.singleWhere((h) => h.academico.id == t1.academicoId).horas, t1.duracao * 2);
    expect(r.horasTotal, t1.duracao * 2 + t2.duracao);

    final freqT1 = r.frequencias.singleWhere((f) => f.turma.id == t1.id);
    expect(freqT1.aulas, 2);
    expect(freqT1.percentual, 80); // 4 presentes em 5 chamados
    expect(r.frequencias.singleWhere((f) => f.turma.id == t2.id).percentual, 100);

    final soT1 = vm.gerar(inicio, fim, t1.escolaId);
    expect(soT1.realizadas, 2);
    expect(soT1.naoRealizadas, 1);
    expect(soT1.frequencias.any((f) => f.turma.id == t2.id), isFalse);
  });

  test('período sem aulas diz isso no texto', () {
    final r = vm.gerar(DateTime(1999, 1, 1), DateTime(1999, 1, 31), null);
    expect(r.vazio, isTrue);
    expect(r.texto, contains('Período: 01/01/1999 a 31/01/1999'));
    expect(r.texto, contains('Escola: Todas as escolas'));
    expect(r.texto, contains('Nenhuma aula registrada no período.'));
  });

  test('horas formatadas', () {
    expect(emHoras(const Duration(minutes: 270)), '4h30');
    expect(emHoras(const Duration(hours: 6)), '6h');
    expect(emHoras(const Duration(minutes: 45)), '0h45');
  });
}
