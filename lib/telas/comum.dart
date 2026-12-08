import 'package:material_ui/material_ui.dart';

// Paleta, medidas e peças repetidas entre as telas (seção 3.3 do planejamento). Nenhuma tela define cor "na mão".

abstract final class Cores {
  static const primaria = Color(0xFF005C6A);
  static const primariaClara = Color(0xFFD3EBEE);
  static const texto = Color(0xFF333333);
  static const textoSecundario = Color(0xFF6B6B6B);
  static const fundo = Color(0xFFFFFFFF);
  static const cartao = Color(0xFFF5F7F7);
  static const divisor = Color(0xFFEDEDED);
  static const realizada = Color(0xFF2E7D32);
  static const pendente = Color(0xFF6B6B6B); // cinza com contraste suficiente sobre o cartão (RNF5)
  static const erro = Color(0xFFC62828);
}

/// Grade de 8 dp, tamanhos de texto e larguras de tela.
abstract final class Medidas {
  static const s = 8.0;
  static const m = 16.0;
  static const l = 24.0;
  static const toqueMin = 48.0;
  static const larguraMaxConteudo = 480.0;
  static const larguraMaxFormulario = 640.0;
  static const espacoFab = 88.0; // o botão "Novo" não cobre o último item
  static const larguraPainelLateral = 340.0;
  static const titulo = 22.0;
  static const corpo = 16.0;
  static const legenda = 14.0;

  /// A partir daqui: celular deitado ou tablet (abas na lateral, listas em 2 colunas, telas em 2 painéis).
  static const telaLarga = 600.0;

  /// A chamada só vai para 2 colunas quando os nomes compridos cabem sem quebrar.
  static const chamadaEmDuasColunas = 720.0;
}

ThemeData criarTema() {
  final cores = ColorScheme.fromSeed(seedColor: Cores.primaria).copyWith(
    primary: Cores.primaria,
    onPrimary: Cores.fundo,
    secondaryContainer: Cores.primariaClara,
    onSecondaryContainer: Cores.primaria,
    surface: Cores.fundo,
    onSurface: Cores.texto,
    error: Cores.erro,
  );
  const tamanhoBotao = Size(64, Medidas.toqueMin);
  return ThemeData(
    colorScheme: cores,
    scaffoldBackgroundColor: Cores.fundo,
    dividerColor: Cores.divisor,
    textTheme: const TextTheme(
      bodyLarge: TextStyle(fontSize: Medidas.corpo, color: Cores.texto),
      bodyMedium: TextStyle(fontSize: Medidas.corpo, color: Cores.texto),
      bodySmall: TextStyle(fontSize: Medidas.legenda, color: Cores.textoSecundario),
    ),
    appBarTheme: const AppBarTheme(backgroundColor: Cores.fundo, foregroundColor: Cores.texto, centerTitle: false),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: tamanhoBotao)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(minimumSize: tamanhoBotao)),
    inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

bool telaLarga(BuildContext context) => MediaQuery.sizeOf(context).width >= Medidas.telaLarga;

/// Abre uma tela por cima e espera ela fechar (a tela de baixo recarrega depois, como no onResume).
Future<T?> abrir<T>(BuildContext context, Widget tela) =>
    Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => tela));

void avisar(BuildContext context, String mensagem, {bool longo = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mensagem), duration: Duration(seconds: longo ? 5 : 2)));
}

/// Centraliza e limita a largura em tablets (regra 3.5), para as linhas não ficarem compridas demais.
class LarguraMaxima extends StatelessWidget {
  const LarguraMaxima({super.key, this.largura = Medidas.larguraMaxConteudo, required this.child});

  final double largura;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Align(alignment: Alignment.topCenter, child: ConstrainedBox(constraints: BoxConstraints(maxWidth: largura), child: child));
}

/// Cartão de lista: título, subtítulo e detalhes. Com [aoTocar] vira botão; [inativo] deixa apagado e marcado.
class Cartao extends StatelessWidget {
  const Cartao({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.detalhes,
    this.aoTocar,
    this.inativo = false,
    this.conteudo,
    this.detalhesComoTexto = false,
  });

