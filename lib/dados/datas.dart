// Datas sem hora. O app só trabalha com o dia (DateTime à meia-noite, horário local) e com o horário da aula (Hora).

DateTime soDia(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime hoje() => soDia(DateTime.now());

const _dias = ['segunda-feira', 'terça-feira', 'quarta-feira', 'quinta-feira', 'sexta-feira', 'sábado', 'domingo'];
const _diasCurtos = ['seg', 'ter', 'qua', 'qui', 'sex', 'sáb', 'dom'];

/// [diaSemana] de 1 (segunda) a 7 (domingo), como DateTime.weekday.
String nomeDoDia(int diaSemana) => _dias[diaSemana - 1];
String nomeCurtoDoDia(int diaSemana) => _diasCurtos[diaSemana - 1];
String maiuscula(String texto) => texto.isEmpty ? texto : texto[0].toUpperCase() + texto.substring(1);

String _dois(int n) => n.toString().padLeft(2, '0');

extension Datas on DateTime {
  /// Soma dias pelo calendário (não por 24 h), para não errar na troca de horário de verão.
  DateTime maisDias(int dias) => DateTime(year, month, day + dias);

  DateTime get segunda => maisDias(DateTime.monday - weekday);

  /// O último [diaSemana] antes desta data, nunca ela mesma.
  DateTime anterior(int diaSemana) {
    final volta = (weekday - diaSemana) % 7;
    return maisDias(-(volta == 0 ? 7 : volta));
  }

  /// O próximo [diaSemana] depois desta data, nunca ela mesma.
  DateTime proximo(int diaSemana) {
    final avanca = (diaSemana - weekday) % 7;
    return maisDias(avanca == 0 ? 7 : avanca);
  }

  /// Dias do calendário entre esta data e [outra] (negativo se [outra] vem antes).
  int diasAte(DateTime outra) =>
      DateTime.utc(outra.year, outra.month, outra.day).difference(DateTime.utc(year, month, day)).inDays;

  /// "dd/MM/yyyy"
  String get formatada => '${_dois(day)}/${_dois(month)}/$year';

  /// "dd/MM"
  String get diaMes => '${_dois(day)}/${_dois(month)}';
}

/// Lê "dd/MM/yyyy". Devolve null se o texto não for uma data válida (31/02 não passa).
DateTime? lerData(String texto) {
  final m = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(texto.trim());
  if (m == null) return null;
  final (d, mes, a) = (int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
  final data = DateTime(a, mes, d);
  return data.day == d && data.month == mes ? data : null;
}

/// Horário do dia (hh:mm), sem data.
class Hora implements Comparable<Hora> {
  const Hora(this.h, this.m);

  final int h;
  final int m;

  int get minutos => h * 60 + m;

  /// Lê "hh:mm" (ou "h:mm"). Devolve null se não for um horário válido.
  static Hora? ler(String texto) {
    final r = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(texto.trim());
    if (r == null) return null;
    final (h, m) = (int.parse(r[1]!), int.parse(r[2]!));
    return h < 24 && m < 60 ? Hora(h, m) : null;
  }

  bool depoisDe(Hora outra) => minutos > outra.minutos;

  @override
  int compareTo(Hora outra) => minutos - outra.minutos;

  @override
  bool operator ==(Object other) => other is Hora && other.minutos == minutos;

  @override
  int get hashCode => minutos;

  @override
  String toString() => '${_dois(h)}:${_dois(m)}';
}
