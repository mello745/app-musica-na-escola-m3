import 'package:material_ui/material_ui.dart';

import '../dados/datas.dart';
import '../dados/modelos.dart';
import '../dados/repositorio.dart';
import '../logica/cadastros.dart';
import 'comum.dart';

// Formulários de cadastro (F7 e F9). Id 0 = novo. Nada é apagado: o interruptor "Ativo" desativa (RN8).

/// Esqueleto dos formulários: campos rolando, largura limitada em tablet e o botão Salvar fixo embaixo.
class _Formulario extends StatelessWidget {
  const _Formulario({required this.titulo, required this.campos, required this.aoSalvar});

  final String titulo;
  final List<Widget> campos;
  final VoidCallback aoSalvar;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(titulo)),
        body: SafeArea(
          child: LarguraMaxima(
            largura: Medidas.larguraMaxFormulario,
            child: ListView(
              padding: const EdgeInsets.all(Medidas.m),
              children: [for (final c in campos) Padding(padding: const EdgeInsets.only(bottom: Medidas.m), child: c)],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(Medidas.m),
            child: FilledButton(onPressed: aoSalvar, child: const Text('Salvar')),
          ),
        ),
      );
}

/// Mostra o erro no campo certo, ou confirma e volta para a lista.
mixin _Concluir<T extends StatefulWidget> on State<T> {
  ErroCampo? erro;

  String? erroDe(String campo) => erro?.campo == campo ? erro!.mensagem : null;

  void concluir(ErroCampo? resultado) {
    setState(() => erro = resultado);
    if (resultado == null) {
      avisar(context, 'Salvo');
      Navigator.of(context).pop();
    }
  }
}

Widget _campoAtivo(bool valor, ValueChanged<bool> aoMudar) => SwitchListTile(
      value: valor,
      onChanged: aoMudar,
      contentPadding: EdgeInsets.zero,
      title: const Text('Ativo'),
      subtitle: const Text('Desligue para desativar sem apagar o histórico'),
    );

List<(int, String)> _comInativos<E>(List<E> itens, int Function(E) id, String Function(E) nome, bool Function(E) ativo) =>
    [for (final e in itens) (id(e), ativo(e) ? nome(e) : '${nome(e)} (inativo)')];

class EscolaForm extends StatefulWidget {
  const EscolaForm({super.key, required this.id});

  final int id;

  @override
  State<EscolaForm> createState() => _EscolaFormState();
}

class _EscolaFormState extends State<EscolaForm> with _Concluir {
  late final _escola = Repositorio.escola(widget.id);
  late final _nome = TextEditingController(text: _escola?.nome);
  late final _endereco = TextEditingController(text: _escola?.endereco);
  late final _contato = TextEditingController(text: _escola?.contato);
  late Rede? _rede = _escola?.rede;
  late bool _ativa = _escola?.ativa ?? true;

  @override
  Widget build(BuildContext context) => _Formulario(
        titulo: 'Escola',
        aoSalvar: () => concluir(CadastrosViewModel()
            .salvarEscola(widget.id, _nome.text, _rede, _endereco.text, _contato.text, _ativa)),
        campos: [
          TextField(controller: _nome, decoration: InputDecoration(labelText: 'Nome', errorText: erroDe('nome'))),
          Escolha(
            rotulo: 'Rede',
            opcoes: [for (final r in Rede.values) (r.index, r.rotulo)],
            valor: _rede?.index,
            erro: erroDe('rede'),
            aoEscolher: (i) => setState(() => _rede = Rede.values[i]),
          ),
          TextField(controller: _endereco, decoration: const InputDecoration(labelText: 'Endereço')),
          TextField(
            controller: _contato,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Contato (telefone)'),
          ),
          _campoAtivo(_ativa, (v) => setState(() => _ativa = v)),
        ],
      );
}

class AcademicoForm extends StatefulWidget {
  const AcademicoForm({super.key, required this.id});

  final int id;

  @override
  State<AcademicoForm> createState() => _AcademicoFormState();
}

