import 'package:material_ui/material_ui.dart';

import '../dados/modelos.dart';
import '../dados/repositorio.dart';
import 'area.dart';
import 'comum.dart';

/// F1 Seleção de perfil. Simulação de login, sem senha.
class PerfilTela extends StatelessWidget {
  const PerfilTela({super.key});

  void _entrar(BuildContext context, Usuario usuario) =>
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => AreaTela(usuario: usuario)));

  /// Lista dos acadêmicos dos dados de exemplo. Um toque escolhe e entra (meta de 3 toques até a chamada).
  Future<void> _escolherAcademico(BuildContext context) async {
    final escolhido = await showDialog<Usuario>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Quem é você?'),
        children: [
          for (final a in Repositorio.academicos())
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, a),
              padding: const EdgeInsets.symmetric(horizontal: Medidas.l, vertical: 14),
              child: Text(a.nome, style: const TextStyle(fontSize: Medidas.corpo)),
            ),
        ],
      ),
    );
    if (escolhido != null && context.mounted) _entrar(context, escolhido);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Medidas.m),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: Medidas.larguraMaxConteudo),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.music_note, size: 56, color: Cores.primaria),
                    const SizedBox(height: Medidas.s),
                    const Text('Música nas Escolas',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: Medidas.titulo, fontWeight: FontWeight.bold, color: Cores.texto)),
                    const SizedBox(height: Medidas.s),
                    const Text('Agenda, chamada e diário de aula em um só lugar.',
                        textAlign: TextAlign.center, style: TextStyle(fontSize: Medidas.legenda, color: Cores.textoSecundario)),
                    const SizedBox(height: Medidas.l),
                    FilledButton(onPressed: () => _escolherAcademico(context), child: const Text('Entrar como Acadêmico')),
                    const SizedBox(height: Medidas.s),
                    OutlinedButton(
                      onPressed: () => _entrar(context, Repositorio.coordenador()),
                      child: const Text('Entrar como Coordenador'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
