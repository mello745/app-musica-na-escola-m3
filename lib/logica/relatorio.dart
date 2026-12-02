import '../dados/datas.dart';
import '../dados/modelos.dart';
import '../dados/repositorio.dart';
import 'cadastros.dart';

class HorasAcademico {
  const HorasAcademico(this.academico, this.horas);

  final Usuario academico;
  final Duration horas;
}

/// Frequência média de uma turma = presentes / chamados, somando as aulas realizadas no período.
class FrequenciaTurma {
  const FrequenciaTurma(this.turma, this.escola, this.aulas, this.percentual);

  final Turma turma;
  final Escola escola;
  final int aulas;
  final int percentual;
}

/// F9: alunos ativos de uma turma de Instrumento x instrumentos em bom estado da escola (situação de hoje).
class FaltaTurma {
  const FaltaTurma(this.turma, this.escola, this.alunos, this.instrumentos);

  final Turma turma;
  final Escola escola;
  final int alunos;
  final int instrumentos;

  int get falta => alunos > instrumentos ? alunos - instrumentos : 0;
}

class Relatorio {
  const Relatorio({
    required this.inicio,
    required this.fim,
    required this.escola,
    required this.realizadas,
    required this.naoRealizadas,
    required this.alunosAtendidos,
    required this.horas,
    required this.frequencias,
    this.faltas = const [],
  });

  final DateTime inicio;
  final DateTime fim;
  final Escola? escola; // null = todas
  final int realizadas;
  final int naoRealizadas;
  final int alunosAtendidos;
  final List<HorasAcademico> horas;
  final List<FrequenciaTurma> frequencias;
  final List<FaltaTurma> faltas;

  bool get vazio => realizadas + naoRealizadas == 0;
  Duration get horasTotal => horas.fold(Duration.zero, (soma, h) => soma + h.horas);

  // As seções do relatório, usadas na tela e no texto compartilhado.
  String get secaoAulas => [
        'Aulas realizadas: $realizadas',
        'Aulas não realizadas: $naoRealizadas',
        'Alunos atendidos: $alunosAtendidos',
      ].join('\n');

  String get secaoHoras =>
      [...horas.map((h) => '${h.academico.nome}: ${emHoras(h.horas)}'), 'Total: ${emHoras(horasTotal)}'].join('\n');

  /// Agrupada por escola: o nome da escola aparece uma vez, e as turmas embaixo.
  String get secaoFrequencia => _porEscola(frequencias, (f) => f.escola,
      (f) => '• ${f.turma.titulo}: ${f.percentual}% (${f.aulas} ${f.aulas == 1 ? 'aula' : 'aulas'})');

  String get secaoFaltas => _porEscola(faltas, (f) => f.escola,
      (f) => '• ${f.turma.etapa.rotulo}: ${f.alunos} alunos, ${f.instrumentos} instrumentos bons – '
          '${f.falta == 0 ? 'sem falta' : 'faltam ${f.falta}'}');

  /// Texto enviado pelo botão Compartilhar.
  String get texto {
    final s = StringBuffer()
      ..writeln('Relatório – Música nas Escolas')
      ..writeln('Período: ${inicio.formatada} a ${fim.formatada}')
      ..writeln('Escola: ${escola?.nome ?? 'Todas as escolas'}')
      ..writeln();
    if (vazio) {
      s.write('Nenhuma aula registrada no período.');
    } else {
      s
        ..writeln(secaoAulas)
        ..writeln()
        ..writeln('Horas por acadêmico')
        ..writeln(secaoHoras);
      if (frequencias.isNotEmpty) {
        s
          ..writeln()
          ..writeln('Frequência média por turma')
          ..write(secaoFrequencia);
      }
    }
    if (faltas.isNotEmpty) {
      s
        ..write('\n\nInstrumentos nas turmas de Instrumento\n')
        ..write(secaoFaltas);
    }
    return s.toString().trimRight();
  }

  static String _porEscola<T>(List<T> itens, Escola Function(T) escola, String Function(T) linha) {
    final grupos = <int, List<T>>{};
    for (final item in itens) {
      grupos.putIfAbsent(escola(item).id, () => []).add(item);
    }
    return grupos.values.map((g) => '${escola(g.first).nome}\n${g.map(linha).join('\n')}').join('\n\n');
  }
}

