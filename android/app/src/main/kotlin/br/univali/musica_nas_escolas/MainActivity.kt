package br.univali.musica_nas_escolas

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Canal usado pelo Relatório (lib/telas/relatorio.dart) para abrir o "Compartilhar" do Android.
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "musicanasescolas/compartilhar")
            .setMethodCallHandler { call, result ->
                val envio = Intent(Intent.ACTION_SEND).setType("text/plain")
                    .putExtra(Intent.EXTRA_SUBJECT, call.argument<String>("assunto"))
                    .putExtra(Intent.EXTRA_TEXT, call.argument<String>("texto"))
                startActivity(Intent.createChooser(envio, call.argument<String>("titulo")))
                result.success(null)
            }
    }
}
