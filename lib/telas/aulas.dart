import 'package:material_ui/material_ui.dart';

import '../dados/datas.dart';
import '../dados/modelos.dart';
import '../logica/agenda.dart';
import '../logica/aula.dart';
import 'comum.dart';

/// F2 Início: aulas de hoje do acadêmico, cada uma com o botão para a chamada.
class InicioTela extends StatefulWidget {
  const InicioTela({super.key, required this.usuario});

  final Usuario usuario;

  @override
  State<InicioTela> createState() => _InicioTelaState();
}

class _InicioTelaState extends State<InicioTela> {
  @override
  Widget build(BuildContext context) {
    final dia = hoje();
    final aulas = AgendaViewModel().aulasDoDia(widget.usuario.id, dia);
    return ListaDeAulas(
      usuario: widget.usuario,
      linhas: aulas.isEmpty ? const [] : [LinhaDia(dia), ...aulas.map(LinhaAula.new)],
      vazio: 'Nenhuma aula hoje',
      aoVoltar: () => setState(() {}),
    );
  }
}

/// F3 Agenda semanal: aulas da semana agrupadas por dia.
class AgendaTela extends StatefulWidget {
  const AgendaTela({super.key, required this.usuario});

  final Usuario usuario;

  @override
  State<AgendaTela> createState() => _AgendaTelaState();
}

class _AgendaTelaState extends State<AgendaTela> {
  @override
  Widget build(BuildContext context) => ListaDeAulas(
        usuario: widget.usuario,
        linhas: AgendaViewModel().semana(widget.usuario.id, hoje()),
        vazio: 'Nenhuma aula nesta semana',
        aoVoltar: () => setState(() {}),
      );
}

/// Lista do Início e da Agenda: cabeçalhos de dia e cartões de aula.
/// O botão do cartão só aparece no dia da aula ou depois (RN3).
class ListaDeAulas extends StatelessWidget {
  const ListaDeAulas({super.key, required this.usuario, required this.linhas, required this.vazio, required this.aoVoltar});

  final Usuario usuario;
  final List<LinhaAgenda> linhas;
  final String vazio;
  final VoidCallback aoVoltar;

  @override
  Widget build(BuildContext context) {
    final dia = hoje();
    return ListaDeCartoes(
      vazio: vazio,
      cheios: {for (var i = 0; i < linhas.length; i++) if (linhas[i] is LinhaDia) i},
      itens: [
        for (final linha in linhas)
          switch (linha) {
            LinhaDia(:final data) => Padding(
                padding: const EdgeInsets.only(top: Medidas.s),
                child: Text(
                  '${maiuscula(nomeDoDia(data.weekday))}, ${data.diaMes}${data == dia ? ' · Hoje' : ''}',
                  style: const TextStyle(fontSize: Medidas.corpo, fontWeight: FontWeight.bold, color: Cores.primaria),
                ),
              ),
            LinhaAula(:final aula) => _CartaoAula(aula: aula, hoje: dia, aoAbrir: () async {
                await abrir(context, AulaTela(usuario: usuario, turmaId: aula.turma.id, data: aula.data));
                aoVoltar();
              }),
          },
      ],
    );
  }
}

class _CartaoAula extends StatelessWidget {
  const _CartaoAula({required this.aula, required this.hoje, required this.aoAbrir});

  final AulaAgendada aula;
  final DateTime hoje;
  final VoidCallback aoAbrir;

  @override
  Widget build(BuildContext context) {
    final turma = aula.turma;
    final (status, cor) = switch (aula.registro?.status) {
      null => ('Pendente', Cores.pendente),
      StatusAula.realizada => ('Realizada', Cores.realizada),
      StatusAula.naoRealizada => ('Não realizada', Cores.textoSecundario),
    };
    final pendente = aula.registro == null;
    return Cartao(
      titulo: turma.titulo,
      subtitulo: '${turma.horaInicio} – ${turma.horaFim} · ${aula.escola.nome}',
      conteudo: Padding(
        padding: const EdgeInsets.only(top: Medidas.s),
        child: Row(
          children: [
            Expanded(child: Text(status, style: TextStyle(fontSize: Medidas.legenda, fontWeight: FontWeight.bold, color: cor))),
            if (!aula.data.isAfter(hoje))
              // Fazer chamada é a ação principal (cor cheia); Ver aula fica num tom claro.
              pendente
                  ? FilledButton(onPressed: aoAbrir, child: const Text('Fazer chamada'))
                  : FilledButton.tonal(onPressed: aoAbrir, child: const Text('Ver aula')),
          ],
        ),
      ),
    );
  }
}

