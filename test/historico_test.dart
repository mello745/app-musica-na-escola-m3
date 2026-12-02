import 'package:flutter_test/flutter_test.dart';
import 'package:musica_nas_escolas/dados/modelos.dart';
import 'package:musica_nas_escolas/logica/turmas.dart';

void main() {
  final vm = TurmasViewModel();

  test('turmas só do acadêmico, na ordem da semana', () {
    expect(vm.turmasDoAcademico(2).map((r) => r.turma.id), [1, 9]); // Ana: segunda e terça
    expect(vm.turmasDoAcademico(2).every((r) => r.alunos >= 22 && r.alunos <= 28), isTrue);
  });

  test('histórico da mais recente para a mais antiga, com presença', () {
    // Turma 8 não é usada pelos testes que salvam aulas: só os 3 registros de exemplo.
    final itens = vm.historico(8);
    expect(itens.length, 3);
    expect(itens.map((i) => i.aula.data), [...itens.map((i) => i.aula.data)]..sort((a, b) => b.compareTo(a)));

    final naoRealizada = itens.last; // a mais antiga é a "não realizada" do exemplo
    expect(naoRealizada.aula.status, StatusAula.naoRealizada);
    expect(naoRealizada.total, 0);

    for (final i in itens.where((i) => i.aula.status == StatusAula.realizada)) {
      expect(i.total > 0 && i.presentes >= 0 && i.presentes <= i.total, isTrue);
    }
  });
}
