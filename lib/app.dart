import 'package:material_ui/material_ui.dart';

import 'telas/comum.dart';
import 'telas/perfil.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Música nas Escolas',
        debugShowCheckedModeBanner: false,
        theme: criarTema(),
        // Calendário, relógio e botões do sistema em português (RNF8).
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const PerfilTela(),
      );
}
