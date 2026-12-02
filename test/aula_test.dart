import 'package:flutter_test/flutter_test.dart';
import 'package:musica_nas_escolas/dados/datas.dart';
import 'package:musica_nas_escolas/dados/modelos.dart';
import 'package:musica_nas_escolas/dados/repositorio.dart';
import 'package:musica_nas_escolas/logica/aula.dart';
import 'package:musica_nas_escolas/textos.dart';

// Regras RN2 a RN5. O Repositorio é compartilhado entre os testes, então cada teste que salva usa uma turma própria.
void main() {
  final dia = hoje();
  final bruno = Repositorio.usuario(3)!; // turmas 2 e 10
  final diego = Repositorio.usuario(5)!; // turma 4
  final coordenador = Repositorio.coordenador();

  test('RN3: não deixa fazer chamada de data futura', () {
    final vm = AulaViewModel(2, dia.maisDias(1));
    expect(vm.bloqueio(bruno, dia), Textos.bloqueioDataFutura);
    expect(vm.bloqueio(coordenador, dia), Textos.bloqueioDataFutura);
    expect(vm.salvar(bruno, 'Conteúdo', '', '', dia), isA<Erro>());
    expect(Repositorio.aulaDaTurmaNaData(2, dia.maisDias(1)), isNull);
  });

  test('RN2: acadêmico não edita turma de outro', () {
    expect(AulaViewModel(2, dia).bloqueio(diego, dia), Textos.bloqueioOutraTurma);
  });

  test('RN4: realizada exige conteúdo', () {
    final vm = AulaViewModel(10, dia);
    expect(vm.salvar(bruno, '   ', '', '', dia), const Erro(Campo.conteudo, Textos.erroConteudo));
    expect(Repositorio.aulaDaTurmaNaData(10, dia), isNull);
  });

  test('salva chamada com todos presentes menos os desmarcados', () {
    final vm = AulaViewModel(2, dia);
    final faltou1 = vm.alunos[0];
    final faltou2 = vm.alunos[1];
    vm.alternarPresenca(faltou1.id, false);
    vm.alternarPresenca(faltou2.id, false);
    expect(vm.presentes, vm.alunos.length - 2);

    expect(vm.salvar(bruno, ' Escalas ', '', '', dia), const Salvo());
    final salva = Repositorio.aulaDaTurmaNaData(2, dia)!;
    expect(salva.status, StatusAula.realizada);
    expect(salva.conteudo, 'Escalas');
    final presencas = Repositorio.presencasDaAula(salva.id);
    expect(presencas.length, vm.alunos.length);
    expect(presencas.where((p) => !p.presente).map((p) => p.alunoId).toSet(), {faltou1.id, faltou2.id});

    // Reabrir a aula traz as marcações salvas.
    expect(AulaViewModel(2, dia).ausentes, {faltou1.id, faltou2.id});
  });

  test('não realizada exige motivo e fica sem chamada', () {
    final vm = AulaViewModel(4, dia)..realizada = false;
    expect(vm.salvar(diego, '', '', '', dia), const Erro(Campo.motivo, Textos.erroMotivo));
    expect(vm.salvar(diego, '', '', 'Feriado', dia), const Salvo());
    final salva = Repositorio.aulaDaTurmaNaData(4, dia)!;
    expect(salva.status, StatusAula.naoRealizada);
    expect(Repositorio.presencasDaAula(salva.id), isEmpty);
  });

  test('RN5: acadêmico edita até 7 dias depois, depois só o coordenador', () {
    final turma = Repositorio.turma(10)!;
    final ultima = dia.anterior(turma.diaSemana); // 1 a 7 dias atrás
    final anterior = ultima.maisDias(-7); // 8 a 14 dias atrás
    expect(AulaViewModel(10, ultima).bloqueio(bruno, dia), isNull);
    expect(AulaViewModel(10, anterior).bloqueio(bruno, dia), Textos.bloqueioPrazo);
    expect(AulaViewModel(10, anterior).bloqueio(coordenador, dia), isNull);
  });

  test('chamada em ordem alfabética mesmo com aluno cadastrado depois', () {
    Repositorio.salvarAluno(const Aluno(0, 'Aaron Abreu', 7));
    final nomes = AulaViewModel(7, dia).alunos.map((a) => a.nome).toList();
    expect(nomes.first, 'Aaron Abreu');
    expect(nomes, [...nomes]..sort());
  });

  test('turma sem alunos só salva como não realizada', () {
    final felipe = Repositorio.usuario(7)!;
    final vazia = Repositorio.salvarTurma(
        Turma(0, 1, Modalidade.coral, Etapa.infantil, dia.weekday, const Hora(7, 0), const Hora(8, 0), felipe.id));
    final vm = AulaViewModel(vazia.id, dia);
    expect(vm.alunos, isEmpty);
    expect(vm.salvar(felipe, 'Conteúdo', '', '', dia), const Erro(Campo.geral, Textos.erroTurmaSemAlunos));
    vm.realizada = false;
    expect(vm.salvar(felipe, '', '', 'Turma ainda sem alunos', dia), const Salvo());
  });
}
