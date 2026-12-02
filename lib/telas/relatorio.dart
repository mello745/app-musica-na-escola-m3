import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../dados/datas.dart';
import '../logica/relatorio.dart';
import 'comum.dart';

/// Compartilhamento padrão do Android (Intent ACTION_SEND), feito no MainActivity.kt.
const _canal = MethodChannel('musicanasescolas/compartilhar');

/// F8 Relatório do coordenador: filtra por período e escola e compartilha o resumo como texto.
class RelatorioTela extends StatefulWidget {
  const RelatorioTela({super.key});

  @override
  State<RelatorioTela> createState() => _RelatorioTelaState();
}

class _RelatorioTelaState extends State<RelatorioTela> {
  final _vm = RelatorioViewModel();

  Future<void> _escolherPeriodo() async {
    final escolha = await showDateRangePicker(
      context: context,
      helpText: 'Período',
      initialDateRange: DateTimeRange(start: _vm.inicio, end: _vm.fim),
      firstDate: DateTime(2000),
      lastDate: hoje(), // sem datas futuras: não há aula registrada depois de hoje (RN3)
    );
    if (escolha != null) {
      setState(() {
        _vm.inicio = soDia(escolha.start);
        _vm.fim = soDia(escolha.end);
      });
    }
  }

  Future<void> _compartilhar(Relatorio r) => _canal.invokeMethod('compartilhar', {
        'titulo': 'Compartilhar resumo',
        'assunto': 'Relatório – Música nas Escolas',
        'texto': r.texto,
      });

  @override
  Widget build(BuildContext context) {
    final r = _vm.gerarAtual();
    final filtros = <Widget>[
      InkWell(
        onTap: _escolherPeriodo,
        child: InputDecorator(
          decoration: const InputDecoration(labelText: 'Período', suffixIcon: Icon(Icons.date_range)),
          child: Text('${r.inicio.formatada} a ${r.fim.formatada}'),
        ),
      ),
      const SizedBox(height: Medidas.m),
      Escolha(
        rotulo: 'Escola',
        opcoes: [(0, 'Todas as escolas'), for (final e in _vm.escolas()) (e.id, e.nome)],
        valor: _vm.escolaId,
        aoEscolher: (v) => setState(() => _vm.escolaId = v),
      ),
    ];
    final botao = FilledButton.icon(
      onPressed: () => _compartilhar(r),
      icon: const Icon(Icons.share),
      label: const Text('Compartilhar resumo'),
    );
    final secoes = <Widget>[
      if (r.vazio)
        const Cartao(titulo: 'Nenhuma aula registrada no período', subtitulo: 'Escolha outro período ou outra escola.')
      else ...[
        Cartao(titulo: 'Aulas e público atendido', detalhes: r.secaoAulas, detalhesComoTexto: true),
        Cartao(
            titulo: 'Horas por acadêmico',
            subtitulo: 'Soma da duração das aulas realizadas',
            detalhes: r.secaoHoras,
            detalhesComoTexto: true),
      ],
      if (r.frequencias.isNotEmpty)
        Cartao(
            titulo: 'Frequência média por turma',
            subtitulo: 'Presentes ÷ chamados nas aulas realizadas',
            detalhes: r.secaoFrequencia,
            detalhesComoTexto: true),
      if (r.faltas.isNotEmpty)
        Cartao(
            titulo: 'Instrumentos nas turmas de Instrumento',
            subtitulo: 'Hoje: alunos ativos × instrumentos em bom estado da escola',
            detalhes: r.secaoFaltas,
            detalhesComoTexto: true),
    ];

    if (telaLarga(context)) {
      // Tela larga: filtros e botão à esquerda, seções à direita com rolagem própria.
      return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: Medidas.larguraPainelLateral,
          child: ListView(padding: const EdgeInsets.all(Medidas.m), children: [
            ...filtros,
            const SizedBox(height: Medidas.l),
            botao,
          ]),
        ),
        const VerticalDivider(width: 1),
        Expanded(child: ListaDeCartoes(itens: secoes)),
      ]);
    }
    return LarguraMaxima(
      largura: Medidas.larguraMaxFormulario,
      child: ListView(padding: const EdgeInsets.all(Medidas.m), children: [
        ...filtros,
        const SizedBox(height: Medidas.m),
        for (final s in secoes) Padding(padding: const EdgeInsets.only(bottom: Medidas.s), child: s),
        const SizedBox(height: Medidas.s),
        botao,
      ]),
    );
  }
}
