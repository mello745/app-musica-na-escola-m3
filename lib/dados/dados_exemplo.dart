import 'dart:math';

import 'datas.dart';
import 'modelos.dart';

/// Cenário fictício da seção 2.3: 1 coordenador, 8 acadêmicos, 5 escolas, 10 turmas,
/// cerca de 25 alunos por turma, aulas registradas nas 3 semanas antes de [hoje] e o acervo de instrumentos (F9).
/// Nomes, endereços e telefones são inventados (RNF6).
class DadosExemplo {
  DadosExemplo(DateTime hoje) {
    for (final turma in turmas) {
      for (final nome in _nomesDeAlunos(_aleatorio.nextInt(7) + 22)) { // "cerca de 25": 22 a 28
        alunos.add(Aluno(alunos.length + 1, nome, turma.id));
      }
    }
    // Alunos que faltaram às 3 aulas, para o Painel ter o que mostrar: o primeiro da turma 1 e o da turma 5.
    final faltosos = {1, 5}.map((t) => alunos.firstWhere((a) => a.turmaId == t).id).toSet();

    _montarAcervo(hoje);

    for (final turma in turmas) {
      // As 3 últimas ocorrências do dia da turma antes de hoje; a de hoje fica pendente.
      final ultima = hoje.anterior(turma.diaSemana);
      for (var semanasAtras = 2; semanasAtras >= 0; semanasAtras--) {
        final data = ultima.maisDias(-7 * semanasAtras);
        final id = aulas.length + 1;
        // Uma aula "não realizada" em parte das turmas, para o relatório ter os dois status.
        if (semanasAtras == 2 && turma.id % 4 == 0) {
          aulas.add(Aula(id, turma.id, turma.academicoId, data, StatusAula.naoRealizada,
              motivo: 'Escola fechada para reunião pedagógica'));
          continue;
        }
        final conteudos = _conteudos[turma.modalidade]!;
        aulas.add(Aula(id, turma.id, turma.academicoId, data, StatusAula.realizada,
            conteudo: conteudos[(2 - semanasAtras) % conteudos.length],
            observacoes: semanasAtras == 0 ? 'Turma participativa. Revisar na próxima aula.' : ''));
        for (final aluno in alunos.where((a) => a.turmaId == turma.id)) {
          // O sorteio vem primeiro, para não mudar a sequência dos outros alunos.
          final presente = _aleatorio.nextInt(100) < 85 && !faltosos.contains(aluno.id);
          presencas.add(Presenca(presencas.length + 1, id, aluno.id, presente));
        }
      }
    }
  }

  // Semente fixa: os mesmos alunos e presenças em toda execução, bom para a demonstração.
  final _aleatorio = Random(42);

  final usuarios = const [
    Usuario(1, 'Helena Prado', 'coordenacao@exemplo.edu.br', Perfil.coordenador),
    Usuario(2, 'Ana Beatriz Souza', 'ana.souza@exemplo.edu.br', Perfil.academico, periodo: 3),
    Usuario(3, 'Bruno Lima', 'bruno.lima@exemplo.edu.br', Perfil.academico, periodo: 5),
    Usuario(4, 'Carla Mendes', 'carla.mendes@exemplo.edu.br', Perfil.academico, periodo: 2),
    Usuario(5, 'Diego Ramos', 'diego.ramos@exemplo.edu.br', Perfil.academico, periodo: 7),
    Usuario(6, 'Eduarda Costa', 'eduarda.costa@exemplo.edu.br', Perfil.academico, periodo: 4),
    Usuario(7, 'Felipe Rocha', 'felipe.rocha@exemplo.edu.br', Perfil.academico, periodo: 6),
    Usuario(8, 'Gabriela Nunes', 'gabriela.nunes@exemplo.edu.br', Perfil.academico, periodo: 3),
    Usuario(9, 'Henrique Alves', 'henrique.alves@exemplo.edu.br', Perfil.academico, periodo: 8),
  ];

  final escolas = const [
    Escola(1, 'Escola Municipal Ipê Amarelo', Rede.municipal, 'Rua das Acácias, 120', '(47) 3000-0101'),
    Escola(2, 'Escola Municipal Maré Alta', Rede.municipal, 'Av. dos Pescadores, 455', '(47) 3000-0102'),
    Escola(3, 'Centro Educacional Municipal Gaivota', Rede.municipal, 'Rua do Farol, 78', '(47) 3000-0103'),
    Escola(4, 'Escola Estadual Rio Azul', Rede.estadual, 'Rua Ribeirinha, 900', '(47) 3000-0104'),
    Escola(5, 'Escola Estadual Morro da Cruz', Rede.estadual, 'Rua das Palmeiras, 32', '(47) 3000-0105'),
  ];

