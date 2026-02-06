import 'package:barbearia_app/screens/admin/painel_admin_page.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../cliente/home_page.dart';
import '../barbeiro/painel_barbeiro_page.dart';

class AuthCheck extends StatefulWidget {
  const AuthCheck({super.key});

  @override
  State<AuthCheck> createState() => _AuthCheckState();
}

class _AuthCheckState extends State<AuthCheck> {
  @override
  void initState() {
    super.initState();
    _verificarPerfil();
  }

  Future<void> _verificarPerfil() async {
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      // Se não tem usuário, manda pro Login
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    // Busca o cargo na tabela perfis
    final data = await Supabase.instance.client
        .from('perfis')
        .select('role')
        .eq('id', user.id)
        .single();

    String role = data['role'] ?? 'cliente';

    // --- COLOQUE O PRINT AQUI ---
    print("DEBUG: O cargo encontrado no banco foi: $role");
    // ----------------------------

    if (mounted) {
      if (role == 'admin') {
        // NOVO: Se for admin, vai para a tela de Admin
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const PainelAdminPage()),
        );
      } else if (role == 'barbeiro') {
        // Se for apenas barbeiro, vai para o painel de cortes
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const PainelBarbeiroPage()),
        );
      } else {
        // Se for cliente, vai para a home normal
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
