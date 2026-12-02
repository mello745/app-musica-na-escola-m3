import 'package:flutter_test/flutter_test.dart';
import 'package:musica_nas_escolas/dados/datas.dart';
import 'package:musica_nas_escolas/dados/modelos.dart';
import 'package:musica_nas_escolas/dados/repositorio.dart';
import 'package:musica_nas_escolas/logica/cadastros.dart';
import 'package:musica_nas_escolas/textos.dart';

// F7 e RN8. Cada teste cria os próprios registros para não mexer nos dados usados pelos outros testes.
void main() {
  final vm = CadastrosViewModel();

  test('escola exige nome e rede', () {
    final antes = Repositorio.escolas().length;
    expect(vm.salvarEscola(0, ' ', Rede.municipal, '', '', true), const ErroCampo('nome', Textos.erroObrigatorio));
    expect(vm.salvarEscola(0, 'Escola Nova', null, '', '', true), const ErroCampo('rede', Textos.erroSelecione));
    expect(vm.salvarEscola(0, ' Escola Nova ', Rede.estadual, 'Rua A, 1', '', true), isNull);
    expect(Repositorio.escolas().length, antes + 1);
    expect(Repositorio.escolas().any((e) => e.nome == 'Escola Nova'), isTrue);
  });

  test('acadêmico valida e-mail e período, e desativar não apaga', () {
    expect(vm.salvarAcademico(0, 'Iris', 'iris@', '3', true)?.campo, 'email');
    expect(vm.salvarAcademico(0, 'Iris', 'iris@exemplo.edu.br', '11', true)?.campo, 'periodo');
    expect(vm.salvarAcademico(0, 'Iris', 'iris@exemplo.edu.br', '3', true), isNull);
    final iris = Repositorio.todosAcademicos().singleWhere((u) => u.nome == 'Iris');
    expect(Repositorio.academicos().any((u) => u.id == iris.id), isTrue);

    expect(vm.salvarAcademico(iris.id, 'Iris', iris.email, '3', false), isNull);
    expect(Repositorio.academicos().any((u) => u.id == iris.id), isFalse); // some da escolha de perfil
    expect(Repositorio.todosAcademicos().singleWhere((u) => u.id == iris.id).ativo, isFalse); // mas continua cadastrada
  });

  test('turma valida horário e editar não duplica', () {
    vm.salvarAcademico(0, 'Joel', 'joel@exemplo.edu.br', '2', true);
    final joel = Repositorio.todosAcademicos().singleWhere((u) => u.nome == 'Joel').id;
    ErroCampo? salvar(int id, String inicio, String fim) =>
        vm.salvarTurma(id, 1, Modalidade.coral, Etapa.medio, DateTime.friday, inicio, fim, joel, true);

    expect(salvar(0, '', '10:00'), const ErroCampo('inicio', Textos.erroHorario));
    expect(salvar(0, '10:00', '09:00'), const ErroCampo('fim', Textos.erroHorarioOrdem));
    expect(
        vm.salvarTurma(0, 1, Modalidade.coral, Etapa.medio, DateTime.friday, '09:00', '10:00', null, true)?.campo,
        'academico');

    expect(salvar(0, '09:00', '10:00'), isNull);
    final turma = Repositorio.turmasDoAcademico(joel).single;
    expect(turma.horaFim, const Hora(10, 0));

    expect(salvar(turma.id, '09:00', '10:30'), isNull);
    expect(Repositorio.turmasDoAcademico(joel).single.horaFim, const Hora(10, 30));
  });

  test('aluno desativado sai da chamada mas não é apagado', () {
    expect(vm.adicionarAluno(6, '  ')?.campo, 'nome');
    expect(vm.adicionarAluno(6, 'Zeca Teste'), isNull);
    final zeca = Repositorio.alunosDaTurma(6).singleWhere((a) => a.nome == 'Zeca Teste');

    vm.alterarAtivoAluno(zeca, false);
    expect(Repositorio.alunosDaTurma(6).any((a) => a.id == zeca.id), isFalse);
    expect(Repositorio.todosAlunosDaTurma(6).any((a) => a.id == zeca.id), isTrue);
  });
}
