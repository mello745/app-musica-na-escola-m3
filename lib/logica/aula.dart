import '../dados/datas.dart';
import '../dados/modelos.dart';
import '../dados/repositorio.dart';
import '../textos.dart';

/// Campo do formulário que recebe a mensagem de erro.
enum Campo { conteudo, motivo, geral }

sealed class Resultado {
  const Resultado();
}

class Salvo extends Resultado {
  const Salvo();

  @override
  bool operator ==(Object other) => other is Salvo;

  @override
  int get hashCode => 0;
}

class Erro extends Resultado {
  const Erro(this.campo, this.mensagem);

  final Campo campo;
  final String mensagem;

  @override
  bool operator ==(Object other) => other is Erro && other.campo == campo && other.mensagem == mensagem;

  @override
  int get hashCode => Object.hash(campo, mensagem);

  @override
  String toString() => 'Erro($campo, $mensagem)';
}

/// Chamada (F4) e diário (F5) de uma turma numa data.
/// No Flutter o estado da tela sobrevive a girar o aparelho, então as marcações ficam só aqui.
class AulaViewModel {
  AulaViewModel(int turmaId, DateTime data)
      : turma = Repositorio.turma(turmaId)!,
        data = soDia(data) {
    escola = Repositorio.escola(turma.escolaId)!;
    registro = Repositorio.aulaDaTurmaNaData(turma.id, this.data);
    final chamada = registro == null ? const <Presenca>[] : Repositorio.presencasDaAula(registro!.id);
    // Aula já registrada: os alunos daquela chamada, mesmo os desativados depois (RN8).
    // Aula nova: os alunos ativos da turma. Em ordem alfabética, como na lista de chamada de papel.
    alunos = (chamada.isNotEmpty
        ? chamada.map((p) => Repositorio.aluno(p.alunoId)).whereType<Aluno>().toList()
        : Repositorio.alunosDaTurma(turma.id))
      ..sort((a, b) => a.nome.compareTo(b.nome));
    ausentes = chamada.where((p) => !p.presente).map((p) => p.alunoId).toSet();
    realizada = registro?.status != StatusAula.naoRealizada;
  }

  static const prazoEdicaoDias = 7;

  final Turma turma;
  final DateTime data;
  late final Escola escola;
  late final Aula? registro;
  late final List<Aluno> alunos;

  /// Todos começam presentes; o acadêmico desmarca quem faltou (F4).
  late Set<int> ausentes;
  late bool realizada;

  void alternarPresenca(int alunoId, bool presente) {
    presente ? ausentes.remove(alunoId) : ausentes.add(alunoId);
  }

  int get presentes => alunos.where((a) => !ausentes.contains(a.id)).length;

  /// Por que [usuario] não pode registrar ou editar esta aula, ou null se pode.
  String? bloqueio(Usuario usuario, DateTime hoje) {
    if (data.isAfter(hoje)) return Textos.bloqueioDataFutura; // RN3
    if (usuario.perfil == Perfil.coordenador) return null; // RN5: coordenador edita sempre
    if (turma.academicoId != usuario.id) return Textos.bloqueioOutraTurma; // RN2
    if (registro != null && data.diasAte(hoje) > prazoEdicaoDias) return Textos.bloqueioPrazo; // RN5
    return null;
  }

  Resultado salvar(Usuario usuario, String conteudo, String observacoes, String motivo, DateTime hoje) {
    final bloqueado = bloqueio(usuario, hoje);
    if (bloqueado != null) return Erro(Campo.geral, bloqueado);

    final Aula aula;
    if (realizada) {
      // RN4: só conta como realizada com chamada e conteúdo.
      if (alunos.isEmpty) return const Erro(Campo.geral, Textos.erroTurmaSemAlunos);
      if (conteudo.trim().isEmpty) return const Erro(Campo.conteudo, Textos.erroConteudo);
      aula = _nova(StatusAula.realizada, conteudo: conteudo.trim(), observacoes: observacoes.trim());
    } else {
      if (motivo.trim().isEmpty) return const Erro(Campo.motivo, Textos.erroMotivo);
      aula = _nova(StatusAula.naoRealizada, motivo: motivo.trim());
    }
    final presencas = realizada
        ? [for (final a in alunos) Presenca(0, 0, a.id, !ausentes.contains(a.id))]
        : const <Presenca>[];
    Repositorio.salvarAula(aula, presencas);
    return const Salvo();
  }

  Aula _nova(StatusAula status, {String conteudo = '', String observacoes = '', String motivo = ''}) =>
      Aula(registro?.id ?? 0, turma.id, turma.academicoId, data, status,
          conteudo: conteudo, observacoes: observacoes, motivo: motivo);
}