class _AcademicoFormState extends State<AcademicoForm> with _Concluir {
  late final _usuario = Repositorio.usuario(widget.id);
  late final _nome = TextEditingController(text: _usuario?.nome);
  late final _email = TextEditingController(text: _usuario?.email);
  late final _periodo = TextEditingController(text: _usuario?.periodo?.toString());
  late bool _ativo = _usuario?.ativo ?? true;

  @override
  Widget build(BuildContext context) => _Formulario(
        titulo: 'Acadêmico',
        aoSalvar: () => concluir(
            CadastrosViewModel().salvarAcademico(widget.id, _nome.text, _email.text, _periodo.text, _ativo)),
        campos: [
          TextField(controller: _nome, decoration: InputDecoration(labelText: 'Nome', errorText: erroDe('nome'))),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(labelText: 'E-mail', errorText: erroDe('email')),
          ),
          TextField(
            controller: _periodo,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: 'Período no curso', errorText: erroDe('periodo')),
          ),
          _campoAtivo(_ativo, (v) => setState(() => _ativo = v)),
        ],
      );
}

/// Campo que abre o relógio (hh:mm, 24 h) ao tocar.
class _CampoHora extends StatelessWidget {
  const _CampoHora({required this.rotulo, required this.controle, this.erro});

  final String rotulo;
  final TextEditingController controle;
  final String? erro;

  @override
  Widget build(BuildContext context) => TextField(
        controller: controle,
        readOnly: true,
        decoration: InputDecoration(labelText: rotulo, errorText: erro, suffixIcon: const Icon(Icons.schedule)),
        onTap: () async {
          final atual = Hora.ler(controle.text) ?? const Hora(8, 0);
          final escolhida = await showTimePicker(
            context: context,
            helpText: rotulo,
            initialTime: TimeOfDay(hour: atual.h, minute: atual.m),
            builder: (context, filho) =>
                MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: filho!),
          );
          if (escolhida != null) controle.text = Hora(escolhida.hour, escolhida.minute).toString();
        },
      );
}

/// Campo que abre o calendário ao tocar (dd/MM/yyyy). [soPassado] bloqueia datas futuras.
class _CampoData extends StatelessWidget {
  const _CampoData({required this.rotulo, required this.controle, this.erro, this.soPassado = false});

  final String rotulo;
  final TextEditingController controle;
  final String? erro;
  final bool soPassado;

  @override
  Widget build(BuildContext context) => TextField(
        controller: controle,
        readOnly: true,
        decoration: InputDecoration(labelText: rotulo, errorText: erro, suffixIcon: const Icon(Icons.event)),
        onTap: () async {
          final dia = hoje();
          final ultimo = soPassado ? dia : DateTime(dia.year + 5);
          var atual = lerData(controle.text) ?? dia;
          if (atual.isAfter(ultimo)) atual = ultimo;
          final escolhida = await showDatePicker(
            context: context,
            helpText: rotulo,
            initialDate: atual,
            firstDate: DateTime(2000),
            lastDate: ultimo,
          );
          if (escolhida != null) controle.text = escolhida.formatada;
        },
      );
}

/// Cadastro e edição de turma. Os alunos são cadastrados na tela "Alunos da turma".
class TurmaForm extends StatefulWidget {
  const TurmaForm({super.key, required this.id});

  final int id;

  @override
  State<TurmaForm> createState() => _TurmaFormState();
}

class _TurmaFormState extends State<TurmaForm> with _Concluir {
  final _vm = CadastrosViewModel();
  late final _turma = Repositorio.turma(widget.id);
  late final _inicio = TextEditingController(text: _turma?.horaInicio.toString());
  late final _fim = TextEditingController(text: _turma?.horaFim.toString());
  late int? _escola = _turma?.escolaId;
  late Modalidade? _modalidade = _turma?.modalidade;
  late Etapa? _etapa = _turma?.etapa;
  late int? _dia = _turma?.diaSemana;
  late int? _academico = _turma?.academicoId;
  late bool _ativa = _turma?.ativa ?? true;

