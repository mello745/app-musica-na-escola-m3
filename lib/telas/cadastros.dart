import 'package:material_ui/material_ui.dart';

import '../dados/datas.dart';
import '../logica/cadastros.dart';
import 'comum.dart';
import 'formularios.dart';

/// Aba Cadastros do coordenador: escolhe o que cadastrar. Os alunos ficam dentro de cada turma.
class CadastrosTela extends StatefulWidget {
  const CadastrosTela({super.key});

  @override
  State<CadastrosTela> createState() => _CadastrosTelaState();
}

class _CadastrosTelaState extends State<CadastrosTela> {
  @override
  Widget build(BuildContext context) {
    final vm = CadastrosViewModel();
    final ativos = {
      TipoCadastro.escolas: vm.escolas().map((e) => e.ativa).toList(),
      TipoCadastro.turmas: vm.turmas().map((t) => t.ativa).toList(),
      TipoCadastro.academicos: vm.academicos().map((u) => u.ativo).toList(),
      TipoCadastro.instrumentos: vm.instrumentos().map((i) => i.ativo).toList(),
    };
    const dicas = {
      TipoCadastro.escolas: 'Nome, rede, endereço e contato',
      TipoCadastro.turmas: 'Escola, modalidade, horário, acadêmico e alunos',
      TipoCadastro.academicos: 'Nome, e-mail e período no curso',
      TipoCadastro.instrumentos: 'Acervo, estado e com quem está',
    };
    return ListaDeCartoes(itens: [
      for (final tipo in TipoCadastro.values)
        Cartao(
          titulo: tipo.titulo,
          subtitulo: dicas[tipo],
          detalhes: '${ativos[tipo]!.where((a) => a).length} ativos de ${ativos[tipo]!.length}',
          aoTocar: () async {
            await abrir(context, ListaCadastroTela(tipo: tipo));
            setState(() {});
          },
        ),
    ]);
  }
}

/// Lista de escolas, turmas, acadêmicos ou instrumentos. Inativos aparecem no fim, marcados.
class ListaCadastroTela extends StatefulWidget {
  const ListaCadastroTela({super.key, required this.tipo});

  final TipoCadastro tipo;

  @override
  State<ListaCadastroTela> createState() => _ListaCadastroTelaState();
}

class _ListaCadastroTelaState extends State<ListaCadastroTela> {
  final _vm = CadastrosViewModel();

  Future<void> _abrir(int id) async {
    await abrir(context, switch (widget.tipo) {
      TipoCadastro.escolas => EscolaForm(id: id),
      TipoCadastro.turmas => TurmaForm(id: id),
      TipoCadastro.academicos => AcademicoForm(id: id),
      TipoCadastro.instrumentos => InstrumentoForm(id: id),
    });
    setState(() {});
  }

  List<Cartao> _itens() {
    final dia = hoje();
    Cartao cartao(int id, String titulo, String subtitulo, bool ativo) =>
        Cartao(titulo: titulo, subtitulo: subtitulo, inativo: !ativo, aoTocar: () => _abrir(id));
    return switch (widget.tipo) {
      TipoCadastro.escolas => [
          for (final e in _vm.escolas()) cartao(e.id, e.nome, [e.rede.rotulo, if (e.endereco.isNotEmpty) e.endereco].join(' · '), e.ativa),
        ],
      TipoCadastro.academicos => [
          for (final u in _vm.academicos()) cartao(u.id, u.nome, '${u.email} · ${u.periodo ?? 0}º período', u.ativo),
        ],
      TipoCadastro.turmas => [
          for (final t in _vm.turmas())
            cartao(
              t.id,
              t.titulo,
              [
                ?_nomeEscola(t.escolaId),
                '${nomeCurtoDoDia(t.diaSemana)} ${t.horaInicio}',
                ?_nomeUsuario(t.academicoId),
              ].join(' · '),
              t.ativa,
            ),
        ],
      TipoCadastro.instrumentos => [
          for (final i in _vm.instrumentos(dia))
            cartao(
              i.id,
              '${i.tipo} · ${i.patrimonio}',
              [
                (i.escolaId == null ? null : _nomeEscola(i.escolaId!)) ?? 'Sede do projeto',
                i.estado.rotulo,
                if (i.responsavelId != null)
                  i.atrasado(dia)
                      ? 'Com ${_nomeUsuario(i.responsavelId!)}, ATRASADO desde ${i.devolucao?.formatada}'
                      : 'Com ${_nomeUsuario(i.responsavelId!)} até ${i.devolucao?.formatada}',
              ].join(' · '),
              i.ativo,
            ),
        ],
    };
  }

  String? _nomeEscola(int id) => _vm.escolas().where((e) => e.id == id).firstOrNull?.nome;
  String? _nomeUsuario(int id) => _vm.academicos().where((u) => u.id == id).firstOrNull?.nome;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.tipo.titulo)),
        body: ListaDeCartoes(itens: _itens(), vazio: 'Nada cadastrado ainda', espacoFinal: Medidas.espacoFab),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _abrir(0),
          icon: const Icon(Icons.add),
          label: const Text('Novo'),
        ),
      );
}
