import 'datas.dart';

// Modelo de dados da seção 2.2 do planejamento. Sem banco: o Repositorio guarda listas destas classes.

enum Perfil { academico, coordenador }

enum Rede {
  municipal('Municipal'),
  estadual('Estadual');

  const Rede(this.rotulo);
  final String rotulo;
}

enum Modalidade {
  coral('Coral'),
  instrumento('Instrumento'),
  musicalizacao('Musicalização');

  const Modalidade(this.rotulo);
  final String rotulo;
}

enum Etapa {
  infantil('Infantil'),
  fundamental('Fundamental'),
  medio('Médio');

  const Etapa(this.rotulo);
  final String rotulo;
}

enum StatusAula { realizada, naoRealizada }

enum EstadoInstrumento {
  bom('Bom'),
  reparo('Precisa de reparo'),
  foraDeUso('Fora de uso');

  const EstadoInstrumento(this.rotulo);
  final String rotulo;
}

class Usuario {
  const Usuario(this.id, this.nome, this.email, this.perfil, {this.periodo, this.ativo = true});

  final int id;
  final String nome;
  final String email;
  final Perfil perfil;
  final int? periodo; // período no curso (F7); só para acadêmicos
  final bool ativo;

  Usuario comId(int id) => Usuario(id, nome, email, perfil, periodo: periodo, ativo: ativo);
}

class Escola {
  const Escola(this.id, this.nome, this.rede, this.endereco, this.contato, {this.ativa = true});

  final int id;
  final String nome;
  final Rede rede;
  final String endereco;
  final String contato;
  final bool ativa;

  Escola comId(int id) => Escola(id, nome, rede, endereco, contato, ativa: ativa);
}

class Turma {
  const Turma(this.id, this.escolaId, this.modalidade, this.etapa, this.diaSemana, this.horaInicio, this.horaFim,
      this.academicoId, {this.ativa = true});

  final int id;
  final int escolaId;
  final Modalidade modalidade;
  final Etapa etapa;
  final int diaSemana; // 1 = segunda … 7 = domingo (DateTime.weekday)
  final Hora horaInicio;
  final Hora horaFim;
  final int academicoId;
  final bool ativa;

  /// Duração de cada aula da turma. Usada para somar as horas do acadêmico (RN6).
  Duration get duracao => Duration(minutes: horaFim.minutos - horaInicio.minutos);

  /// "Coral · Fundamental"
  String get titulo => '${modalidade.rotulo} · ${etapa.rotulo}';

  Turma comId(int id) =>
      Turma(id, escolaId, modalidade, etapa, diaSemana, horaInicio, horaFim, academicoId, ativa: ativa);
}

class Aluno {
  const Aluno(this.id, this.nome, this.turmaId, {this.ativo = true});

  final int id;
  final String nome;
  final int turmaId;
  final bool ativo;

  Aluno copiar({int? id, bool? ativo}) => Aluno(id ?? this.id, nome, turmaId, ativo: ativo ?? this.ativo);
}

class Aula {
  const Aula(this.id, this.turmaId, this.academicoId, this.data, this.status,
      {this.conteudo = '', this.observacoes = '', this.motivo = ''});

  final int id;
  final int turmaId;
  final int academicoId;
  final DateTime data;
  final StatusAula status;
  final String conteudo;
  final String observacoes;
  final String motivo; // preenchido só quando não realizada

  Aula comId(int id) =>
      Aula(id, turmaId, academicoId, data, status, conteudo: conteudo, observacoes: observacoes, motivo: motivo);
}

class Presenca {
  const Presenca(this.id, this.aulaId, this.alunoId, this.presente);

  final int id;
  final int aulaId;
  final int alunoId;
  final bool presente;
}

// F9 Instrumentos.
class Instrumento {
  const Instrumento(this.id, this.tipo, this.patrimonio, this.escolaId, this.estado,
      {this.responsavelId, this.saida, this.devolucao, this.ativo = true});

  final int id;
  final String tipo; // "Flauta doce", "Violão"…
  final String patrimonio;
  final int? escolaId; // onde fica; null = sede do projeto
  final EstadoInstrumento estado;
  final int? responsavelId; // acadêmico que está com ele; null = está no local
  final DateTime? saida;
  final DateTime? devolucao; // devolução prevista
  final bool ativo;

  bool atrasado(DateTime hoje) => responsavelId != null && devolucao != null && devolucao!.isBefore(hoje);

  Instrumento copiar({int? id, int? responsavelId, DateTime? saida, DateTime? devolucao}) => Instrumento(
        id ?? this.id, tipo, patrimonio, escolaId, estado,
        responsavelId: responsavelId ?? this.responsavelId,
        saida: saida ?? this.saida,
        devolucao: devolucao ?? this.devolucao,
        ativo: ativo,
      );
}
