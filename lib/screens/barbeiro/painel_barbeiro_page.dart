import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class PainelBarbeiroPage extends StatelessWidget {
  const PainelBarbeiroPage({super.key});

  // Função para atualizar o status (concluído/cancelado)
  Future<void> _atualizarStatus(
    BuildContext context,
    dynamic id,
    String novoStatus,
  ) async {
    try {
      await Supabase.instance.client
          .from('agendamentos')
          .update({'status': novoStatus})
          .eq('id', id);

      if (context.mounted) {
        Navigator.pop(context); // Fecha o menu de opções
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Agendamento $novoStatus!'),
            backgroundColor: novoStatus == 'concluido'
                ? Colors.green
                : Colors.red,
          ),
        );
      }
    } catch (e) {
      debugPrint("Erro ao atualizar: $e");
    }
  }

  // Abre o menu ao tocar no cliente
  void _mostrarOpcoesStatus(BuildContext context, dynamic id, String nome) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Wrap(
            children: [
              ListTile(
                title: Text(
                  'O corte de $nome foi realizado?',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 30,
                ),
                title: const Text(
                  'SIM, CONCLUÍDO',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: const Text('O serviço foi finalizado com sucesso.'),
                onTap: () => _atualizarStatus(context, id, 'concluido'),
              ),
              ListTile(
                leading: const Icon(Icons.cancel, color: Colors.red, size: 30),
                title: const Text(
                  'NÃO REALIZADO',
                  style: TextStyle(color: Colors.red),
                ),
                subtitle: const Text('O cliente faltou ou cancelou.'),
                onTap: () => _atualizarStatus(context, id, 'cancelado'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Future<void> _fazerLogout(BuildContext context) async {
    await Supabase.instance.client.auth.signOut();
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  void _confirmarSair(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair do Sistema'),
        content: const Text('Deseja realmente encerrar a sessão?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => _fazerLogout(context),
            child: const Text('Sair', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'MINHA AGENDA',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.grey[900],
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _confirmarSair(context),
          ),
        ],
      ),
      body: StreamBuilder(
        stream: supabase
            .from('agendamentos')
            .stream(primaryKey: ['id'])
            .order('data_hora', ascending: true),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(
              child: CircularProgressIndicator(color: Colors.orange),
            );

          final agendamentos = snapshot.data!;
          if (agendamentos.isEmpty)
            return const Center(
              child: Text(
                'Nenhum agendamento.',
                style: TextStyle(color: Colors.white),
              ),
            );

          return ListView.builder(
            itemCount: agendamentos.length,
            itemBuilder: (context, index) {
              final ag = agendamentos[index];
              final data = DateTime.parse(ag['data_hora']).toLocal();

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: const Color(0xFF1E1E1E),
                child: ListTile(
                  onTap: () => _mostrarOpcoesStatus(
                    context,
                    ag['id'],
                    ag['cliente_nome'],
                  ),
                  leading: CircleAvatar(
                    backgroundColor: Colors.orange,
                    child: Text(
                      ag['cliente_nome'][0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    ag['cliente_nome'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${DateFormat('dd/MM - HH:mm').format(data)}h | ${ag['servico_nome'] ?? "Corte"}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: _getStatusColor(ag['status']).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      ag['status'].toUpperCase(),
                      style: TextStyle(
                        color: _getStatusColor(ag['status']),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pendente':
        return Colors.orange;
      case 'concluido':
        return Colors.green;
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
