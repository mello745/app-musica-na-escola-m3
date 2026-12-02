import 'package:flutter_test/flutter_test.dart';
import 'package:musica_nas_escolas/dados/dados_exemplo.dart';
import 'package:musica_nas_escolas/dados/datas.dart';
import 'package:musica_nas_escolas/dados/modelos.dart';
import 'package:musica_nas_escolas/dados/repositorio.dart';

void main() {
  final dia = DateTime(2026, 11, 30); // segunda-feira
  final dados = DadosExemplo(dia);

  test('cenário tem os números do planejamento', () {
    expect(dados.usuarios.where((u) => u.perfil == Perfil.coordenador).length, 1);
    expect(dados.usuarios.where((u) => u.perfil == Perfil.academico).length, 8);
    expect(dados.escolas.where((e) => e.rede == Rede.municipal).length, 3);
    expect(dados.escolas.where((e) => e.rede == Rede.estadual).length, 2);
    expect(dados.turmas.length, 10);
    expect(dados.turmas.map((t) => t.modalidade).toSet(), Modalidade.values.toSet());
    expect(dados.turmas.map((t) => t.etapa).toSet(), Etapa.values.toSet());
    for (final t in dados.turmas) {
      expect(dados.alunos.where((a) => a.turmaId == t.id).length, inInclusiveRange(22, 28));
    }
    // Todo acadêmico tem pelo menos uma turma
    expect(dados.turmas.map((t) => t.academicoId).toSet(),
        dados.usuarios.where((u) => u.perfil == Perfil.academico).map((u) => u.id).toSet());
  });

  test('ids são únicos e referências existem', () {
    expect(dados.alunos.map((a) => a.id).toSet().length, dados.alunos.length);
    expect(dados.aulas.map((a) => a.id).toSet().length, dados.aulas.length);
    final turmaIds = dados.turmas.map((t) => t.id).toSet();
    expect(dados.turmas.every((t) => dados.escolas.any((e) => e.id == t.escolaId)), isTrue);
    expect(dados.alunos.every((a) => turmaIds.contains(a.turmaId)), isTrue);
    expect(dados.presencas.every((p) => dados.aulas.any((a) => a.id == p.aulaId)), isTrue);
  });

  test('aulas de exemplo são passadas e coerentes', () {
    expect(dados.aulas.length, 30); // 3 semanas x 10 turmas
    expect(dados.aulas.every((a) => a.data.isBefore(dia)), isTrue); // a aula de hoje fica para a demonstração
    expect(dados.aulas.any((a) => a.status == StatusAula.naoRealizada), isTrue);
    for (final aula in dados.aulas) {
      final temChamada = dados.presencas.any((p) => p.aulaId == aula.id);
      if (aula.status == StatusAula.realizada) {
        expect(aula.conteudo.isNotEmpty && temChamada, isTrue); // RN4
      } else {
        expect(aula.motivo.isNotEmpty && !temChamada, isTrue);
      }
    }
  });

  test('duração da turma', () {
    expect(dados.turmas.firstWhere((t) => t.id == 3).duracao, const Duration(minutes: 90));
  });

  test('salvar aula nova e editar substitui as presenças', () {
    final turma = Repositorio.turmasDoAcademico(2).first;
    final alunos = Repositorio.alunosDaTurma(turma.id);
    final nova = Aula(0, turma.id, 2, hoje(), StatusAula.realizada, conteudo: 'Teste');

    final salva = Repositorio.salvarAula(nova, [for (final a in alunos) Presenca(0, 0, a.id, true)]);
    expect(salva.id, greaterThan(0));
    expect(Repositorio.presencasDaAula(salva.id).where((p) => p.presente).length, alunos.length);

    Repositorio.salvarAula(salva, [for (final a in alunos) Presenca(0, 0, a.id, false)]);
    expect(Repositorio.aulasDaTurma(turma.id).where((a) => a.id == salva.id).length, 1);
    expect(Repositorio.presencasDaAula(salva.id).length, alunos.length);
    expect(Repositorio.presencasDaAula(salva.id).any((p) => p.presente), isFalse);
  });

  test('datas: dia anterior, próximo e leitura', () {
    expect(dia.anterior(DateTime.monday), DateTime(2026, 11, 23)); // nunca o próprio dia
    expect(dia.proximo(DateTime.saturday), DateTime(2026, 12, 5));
    expect(DateTime(2026, 12, 3).segunda, dia);
    expect(lerData('31/02/2026'), isNull);
    expect(lerData('05/12/2026'), DateTime(2026, 12, 5));
    expect(Hora.ler('25:00'), isNull);
    expect(Hora.ler('8:05'), const Hora(8, 5));
  });
}