  @override
  Widget build(BuildContext context) {
    final turma = _turma;
    return _Formulario(
      titulo: 'Turma',
      aoSalvar: () => concluir(_vm.salvarTurma(
          widget.id, _escola, _modalidade, _etapa, _dia, _inicio.text, _fim.text, _academico, _ativa)),
      campos: [
        Escolha(
          rotulo: 'Escola',
          opcoes: _comInativos(_vm.escolas(), (e) => e.id, (e) => e.nome, (e) => e.ativa),
          valor: _escola,
          erro: erroDe('escola'),
          aoEscolher: (v) => setState(() => _escola = v),
        ),
        Escolha(
          rotulo: 'Modalidade',
          opcoes: [for (final m in Modalidade.values) (m.index, m.rotulo)],
          valor: _modalidade?.index,
          erro: erroDe('modalidade'),
          aoEscolher: (v) => setState(() => _modalidade = Modalidade.values[v]),
        ),
        Escolha(
          rotulo: 'Etapa',
          opcoes: [for (final e in Etapa.values) (e.index, e.rotulo)],
          valor: _etapa?.index,
          erro: erroDe('etapa'),
          aoEscolher: (v) => setState(() => _etapa = Etapa.values[v]),
        ),
        Escolha(
          rotulo: 'Dia da semana',
          opcoes: [for (var d = DateTime.monday; d <= DateTime.saturday; d++) (d, maiuscula(nomeDoDia(d)))],
          valor: _dia,
          erro: erroDe('dia'),
          aoEscolher: (v) => setState(() => _dia = v),
        ),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _CampoHora(rotulo: 'Início', controle: _inicio, erro: erroDe('inicio'))),
          const SizedBox(width: Medidas.m),
          Expanded(child: _CampoHora(rotulo: 'Fim', controle: _fim, erro: erroDe('fim'))),
        ]),
        Escolha(
          rotulo: 'Acadêmico responsável',
          opcoes: _comInativos(_vm.academicos(), (u) => u.id, (u) => u.nome, (u) => u.ativo),
          valor: _academico,
          erro: erroDe('academico'),
          aoEscolher: (v) => setState(() => _academico = v),
        ),
        _campoAtivo(_ativa, (v) => setState(() => _ativa = v)),
        // Alunos só depois que a turma existe.
        if (turma != null)
          OutlinedButton.icon(
            icon: const Icon(Icons.groups_outlined),
            label: Text('Alunos da turma (${_vm.alunos(turma.id).where((a) => a.ativo).length})'),
            onPressed: () async {
              await abrir(context, AlunosTela(turma: turma));
              setState(() {});
            },
          ),
      ],
    );
  }
}

/// F9: cadastro e edição de instrumento. "Com quem está" mostra as datas só quando há alguém.
class InstrumentoForm extends StatefulWidget {
  const InstrumentoForm({super.key, required this.id});

  final int id;

  @override
  State<InstrumentoForm> createState() => _InstrumentoFormState();
}

class _InstrumentoFormState extends State<InstrumentoForm> with _Concluir {
  final _vm = CadastrosViewModel();
  late final _instrumento = Repositorio.instrumento(widget.id);
  late final _tipo = TextEditingController(text: _instrumento?.tipo);
  late final _patrimonio = TextEditingController(text: _instrumento?.patrimonio);
  late final _saida = TextEditingController(text: _instrumento?.saida?.formatada);
  late final _devolucao = TextEditingController(text: _instrumento?.devolucao?.formatada);
  late int? _local = _instrumento == null ? null : _instrumento.escolaId ?? 0;
  late EstadoInstrumento? _estado = _instrumento?.estado;
  late int _responsavel = _instrumento?.responsavelId ?? 0;
  late bool _ativo = _instrumento?.ativo ?? true;

