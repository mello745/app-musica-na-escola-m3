/// Mensagens que a lógica devolve para as telas (o app é só em português, RNF8).
/// Ficam aqui para os testes compararem com as mesmas constantes.
abstract final class Textos {
  // F4 e F5
  static const erroConteudo = 'Conte o que foi trabalhado na aula';
  static const erroMotivo = 'Informe o motivo';
  static const erroTurmaSemAlunos =
      'Turma sem alunos cadastrados. Peça ao coordenador para cadastrar, ou marque a aula como não realizada.';
  static const bloqueioDataFutura =
      'Esta aula ainda não aconteceu. A chamada só pode ser feita no dia da aula ou depois.';
  static const bloqueioOutraTurma = 'Esta turma não é sua. Você pode ver, mas não editar.';
  static const bloqueioPrazo = 'Passaram mais de 7 dias desta aula. Só o coordenador pode editar.';

  // F7 e F9
  static const erroObrigatorio = 'Campo obrigatório';
  static const erroSelecione = 'Escolha uma opção';
  static const erroEmail = 'E-mail inválido';
  static const erroPeriodo = 'Informe um período de 1 a 10';
  static const erroHorario = 'Escolha o horário';
  static const erroHorarioOrdem = 'O fim precisa ser depois do início';
  static const erroPatrimonioRepetido = 'Já existe um instrumento com este número';
  static const erroData = 'Escolha a data';
  static const erroDataFutura = 'A saída não pode ser no futuro';
  static const erroDevolucao = 'A devolução não pode ser antes da saída';
}