  final turmas = const [
    Turma(1, 1, Modalidade.coral, Etapa.fundamental, DateTime.monday, Hora(8, 0), Hora(9, 0), 2),
    Turma(2, 1, Modalidade.musicalizacao, Etapa.infantil, DateTime.wednesday, Hora(9, 30), Hora(10, 30), 3),
    Turma(3, 2, Modalidade.instrumento, Etapa.fundamental, DateTime.tuesday, Hora(14, 0), Hora(15, 30), 4),
    Turma(4, 2, Modalidade.coral, Etapa.medio, DateTime.thursday, Hora(14, 0), Hora(15, 0), 5),
    Turma(5, 3, Modalidade.musicalizacao, Etapa.infantil, DateTime.monday, Hora(14, 0), Hora(15, 0), 6),
    Turma(6, 3, Modalidade.instrumento, Etapa.medio, DateTime.friday, Hora(8, 0), Hora(9, 30), 7),
    Turma(7, 4, Modalidade.coral, Etapa.fundamental, DateTime.wednesday, Hora(14, 0), Hora(15, 0), 8),
    Turma(8, 4, Modalidade.instrumento, Etapa.fundamental, DateTime.friday, Hora(14, 0), Hora(15, 30), 9),
    Turma(9, 5, Modalidade.musicalizacao, Etapa.fundamental, DateTime.tuesday, Hora(8, 0), Hora(9, 0), 2),
    Turma(10, 5, Modalidade.coral, Etapa.medio, DateTime.thursday, Hora(8, 0), Hora(9, 0), 3),
  ];

  final alunos = <Aluno>[];
  final instrumentos = <Instrumento>[];
  final aulas = <Aula>[];
  final presencas = <Presenca>[];

  /// Acervo: flautas nas escolas com turma de Instrumento (menos que os alunos, para aparecer a falta)
  /// e violões e teclados na sede, dois deles emprestados (um atrasado).
  void _montarAcervo(DateTime hoje) {
    void novo(String tipo, int? escolaId, [EstadoInstrumento estado = EstadoInstrumento.bom]) {
      final id = instrumentos.length + 1;
      instrumentos.add(Instrumento(id, tipo, 'MNE-${id.toString().padLeft(3, '0')}', escolaId, estado));
    }

    for (var i = 0; i < 12; i++) { novo('Flauta doce', 2); }
    novo('Flauta doce', 2, EstadoInstrumento.reparo);
    for (var i = 0; i < 20; i++) { novo('Flauta doce', 3); }
    novo('Flauta doce', 3, EstadoInstrumento.foraDeUso);
    for (var i = 0; i < 8; i++) { novo('Violão', 4); }
    novo('Violão', 4, EstadoInstrumento.reparo);
    for (var i = 0; i < 4; i++) { novo('Violão', null); }
    for (var i = 0; i < 2; i++) { novo('Teclado', null); }
    final n = instrumentos.length;
    instrumentos[n - 1] = instrumentos[n - 1].copiar(responsavelId: 9, saida: hoje.maisDias(-10), devolucao: hoje.maisDias(-3));
    instrumentos[n - 3] = instrumentos[n - 3].copiar(responsavelId: 3, saida: hoje.maisDias(-2), devolucao: hoje.maisDias(5));
  }

  List<String> _nomesDeAlunos(int quantidade) {
    final nomes = <String>{};
    while (nomes.length < quantidade) {
      nomes.add('${_primeirosNomes[_aleatorio.nextInt(_primeirosNomes.length)]} '
          '${_sobrenomes[_aleatorio.nextInt(_sobrenomes.length)]}');
    }
    return nomes.toList()..sort();
  }

  static const _primeirosNomes = [
    'Alice', 'Arthur', 'Beatriz', 'Benício', 'Caio', 'Cecília', 'Davi', 'Elisa', 'Enzo',
    'Gael', 'Giovana', 'Heitor', 'Isabela', 'Isaac', 'Joana', 'Júlia', 'Kauã', 'Laura',
    'Leonardo', 'Lívia', 'Lorenzo', 'Luana', 'Manuela', 'Mateus', 'Miguel', 'Nicole',
    'Otávio', 'Pedro', 'Rafaela', 'Samuel', 'Sofia', 'Theo', 'Valentina', 'Vitor', 'Yasmin',
  ];
  static const _sobrenomes = [
    'Almeida', 'Barbosa', 'Cardoso', 'Carvalho', 'Correia', 'Dias', 'Fernandes', 'Freitas',
    'Gomes', 'Lopes', 'Machado', 'Martins', 'Moreira', 'Oliveira', 'Pereira', 'Pinto',
    'Ribeiro', 'Santos', 'Silva', 'Teixeira', 'Vieira',
  ];
  static const _conteudos = {
    Modalidade.coral: [
      'Aquecimento vocal e respiração diafragmática',
      'Afinação em uníssono com a canção "Asa Branca"',
      'Divisão de naipes e primeira leitura a duas vozes',
    ],
    Modalidade.instrumento: [
      'Postura e primeiras notas na flauta doce',
      'Escala de dó maior e exercício de dedilhado',
      'Leitura rítmica com semínimas e colcheias',
    ],
    Modalidade.musicalizacao: [
      'Pulsação com brincadeiras de roda',
      'Sons graves e agudos com instrumentos de percussão',
      'Cantigas com gestos e jogo de imitação',
    ],
  };
}
