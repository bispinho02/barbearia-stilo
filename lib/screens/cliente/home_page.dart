import 'package:barbearia_app/screens/barbeiro/painel_barbeiro_page.dart';
import 'package:barbearia_app/screens/cliente/meus_agendamentos_page.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'agendamento_page.dart';
import '../auth/login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final supabase = Supabase.instance.client;
  String _userRole = 'cliente'; // Variável agora dentro do State

  @override
  void initState() {
    super.initState();
    _buscarCargoUsuario(); // Agora vai funcionar corretamente
  }

  Future<void> _buscarCargoUsuario() async {
    final user = supabase.auth.currentUser;
    if (user != null) {
      try {
        final data = await supabase
            .from('perfis')
            .select('role')
            .eq('id', user.id)
            .single();

        if (mounted) {
          setState(() {
            _userRole = data['role'] ?? 'cliente';
          });
        }
      } catch (e) {
        debugPrint("Erro ao buscar perfil: $e");
      }
    }
  }

  Future<void> _fazerLogout() async {
    await supabase.auth.signOut();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Barbearia Estilo'), centerTitle: true),
      drawer: Drawer(
        child: Column(
          // Trocado ListView por Column para usar Spacer
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.orange),
              child: Center(
                child: Text(
                  'Menu de Opções',
                  style: TextStyle(color: Colors.white, fontSize: 24),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Meus Agendamentos'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MeusAgendamentosPage(),
                  ),
                );
              },
            ),

            // FILTRO DE PERFIL: Só mostra se não for cliente comum
            if (_userRole == 'barbeiro' || _userRole == 'admin')
              ListTile(
                leading: const Icon(
                  Icons.admin_panel_settings,
                  color: Colors.blue,
                ),
                title: const Text('Painel Administrativo'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PainelBarbeiroPage(),
                    ),
                  );
                },
              ),

            const Spacer(), // Agora funciona porque o pai é uma Column
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text(
                'Sair da Conta',
                style: TextStyle(color: Colors.red),
              ),
              onTap: _fazerLogout,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      body: FutureBuilder(
        future: supabase.from('servicos').select(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.orange),
            );
          }

          final servicos = snapshot.data as List<dynamic>;

          return ListView.builder(
            itemCount: servicos.length,
            itemBuilder: (context, index) {
              final servico = servicos[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: const Icon(Icons.content_cut, color: Colors.orange),
                  title: Text(
                    servico['nome'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('Preço: R\$ ${servico['preco']}'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AgendamentoPage(servico: servico),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