/// F4 Chamada e F5 Diário na mesma tela: Início → Fazer chamada → desmarcar faltas → conteúdo → Salvar.
class AulaTela extends StatefulWidget {
  const AulaTela({super.key, required this.usuario, required this.turmaId, required this.data});

  final Usuario usuario;
  final int turmaId;
  final DateTime data;

  @override
  State<AulaTela> createState() => _AulaTelaState();
}

class _AulaTelaState extends State<AulaTela> {
  late final _vm = AulaViewModel(widget.turmaId, widget.data);
  late final _conteudo = TextEditingController(text: _vm.registro?.conteudo);
  late final _observacoes = TextEditingController(text: _vm.registro?.observacoes);
  late final _motivo = TextEditingController(text: _vm.registro?.motivo);
  late final _bloqueio = _vm.bloqueio(widget.usuario, hoje());
  // Foco no campo com erro: rola a tela até ele (o diário fica depois da chamada) e abre o teclado.
  final _focoConteudo = FocusNode();
  final _focoMotivo = FocusNode();
  // Margem extra embaixo ao rolar até o campo, para a mensagem de erro não ficar atrás do teclado.
  static const _margemDoErro = EdgeInsets.fromLTRB(20, 20, 20, 120);
  String? _erroConteudo;
  String? _erroMotivo;

  bool get _editavel => _bloqueio == null;

  @override
  void dispose() {
    _conteudo.dispose();
    _observacoes.dispose();
    _motivo.dispose();
    _focoConteudo.dispose();
    _focoMotivo.dispose();
    super.dispose();
  }

  void _salvar() {
    final resultado = _vm.salvar(widget.usuario, _conteudo.text, _observacoes.text, _motivo.text, hoje());
    setState(() {
      _erroConteudo = resultado is Erro && resultado.campo == Campo.conteudo ? resultado.mensagem : null;
      _erroMotivo = resultado is Erro && resultado.campo == Campo.motivo ? resultado.mensagem : null;
    });
    switch (resultado) {
      case Salvo():
        avisar(context, 'Aula salva');
        Navigator.of(context).pop();
      case Erro(campo: Campo.geral, :final mensagem):
        avisar(context, mensagem, longo: true);
      case Erro(campo: Campo.conteudo):
        _focoConteudo.requestFocus();
      case Erro(campo: Campo.motivo):
        _focoMotivo.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final turma = _vm.turma;
    final larga = telaLarga(context);

    final cabecalho = <Widget>[
      Text(turma.titulo, style: const TextStyle(fontSize: Medidas.titulo, fontWeight: FontWeight.bold, color: Cores.texto)),
      Text('${_vm.escola.nome} · ${nomeCurtoDoDia(_vm.data.weekday)}, ${_vm.data.diaMes} · ${turma.horaInicio} – ${turma.horaFim}',
          style: const TextStyle(fontSize: Medidas.legenda, color: Cores.textoSecundario)),
      if (_bloqueio != null)
        Container(
          margin: const EdgeInsets.only(top: Medidas.m),
          padding: const EdgeInsets.all(Medidas.m),
          color: Cores.cartao,
          child: Text(_bloqueio),
        ),
      const SizedBox(height: Medidas.m),
      SegmentedButton<bool>(
        segments: const [
          ButtonSegment(value: true, label: Text('Realizada')),
          ButtonSegment(value: false, label: Text('Não realizada')),
        ],
        selected: {_vm.realizada},
        showSelectedIcon: false,
        onSelectionChanged: _editavel ? (s) => setState(() => _vm.realizada = s.first) : null,
      ),
    ];

    final diario = <Widget>[
      if (_vm.realizada) ...[
        const SizedBox(height: Medidas.l),
        TextField(
          controller: _conteudo,
          focusNode: _focoConteudo,
          scrollPadding: _margemDoErro,
          enabled: _editavel,
          minLines: 2,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: 'O que foi trabalhado', errorText: _erroConteudo),
        ),
        const SizedBox(height: Medidas.m),
        TextField(
          controller: _observacoes,
          enabled: _editavel,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Observações (opcional)'),
        ),
      ] else ...[
        const SizedBox(height: Medidas.l),
        TextField(
          controller: _motivo,
          focusNode: _focoMotivo,
          scrollPadding: _margemDoErro,
          enabled: _editavel,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: 'Motivo (feriado, escola fechada…)', errorText: _erroMotivo),
        ),
      ],
    ];

