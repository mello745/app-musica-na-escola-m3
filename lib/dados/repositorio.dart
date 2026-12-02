import 'dart:math';

import 'dados_exemplo.dart';
import 'datas.dart';
import 'modelos.dart';

/// A única classe que conhece os dados. Tudo é estático (uma cópia só enquanto o app está aberto),
/// para que todas as telas vejam o que as outras salvaram.
/// shortcut: dados só em memória, somem ao fechar o app; trocar o conteúdo desta classe por um banco (sqflite) se um dia precisar.
abstract final class Repositorio {
  static final _dados = DadosExemplo(hoje());
  static final _usuarios = [..._dados.usuarios];
  static final _escolas = [..._dados.escolas];
  static final _turmas = [..._dados.turmas];
  static final _alunos = _dados.alunos;
  static final _instrumentos = _dados.instrumentos;
  static final _aulas = _dados.aulas;
  static final _presencas = _dados.presencas;

  // Usuários
  static List<Usuario> academicos() => _usuarios.where((u) => u.perfil == Perfil.academico && u.ativo).toList();
  static List<Usuario> todosAcademicos() => _usuarios.where((u) => u.perfil == Perfil.academico).toList();
  static Usuario coordenador() => _usuarios.firstWhere((u) => u.perfil == Perfil.coordenador);
  static Usuario? usuario(int id) => _achar(_usuarios, (u) => u.id == id);

  // Escolas e turmas
  static List<Escola> escolas() => [..._escolas];
  static Escola? escola(int id) => _achar(_escolas, (e) => e.id == id);
  static List<Turma> turmas() => [..._turmas];
  static Turma? turma(int id) => _achar(_turmas, (t) => t.id == id);

  /// RN2: o acadêmico só vê as turmas em que está.
  static List<Turma> turmasDoAcademico(int academicoId) =>
      _turmas.where((t) => t.academicoId == academicoId && t.ativa).toList();

  // Alunos (RN8: desativados saem da chamada, mas continuam no histórico pelas presenças)
  static List<Aluno> alunosDaTurma(int turmaId) => _alunos.where((a) => a.turmaId == turmaId && a.ativo).toList();
  static Aluno? aluno(int id) => _achar(_alunos, (a) => a.id == id);
  static List<Aluno> todosAlunosDaTurma(int turmaId) => _alunos.where((a) => a.turmaId == turmaId).toList();

  // Cadastros (F7). Id 0 cria; outro id substitui. Nada é apagado: desativar é salvar com ativo = false (RN8).
  static Usuario salvarUsuario(Usuario u) => _salvar(_usuarios, u, (u) => u.id, (u, id) => u.comId(id));
  static Escola salvarEscola(Escola e) => _salvar(_escolas, e, (e) => e.id, (e, id) => e.comId(id));
  static Turma salvarTurma(Turma t) => _salvar(_turmas, t, (t) => t.id, (t, id) => t.comId(id));
  static Aluno salvarAluno(Aluno a) => _salvar(_alunos, a, (a) => a.id, (a, id) => a.copiar(id: id));
  static Instrumento salvarInstrumento(Instrumento i) =>
      _salvar(_instrumentos, i, (i) => i.id, (i, id) => i.copiar(id: id));

  // Instrumentos (F9)
  static List<Instrumento> instrumentos() => [..._instrumentos];
  static Instrumento? instrumento(int id) => _achar(_instrumentos, (i) => i.id == id);

  // Aulas e presenças
  static List<Aula> aulasDaTurma(int turmaId) =>
      _aulas.where((a) => a.turmaId == turmaId).toList()..sort((a, b) => b.data.compareTo(a.data));

  static Aula? aulaDaTurmaNaData(int turmaId, DateTime data) =>
      _achar(_aulas, (a) => a.turmaId == turmaId && a.data == soDia(data));

  static List<Aula> aulasNoPeriodo(DateTime inicio, DateTime fim) =>
      _aulas.where((a) => !a.data.isBefore(inicio) && !a.data.isAfter(fim)).toList();

  static List<Presenca> presencasDaAula(int aulaId) => _presencas.where((p) => p.aulaId == aulaId).toList();

  /// Cria (id 0) ou substitui uma aula e grava as presenças dela.
  /// As regras RN3 a RN5 ficam no AulaViewModel, antes de chamar este método.
  static Aula salvarAula(Aula aula, List<Presenca> presencasDaAula) {
    final salva = aula.id == 0 ? aula.comId(_maiorId(_aulas, (a) => a.id) + 1) : aula;
    _aulas
      ..removeWhere((a) => a.id == salva.id)
      ..add(salva);

    _presencas.removeWhere((p) => p.aulaId == salva.id);
    var proximoId = _maiorId(_presencas, (p) => p.id) + 1;
    for (final p in presencasDaAula) {
      _presencas.add(Presenca(proximoId++, salva.id, p.alunoId, p.presente));
    }
    return salva;
  }

  static T? _achar<T>(List<T> lista, bool Function(T) teste) {
    for (final item in lista) {
      if (teste(item)) return item;
    }
    return null;
  }

  static int _maiorId<T>(List<T> lista, int Function(T) id) => lista.fold(0, (maior, item) => max(maior, id(item)));

  static T _salvar<T>(List<T> lista, T item, int Function(T) id, T Function(T, int) comId) {
    final salvo = id(item) == 0 ? comId(item, _maiorId(lista, id) + 1) : item;
    final posicao = lista.indexWhere((e) => id(e) == id(salvo));
    if (posicao >= 0) {
      lista[posicao] = salvo;
    } else {
      lista.add(salvo);
    }
    return salvo;
  }
}