/// "6h" ou "4h30".
String emHoras(Duration d) {
  final min = d.inMinutes % 60;
  return min == 0 ? '${d.inHours}h' : '${d.inHours}h${min.toString().padLeft(2, '0')}';
}

/// F8 Relatório (somente coordenador). Padrão: os últimos 30 dias, todas as escolas.
class RelatorioViewModel {
  RelatorioViewModel() : fim = hoje() {
    inicio = fim.maisDias(-29);
  }

  late DateTime inicio;
  DateTime fim;
  int escolaId = 0; // 0 = todas as escolas

  List<Escola> escolas() => Repositorio.escolas()..sort((a, b) => a.nome.compareTo(b.nome));

  Relatorio gerarAtual() => gerar(inicio, fim, escolaId == 0 ? null : escolaId);

  Relatorio gerar(DateTime inicio, DateTime fim, int? escolaId) {
    final aulas = Repositorio.aulasNoPeriodo(inicio, fim)
        .map((aula) => (aula: aula, turma: Repositorio.turma(aula.turmaId)!))
        .where((a) => escolaId == null || a.turma.escolaId == escolaId)
        .toList();
    final realizadas = aulas.where((a) => a.aula.status == StatusAula.realizada).toList();
    final presencas = {for (final r in realizadas) r.aula.id: Repositorio.presencasDaAula(r.aula.id)};

    // RN6: horas = soma da duração das aulas realizadas, para quem deu a aula.
    final duracoes = <int, Duration>{};
    for (final r in realizadas) {
      duracoes[r.aula.academicoId] = (duracoes[r.aula.academicoId] ?? Duration.zero) + r.turma.duracao;
    }
    final horas = [
      for (final e in duracoes.entries) HorasAcademico(Repositorio.usuario(e.key)!, e.value),
    ]..sort((a, b) => a.academico.nome.compareTo(b.academico.nome));

    final chamadasPorTurma = <int, ({Turma turma, List<List<Presenca>> chamadas})>{};
    for (final r in realizadas) {
      chamadasPorTurma.putIfAbsent(r.turma.id, () => (turma: r.turma, chamadas: [])).chamadas.add(presencas[r.aula.id]!);
    }
    final frequencias = chamadasPorTurma.values.map((g) {
      final lista = g.chamadas.expand((c) => c).toList();
      final percentual = lista.isEmpty ? 0 : lista.where((p) => p.presente).length * 100 ~/ lista.length;
      return FrequenciaTurma(g.turma, Repositorio.escola(g.turma.escolaId)!, g.chamadas.length, percentual);
    }).toList()
      ..sort(porChaves([(f) => f.escola.nome, (f) => f.turma.diaSemana, (f) => f.turma.horaInicio]));

    return Relatorio(
      inicio: inicio,
      fim: fim,
      escola: escolaId == null ? null : Repositorio.escola(escolaId),
      realizadas: realizadas.length,
      naoRealizadas: aulas.length - realizadas.length,
      alunosAtendidos: presencas.values.expand((c) => c).where((p) => p.presente).map((p) => p.alunoId).toSet().length,
      horas: horas,
      frequencias: frequencias,
      faltas: _faltas(escolaId),
    );
  }

  /// Não depende do período: compara o acervo de hoje com os alunos ativos. As turmas da escola dividem os instrumentos.
  List<FaltaTurma> _faltas(int? escolaId) {
    final bons = Repositorio.instrumentos().where((i) => i.ativo && i.estado == EstadoInstrumento.bom).toList();
    return [
      for (final t in Repositorio.turmas())
        if (t.ativa && t.modalidade == Modalidade.instrumento && (escolaId == null || t.escolaId == escolaId))
          FaltaTurma(t, Repositorio.escola(t.escolaId)!, Repositorio.alunosDaTurma(t.id).length,
              bons.where((i) => i.escolaId == t.escolaId).length),
    ]..sort(porChaves([(f) => f.escola.nome, (f) => f.turma.diaSemana]));
  }
}
