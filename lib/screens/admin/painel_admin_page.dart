import 'package:barbearia_app/screens/admin/configuracoes_page.dart';
import 'package:barbearia_app/screens/admin/agenda_total_page.dart';
import 'package:barbearia_app/screens/admin/servicos_page.dart';
import 'package:barbearia_app/screens/auth/login_page.dart';
import 'package:barbearia_app/screens/gerenciar_usuarios_page.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PainelAdminPage extends StatefulWidget {
  const PainelAdminPage({super.key});

  @override
  State<PainelAdminPage> createState() => _PainelAdminPageState();
}

class _PainelAdminPageState extends State<PainelAdminPage> {
  double _faturamentoTotal = 0.0;
  int _quantidadeServicos = 0;
  bool _carregandoFinanceiro = true;

  @override
  void initState() {
    super.initState();
    _buscarFaturamentoReal();
  }

  Future<void> _buscarFaturamentoReal() async {
    setState(() => _carregandoFinanceiro = true);
    try {
      final data = await Supabase.instance.client
          .from('agendamentos')
          .select('preco')
          .eq('status', 'concluido');

      double total = 0;
      for (var item in data) {
        total += double.tryParse(item['preco'].toString()) ?? 0.0;
      }

      setState(() {
        _faturamentoTotal = total;
        _quantidadeServicos = data.length;
        _carregandoFinanceiro = false;
      });
    } catch (e) {
      debugPrint("Erro ao calcular faturamento: $e");
      setState(() => _carregandoFinanceiro = false);
    }
  }

  Future<void> _logout(BuildContext context) async {
    await Supabase.instance.client.auth.signOut();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        // ignore: use_build_context_synchronously
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('GERÊNCIA ADM'),
        backgroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.orange),
            onPressed: _buscarFaturamentoReal,
          ),
          IconButton(
            icon: const Icon(Icons.exit_to_app, color: Colors.red),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Sair"),
                  content: const Text(
                    "Deseja encerrar a sessão administrativa?",
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancelar"),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context); // Fecha o diálogo primeiro
                        _logout(context);
                      },
                      child: const Text(
                        "Sair",
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Resumo Financeiro",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 15),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Faturamento Total (Concluídos)",
                    style: TextStyle(
                      color: Colors.black54,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _carregandoFinanceiro
                      ? const CircularProgressIndicator(color: Colors.black)
                      : Text(
                          "R\$ ${_faturamentoTotal.toStringAsFixed(2)}",
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                  const SizedBox(height: 5),
                  Text(
                    "Total de $_quantidadeServicos serviços realizados",
                    // ignore: deprecated_member_use
                    style: TextStyle(color: Colors.black.withOpacity(0.6)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
            const Text(
              "Ações do Gestor",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 15),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 15,
              crossAxisSpacing: 15,
              children: [
                _buildMenuCard(
                  context,
                  title: "Gerenciar Equipe",
                  icon: Icons.people_alt,
                  color: Colors.blueAccent,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const GerenciarUsuariosPage(),
                    ),
                  ),
                ),
                _buildMenuCard(
                  context,
                  title: "Ver Agenda",
                  icon: Icons.calendar_month,
                  color: Colors.greenAccent,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AgendaTotalPage()),
                  ).then((_) => _buscarFaturamentoReal()),
                ),
                _buildMenuCard(
                  context,
                  title: "Serviços/Preços",
                  icon: Icons.content_cut,
                  color: Colors.purpleAccent,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ServicosPage()),
                  ),
                ),
                _buildMenuCard(
                  context,
                  title: "Configurações",
                  icon: Icons.settings,
                  color: Colors.orange,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ConfiguracoesPage(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(15),
          // ignore: deprecated_member_use
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
