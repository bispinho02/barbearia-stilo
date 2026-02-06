import 'package:url_launcher/url_launcher.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LinkUtils {
  static Future<void> abrirWhatsapp() async {
    final supabase = Supabase.instance.client;

    try {
      // 1. Busca o telefone atualizado no banco
      final data = await supabase.from('barbearia').select('telefone').single();
      String telefone = data['telefone'].replaceAll(RegExp(r'[^0-9]'), '');

      // 2. Cria o link
      final String mensagem = Uri.encodeComponent(
        "Olá! Gostaria de agendar um horário.",
      );
      final Uri url = Uri.parse("https://wa.me/55$telefone?text=$mensagem");

      // 3. Abre o app externo
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      print("Erro ao abrir WhatsApp: $e");
    }
  }
}