    final salvar = _editavel ? FilledButton(onPressed: _salvar, child: const Text('Salvar aula')) : null;

    final tituloChamada = Row(children: [
      const Expanded(child: Text('Chamada', style: TextStyle(fontWeight: FontWeight.bold))),
      Text('${_vm.presentes} de ${_vm.alunos.length} presentes',
          style: const TextStyle(fontSize: Medidas.legenda, color: Cores.primaria, fontWeight: FontWeight.bold)),
    ]);
    final avisosChamada = <Widget>[
      if (_vm.registro == null && _vm.alunos.isNotEmpty) // a dica só vale para a chamada nova, com alunos
        const Text('Todos começam presentes. Desmarque quem faltou.', style: TextStyle(fontSize: Medidas.legenda, color: Cores.textoSecundario)),
      if (_vm.alunos.isEmpty)
        const Padding(
          padding: EdgeInsets.only(top: Medidas.s),
          child: Text('Turma sem alunos cadastrados. Peça ao coordenador para cadastrar, ou marque a aula como não realizada.',
              style: TextStyle(color: Cores.textoSecundario)),
        ),
    ];
    Widget linhaAluno(Aluno aluno) => CheckboxListTile(
          value: !_vm.ausentes.contains(aluno.id),
          onChanged: _editavel ? (v) => setState(() => _vm.alternarPresenca(aluno.id, v!)) : null,
          title: Text(aluno.nome),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          dense: false,
        );

    if (larga) {
      // Tela larga: diário e Salvar à esquerda, chamada à direita com rolagem própria.
      final largura = MediaQuery.sizeOf(context).width;
      final duasColunas = largura >= Medidas.chamadaEmDuasColunas;
      return Scaffold(
        appBar: AppBar(title: const Text('Aula')),
        body: SafeArea(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              width: (largura * 0.45).clamp(0, Medidas.larguraPainelLateral),
              child: ListView(padding: const EdgeInsets.all(Medidas.m), children: [
                ...cabecalho,
                ...diario,
                if (salvar != null) ...[const SizedBox(height: Medidas.m), salvar],
              ]),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: _vm.realizada
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(Medidas.m, Medidas.m, Medidas.m, 0),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        tituloChamada,
                        ...avisosChamada,
                        Expanded(
                          child: GridView.builder(
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: duasColunas ? 2 : 1, mainAxisExtent: Medidas.toqueMin + 8),
                            itemCount: _vm.alunos.length,
                            itemBuilder: (_, i) => linhaAluno(_vm.alunos[i]),
                          ),
                        ),
                      ]),
                    )
                  : const SizedBox.shrink(),
            ),
          ]),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Aula')),
      body: SafeArea(
        child: LarguraMaxima(
          largura: Medidas.larguraMaxFormulario,
          // Column, e não ListView: o ListView só monta o que está perto da tela, e o campo do
          // diário, depois da chamada, precisa existir para receber o foco quando dá erro.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Medidas.m),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ...cabecalho,
              if (_vm.realizada) ...[
                const SizedBox(height: Medidas.l),
                tituloChamada,
                ...avisosChamada,
                for (final aluno in _vm.alunos) linhaAluno(aluno),
              ],
              ...diario,
            ]),
          ),
        ),
      ),
      bottomNavigationBar: salvar == null
          ? null
          : SafeArea(child: Padding(padding: const EdgeInsets.all(Medidas.m), child: salvar)),
    );
  }
}
