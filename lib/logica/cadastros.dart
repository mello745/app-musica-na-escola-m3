import '../dados/datas.dart';
import '../dados/modelos.dart';
import '../dados/repositorio.dart';
import '../textos.dart';

enum TipoCadastro {
  escolas('Escolas'),
  turmas('Turmas e alunos'),
  academicos('Acadêmicos'),
  instrumentos('Instrumentos');

  const TipoCadastro(this.titulo);
  final String titulo;
}

/// Erro de validação num campo do formulário. [campo] é o nome do campo, usado pela tela para achar a caixa.
class ErroCampo {
  const ErroCampo(this.campo, this.mensagem);

  final String campo;
  final String mensagem;

  @override
  bool operator ==(Object other) => other is ErroCampo && other.campo == campo && other.mensagem == mensagem;

  @override
  int get hashCode => Object.hash(campo, mensagem);

  @override
  String toString() => 'ErroCampo($campo, $mensagem)';
}

/// Ordena por várias chaves, na ordem dada (como o compareBy do Kotlin).
int Function(T, T) porChaves<T>(List<Comparable Function(T)> chaves) => (a, b) {
      for (final chave in chaves) {
        final c = chave(a).compareTo(chave(b));
        if (c != 0) return c;
      }
      return 0;
    };

int _bit(bool b) => b ? 1 : 0;

/// F7 Cadastros (somente coordenador, RN7). Valida e salva; nada é apagado (RN8).
class CadastrosViewModel {
  // Verificação simples de formato; não confirma se o e-mail existe.
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  List<Escola> escolas() =>
      Repositorio.escolas()..sort(porChaves([(e) => _bit(!e.ativa), (e) => e.nome]));
  List<Usuario> academicos() =>
      Repositorio.todosAcademicos()..sort(porChaves([(u) => _bit(!u.ativo), (u) => u.nome]));
  List<Turma> turmas() =>
      Repositorio.turmas()..sort(porChaves([(t) => _bit(!t.ativa), (t) => t.diaSemana, (t) => t.horaInicio]));

  /// Emprestados primeiro (atrasados no topo), para o Painel levar direto a eles; inativos no fim.
  List<Instrumento> instrumentos([DateTime? hojeEm]) {
    final dia = hojeEm ?? hoje();
    return Repositorio.instrumentos()
      ..sort(porChaves([
        (i) => _bit(!i.ativo),
        (i) => _bit(!i.atrasado(dia)),
        (i) => _bit(i.responsavelId == null),
        (i) => i.tipo,
        (i) => i.patrimonio,
      ]));
  }

  List<Aluno> alunos(int turmaId) => Repositorio.todosAlunosDaTurma(turmaId)..sort((a, b) => a.nome.compareTo(b.nome));

  ErroCampo? salvarEscola(int id, String nome, Rede? rede, String endereco, String contato, bool ativa) {
    if (nome.trim().isEmpty) return const ErroCampo('nome', Textos.erroObrigatorio);
    if (rede == null) return const ErroCampo('rede', Textos.erroSelecione);
    Repositorio.salvarEscola(Escola(id, nome.trim(), rede, endereco.trim(), contato.trim(), ativa: ativa));
    return null;
  }

  ErroCampo? salvarAcademico(int id, String nome, String email, String periodo, bool ativo) {
    if (nome.trim().isEmpty) return const ErroCampo('nome', Textos.erroObrigatorio);
    if (!_email.hasMatch(email.trim())) return const ErroCampo('email', Textos.erroEmail);
    final numero = int.tryParse(periodo.trim());
    if (numero == null || numero < 1 || numero > 10) return const ErroCampo('periodo', Textos.erroPeriodo);
    Repositorio.salvarUsuario(
        Usuario(id, nome.trim(), email.trim(), Perfil.academico, periodo: numero, ativo: ativo));
    return null;
  }

  ErroCampo? salvarTurma(int id, int? escolaId, Modalidade? modalidade, Etapa? etapa, int? dia, String inicio,
      String fim, int? academicoId, bool ativa) {
    if (escolaId == null) return const ErroCampo('escola', Textos.erroSelecione);
    if (modalidade == null) return const ErroCampo('modalidade', Textos.erroSelecione);
    if (etapa == null) return const ErroCampo('etapa', Textos.erroSelecione);
    if (dia == null) return const ErroCampo('dia', Textos.erroSelecione);
    final horaInicio = Hora.ler(inicio);
    if (horaInicio == null) return const ErroCampo('inicio', Textos.erroHorario);
    final horaFim = Hora.ler(fim);
    if (horaFim == null) return const ErroCampo('fim', Textos.erroHorario);
    if (!horaFim.depoisDe(horaInicio)) return const ErroCampo('fim', Textos.erroHorarioOrdem);
    if (academicoId == null) return const ErroCampo('academico', Textos.erroSelecione);
    Repositorio.salvarTurma(
        Turma(id, escolaId, modalidade, etapa, dia, horaInicio, horaFim, academicoId, ativa: ativa));
    return null;
  }

  /// F9. [localId] 0 = sede do projeto; [responsavelId] 0 ou null = ninguém (o instrumento está no local).
  /// Com alguém, saída (não futura) e devolução prevista (não antes da saída) são obrigatórias.
  ErroCampo? salvarInstrumento(int id, String tipo, String patrimonio, int? localId, EstadoInstrumento? estado,
      int? responsavelId, String saida, String devolucao, bool ativo, [DateTime? hojeEm]) {
    final dia = hojeEm ?? hoje();
    if (tipo.trim().isEmpty) return const ErroCampo('tipo', Textos.erroObrigatorio);
    if (patrimonio.trim().isEmpty) return const ErroCampo('patrimonio', Textos.erroObrigatorio);
    final numero = patrimonio.trim().toLowerCase();
    if (Repositorio.instrumentos().any((i) => i.id != id && i.patrimonio.toLowerCase() == numero)) {
      return const ErroCampo('patrimonio', Textos.erroPatrimonioRepetido);
    }
    if (localId == null) return const ErroCampo('local', Textos.erroSelecione);
    if (estado == null) return const ErroCampo('estado', Textos.erroSelecione);
    final responsavel = responsavelId == 0 ? null : responsavelId;
    DateTime? dataSaida;
    DateTime? dataDevolucao;
    if (responsavel != null) {
      dataSaida = lerData(saida);
      if (dataSaida == null) return const ErroCampo('saida', Textos.erroData);
      if (dataSaida.isAfter(dia)) return const ErroCampo('saida', Textos.erroDataFutura);
      dataDevolucao = lerData(devolucao);
      if (dataDevolucao == null) return const ErroCampo('devolucao', Textos.erroData);
      if (dataDevolucao.isBefore(dataSaida)) return const ErroCampo('devolucao', Textos.erroDevolucao);
    }
    Repositorio.salvarInstrumento(Instrumento(id, tipo.trim(), patrimonio.trim(), localId == 0 ? null : localId, estado,
        responsavelId: responsavel, saida: dataSaida, devolucao: dataDevolucao, ativo: ativo));
    return null;
  }

  ErroCampo? adicionarAluno(int turmaId, String nome) {
    if (nome.trim().isEmpty) return const ErroCampo('nome', Textos.erroObrigatorio);
    Repositorio.salvarAluno(Aluno(0, nome.trim(), turmaId));
    return null;
  }

  /// RN8: o aluno desativado sai da chamada, mas continua no histórico.
  void alterarAtivoAluno(Aluno aluno, bool ativo) => Repositorio.salvarAluno(aluno.copiar(ativo: ativo));
}
