import 'package:flutter_test/flutter_test.dart';
import 'package:musica_nas_escolas/dados/dados_exemplo.dart';
import 'package:musica_nas_escolas/dados/datas.dart';
import 'package:musica_nas_escolas/dados/modelos.dart';
import 'package:musica_nas_escolas/dados/repositorio.dart';
import 'package:musica_nas_escolas/logica/cadastros.dart';
import 'package:musica_nas_escolas/logica/painel.dart';
import 'package:musica_nas_escolas/logica/relatorio.dart';
import 'package:musica_nas_escolas/textos.dart';

// F9 e Painel. Os testes criam a própria escola e turma, para não depender dos dados de exemplo.
void main() {
  final cadastros = CadastrosViewModel();
  final painel = PainelViewModel();
  final dia = DateTime(2026, 12, 1);

  Turma novaTurma() {
    final escola = Repositorio.salvarEscola(const Escola(0, 'Escola de Teste', Rede.municipal, '', ''));
    return Repositorio.salvarTurma(Turma(0, escola.id, Modalidade.instrumento, Etapa.fundamental, DateTime.monday,
        const Hora(8, 0), const Hora(9, 0), Repositorio.academicos().first.id));
  }

  test('instrumento valida campos e empréstimo', () {
    String? salvar({String patrimonio = 'T-1', int? local = 0, EstadoInstrumento? estado = EstadoInstrumento.bom,
            int? responsavel = 0, String saida = '', String devolucao = ''}) =>
        cadastros
            .salvarInstrumento(0, 'Violão', patrimonio, local, estado, responsavel, saida, devolucao, true, dia)
            ?.mensagem;

    expect(salvar(patrimonio: 'mne-001'), Textos.erroPatrimonioRepetido); // já existe nos dados de exemplo
    expect(salvar(local: null), Textos.erroSelecione);
    expect(salvar(estado: null), Textos.erroSelecione);
    expect(salvar(responsavel: 3), Textos.erroData);
    expect(salvar(responsavel: 3, saida: '02/12/2026', devolucao: '10/12/2026'), Textos.erroDataFutura);
    expect(salvar(responsavel: 3, saida: '20/11/2026', devolucao: '19/11/2026'), Textos.erroDevolucao);
    expect(salvar(responsavel: 3, saida: '20/11/2026', devolucao: '30/11/2026'), isNull);

    final salvo = Repositorio.instrumentos().singleWhere((i) => i.patrimonio == 'T-1');
    expect(salvo.escolaId, isNull); // 0 = sede
    expect(salvo.atrasado(dia), isTrue);
    expect(painel.atrasados(dia), contains(salvo));
    expect(painel.atrasados(DateTime(2026, 11, 30)).any((i) => i.id == salvo.id), isFalse); // devolução hoje ainda não é atraso
  });

  test('falta por turma conta só os bons e ativos', () {
    final turma = novaTurma();
    for (var i = 0; i < 3; i++) {
      Repositorio.salvarAluno(Aluno(0, 'Aluno $i', turma.id));
    }
    void instrumento(EstadoInstrumento estado, {bool ativo = true}) => Repositorio.salvarInstrumento(
        Instrumento(0, 'Flauta', 'F-${Repositorio.instrumentos().length}', turma.escolaId, estado, ativo: ativo));
    instrumento(EstadoInstrumento.bom);
    instrumento(EstadoInstrumento.bom);
    instrumento(EstadoInstrumento.reparo);
    instrumento(EstadoInstrumento.bom, ativo: false);

    final falta = RelatorioViewModel().gerar(dia, dia, turma.escolaId).faltas.single;
    expect(falta.alunos, 3);
    expect(falta.instrumentos, 2);
    expect(falta.falta, 1);
  });

  test('painel acha quem faltou às três últimas aulas', () {
    final turma = novaTurma();
    final sempreFalta = Repositorio.salvarAluno(Aluno(0, 'Sempre Falta', turma.id));
    final veioUmaVez = Repositorio.salvarAluno(Aluno(0, 'Veio Uma Vez', turma.id));
    void aula(int d, bool veio) => Repositorio.salvarAula(
          Aula(0, turma.id, turma.academicoId, DateTime(2001, 1, d), StatusAula.realizada, conteudo: 'Conteúdo'),
          [Presenca(0, 0, sempreFalta.id, false), Presenca(0, 0, veioUmaVez.id, veio)],
        );
    aula(1, false);
    aula(8, false);
    expect(painel.faltosos().where((f) => f.turma.id == turma.id), isEmpty); // só 2 aulas: ainda não conta
    aula(15, true);
    expect(painel.faltosos().where((f) => f.turma.id == turma.id).map((f) => f.aluno), [sempreFalta]);
  });

  test('resumo da semana conta registros e pendentes', () {
    final quarta = DateTime(2002, 1, 9);
    final antes = painel.resumo(quarta);
    expect(antes.segunda, DateTime(2002, 1, 7));
    final turma = Repositorio.turmas().firstWhere((t) => t.ativa && t.diaSemana == DateTime.monday);
    Repositorio.salvarAula(
        Aula(0, turma.id, turma.academicoId, antes.segunda, StatusAula.naoRealizada, motivo: 'Feriado'), const []);
    final depois = painel.resumo(quarta);
    expect(depois.naoRealizadas, antes.naoRealizadas + 1);
    expect(depois.semRegistro, antes.semRegistro - 1);
  });

  test('dados de exemplo têm um empréstimo atrasado', () {
    final dados = DadosExemplo(dia);
    expect(dados.instrumentos.where((i) => i.atrasado(dia)).length, 1);
    expect(dados.instrumentos.map((i) => i.patrimonio).toSet().length, dados.instrumentos.length);
  });

  test('instrumentos emprestados e atrasados vêm primeiro na lista', () {
    final lista = cadastros.instrumentos(hoje());
    expect(lista.first.atrasado(hoje()), isTrue);
  });
}