  final String titulo;
  final String? subtitulo;
  final String? detalhes;
  final VoidCallback? aoTocar;
  final bool inativo;

  /// Parte extra no fim do cartão (o botão do cartão de aula, por exemplo).
  final Widget? conteudo;

  /// Seções do Relatório e do Painel: os detalhes ficam no tamanho de leitura, não de legenda.
  final bool detalhesComoTexto;

  @override
  Widget build(BuildContext context) {
    final card = Card(
      color: Cores.cartao,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.all(Medidas.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(titulo, style: const TextStyle(fontSize: Medidas.corpo, fontWeight: FontWeight.bold, color: Cores.texto)),
              if (subtitulo case final s? when s.isNotEmpty)
                Padding(padding: const EdgeInsets.only(top: 4), child: Text(s, style: const TextStyle(fontSize: Medidas.legenda, color: Cores.textoSecundario))),
              if (inativo)
                const Padding(padding: EdgeInsets.only(top: 4), child: Text('Inativo', style: TextStyle(fontSize: Medidas.legenda, color: Cores.textoSecundario, fontWeight: FontWeight.bold))),
              if (detalhes case final d? when d.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: Medidas.s),
                  child: Text(d,
                      style: detalhesComoTexto
                          ? const TextStyle(fontSize: Medidas.corpo, color: Cores.texto, height: 1.4)
                          : const TextStyle(fontSize: Medidas.legenda, color: Cores.primaria, fontWeight: FontWeight.bold)),
                ),
              ?conteudo,
            ],
          ),
        ),
      ),
    );
    return inativo ? Opacity(opacity: 0.6, child: card) : card;
  }
}

/// Lista de cartões: 1 coluna no celular em pé, 2 em telas largas. [cheios] ocupam a linha toda (cabeçalhos de dia).
class ListaDeCartoes extends StatelessWidget {
  const ListaDeCartoes({super.key, required this.itens, this.cheios = const {}, this.vazio, this.espacoFinal = 0});

  final List<Widget> itens;
  final Set<int> cheios;
  final String? vazio;
  final double espacoFinal;

  @override
  Widget build(BuildContext context) {
    if (itens.isEmpty && vazio != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Medidas.l),
          child: Text(vazio!, textAlign: TextAlign.center, style: const TextStyle(fontSize: Medidas.corpo, color: Cores.textoSecundario)),
        ),
      );
    }
    return LayoutBuilder(builder: (context, limites) {
      final largura = limites.maxWidth - 2 * Medidas.m;
      final colunas = limites.maxWidth >= Medidas.telaLarga ? 2 : 1;
      final meia = (largura - Medidas.s * (colunas - 1)) / colunas;
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(Medidas.m, Medidas.m, Medidas.m, Medidas.m + espacoFinal),
        child: Wrap(
          spacing: Medidas.s,
          runSpacing: Medidas.s,
          children: [
            for (var i = 0; i < itens.length; i++) SizedBox(width: cheios.contains(i) ? largura : meia, child: itens[i]),
          ],
        ),
      );
    });
  }
}

/// Lista suspensa que devolve o id da opção escolhida.
class Escolha extends StatelessWidget {
  const Escolha({super.key, required this.rotulo, required this.opcoes, required this.valor, required this.aoEscolher, this.erro, this.ativo = true});

  final String rotulo;
  final List<(int, String)> opcoes;
  final int? valor;
  final ValueChanged<int> aoEscolher;
  final String? erro;
  final bool ativo;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<int>(
        // A chave muda com o valor, para o campo mostrar a escolha que veio de fora (ex.: ao editar).
        key: ValueKey('$rotulo$valor'),
        initialValue: opcoes.any((o) => o.$1 == valor) ? valor : null,
        isExpanded: true,
        decoration: InputDecoration(labelText: rotulo, errorText: erro),
        items: [for (final (id, texto) in opcoes) DropdownMenuItem(value: id, child: Text(texto, overflow: TextOverflow.ellipsis))],
        onChanged: ativo ? (v) => aoEscolher(v!) : null,
        // Tira o foco do campo de texto antes de abrir a lista; senão o teclado volta ao escolher e cobre o Salvar.
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      );
}