  @override
  Widget build(BuildContext context) => _Formulario(
        titulo: 'Instrumento',
        aoSalvar: () => concluir(_vm.salvarInstrumento(widget.id, _tipo.text, _patrimonio.text, _local, _estado,
            _responsavel, _saida.text, _devolucao.text, _ativo)),
        campos: [
          TextField(
            controller: _tipo,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: 'Tipo (ex.: Flauta doce, Violão)', errorText: erroDe('tipo')),
          ),
          TextField(
            controller: _patrimonio,
            decoration: InputDecoration(labelText: 'Nº de patrimônio', errorText: erroDe('patrimonio')),
          ),
          Escolha(
            rotulo: 'Onde fica',
            opcoes: [(0, 'Sede do projeto'), ..._comInativos(_vm.escolas(), (e) => e.id, (e) => e.nome, (e) => e.ativa)],
            valor: _local,
            erro: erroDe('local'),
            aoEscolher: (v) => setState(() => _local = v),
          ),
          Escolha(
            rotulo: 'Estado',
            opcoes: [for (final e in EstadoInstrumento.values) (e.index, e.rotulo)],
            valor: _estado?.index,
            erro: erroDe('estado'),
            aoEscolher: (v) => setState(() => _estado = EstadoInstrumento.values[v]),
          ),
          Escolha(
            rotulo: 'Com quem está',
            opcoes: [
              (0, 'Ninguém (está no local)'),
              for (final u in _vm.academicos().where((u) => u.ativo)) (u.id, u.nome),
            ],
            valor: _responsavel,
            aoEscolher: (v) => setState(() => _responsavel = v),
          ),
          if (_responsavel != 0) ...[
            _CampoData(rotulo: 'Data de saída', controle: _saida, erro: erroDe('saida'), soPassado: true),
            _CampoData(rotulo: 'Devolução prevista', controle: _devolucao, erro: erroDe('devolucao')),
          ],
          _campoAtivo(_ativo, (v) => setState(() => _ativo = v)),
        ],
      );
}

/// Alunos da turma: adicionar pelo nome e ativar/desativar. As mudanças valem na hora.
class AlunosTela extends StatefulWidget {
  const AlunosTela({super.key, required this.turma});

  final Turma turma;

  @override
  State<AlunosTela> createState() => _AlunosTelaState();
}

class _AlunosTelaState extends State<AlunosTela> {
  final _vm = CadastrosViewModel();
  final _nome = TextEditingController();
  String? _erro;

  void _adicionar() {
    final erro = _vm.adicionarAluno(widget.turma.id, _nome.text);
    setState(() => _erro = erro?.mensagem);
    if (erro == null) _nome.clear();
  }

  @override
  Widget build(BuildContext context) {
    final alunos = _vm.alunos(widget.turma.id);
    return Scaffold(
      appBar: AppBar(title: Text(widget.turma.titulo)),
      body: SafeArea(
        child: LarguraMaxima(
          largura: Medidas.larguraMaxFormulario,
          child: ListView(
            padding: const EdgeInsets.all(Medidas.m),
            children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: TextField(
                    controller: _nome,
                    textCapitalization: TextCapitalization.words,
                    onSubmitted: (_) => _adicionar(),
                    decoration: InputDecoration(labelText: 'Nome do aluno', errorText: _erro),
                  ),
                ),
                const SizedBox(width: Medidas.s),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: FilledButton(onPressed: _adicionar, child: const Text('Adicionar')),
                ),
              ]),
              const SizedBox(height: Medidas.m),
              Text(
                '${alunos.where((a) => a.ativo).length} ativos de ${alunos.length}. '
                'Desligue para desativar: o aluno sai da chamada, mas fica no histórico.',
                style: const TextStyle(fontSize: Medidas.legenda, color: Cores.textoSecundario),
              ),
              if (alunos.isEmpty)
                const Padding(padding: EdgeInsets.only(top: Medidas.m), child: Text('Nenhum aluno nesta turma')),
              for (final aluno in alunos)
                SwitchListTile(
                  value: aluno.ativo,
                  title: Text(aluno.nome),
                  contentPadding: EdgeInsets.zero,
                  onChanged: (ativo) => setState(() => _vm.alterarAtivoAluno(aluno, ativo)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
