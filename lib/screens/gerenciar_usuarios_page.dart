import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class GerenciarUsuariosPage extends StatefulWidget {
  const GerenciarUsuariosPage({super.key});

  @override
  State<GerenciarUsuariosPage> createState() => _GerenciarUsuariosPageState();
}

class _GerenciarUsuariosPageState extends State<GerenciarUsuariosPage> {
  final supabase = Supabase.instance.client;

  Future<void> _atualizarCargo(String userId, bool novoStatus) async {
    try {
      await supabase
          .from('perfis') // Tabela plural confirmada
          .update({'eh_barbeiro': novoStatus})
          .eq('id', userId);

      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              novoStatus ? "Barbeiro ativado!" : "Alterado para cliente",
            ),
            backgroundColor: novoStatus ? Colors.green : Colors.orange,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      debugPrint("Erro ao atualizar: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Erro: Sem permissão para atualizar (Update Policy)"),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text(
          "GERENCIAR EQUIPE",
          style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: supabase.from('perfis').select('*').order('nome'),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.orange),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Erro: ${snapshot.error}",
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          final usuarios = snapshot.data ?? [];

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: usuarios.length,
            itemBuilder: (context, index) {
              final user = usuarios[index];
              final bool ehBarbeiro = user['eh_barbeiro'] ?? false;

              // Tenta buscar o nome em várias colunas possíveis
              final String nome =
                  user['nome'] ?? user['full_name'] ?? 'Usuário ${index + 1}';

              return Card(
                color: const Color(0xFF1E1E1E),
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: ehBarbeiro
                        ? Colors.orange
                        : Colors.grey[800],
                    child: Icon(
                      ehBarbeiro ? Icons.cut : Icons.person,
                      color: ehBarbeiro ? Colors.black : Colors.white70,
                    ),
                  ),
                  title: Text(
                    nome,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    ehBarbeiro ? "Barbeiro" : "Cliente",
                    style: TextStyle(
                      color: ehBarbeiro ? Colors.orange : Colors.grey,
                    ),
                  ),
                  trailing: Switch(
                    // ignore: deprecated_member_use
                    activeColor: Colors.orange,
                    value: ehBarbeiro,
                    onChanged: (value) => _atualizarCargo(user['id'], value),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
