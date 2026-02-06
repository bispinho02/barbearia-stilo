import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class MeusAgendamentosPage extends StatelessWidget {
  const MeusAgendamentosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    // Função para cancelar (deletar) o agendamento
    // ignore: no_leading_underscores_for_local_identifiers
    Future<void> _cancelarAgendamento(String id) async {
      try {
        await supabase.from('agendamentos').delete().match({'id': id});

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Agendamento cancelado com sucesso!')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Erro ao cancelar agendamento.')),
          );
        }
      }
    }

    // Função para mostrar confirmação antes de deletar
    // ignore: no_leading_underscores_for_local_identifiers
    void _confirmarCancelamento(BuildContext context, String id) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Cancelar Horário?'),
          content: const Text(
            'Tem certeza que deseja cancelar este agendamento?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('NÃO'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _cancelarAgendamento(id);
              },
              child: const Text(
                'SIM, CANCELAR',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      );
    }

    // Função que busca os dados reais do banco
    // ignore: unused_element
    Future<List<Map<String, dynamic>>> buscarDados() async {
      try {
        // Pegamos tudo da tabela agendamentos sem nenhum filtro (.eq) por enquanto
        final response = await Supabase.instance.client
            .from('agendamentos')
            .select();

        print("DEBUG: Encontrei ${response.length} agendamentos no banco.");
        return List<Map<String, dynamic>>.from(response);
      } catch (e) {
        print("DEBUG ERRO: $e");
        return [];
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Meus Horários')),
      body: StreamBuilder(
        // Usamos Stream para que a lista atualize sozinha se um agendamento mudar
        stream: supabase
            .from('agendamentos')
            .stream(primaryKey: ['id'])
            .eq('cliente_email', user?.email ?? '')
            .order('data_hora', ascending: true),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final agendamentos = snapshot.data!;

          if (agendamentos.isEmpty) {
            return const Center(
              child: Text('Você não tem agendamentos ativos.'),
            );
          }

          return ListView.builder(
            itemCount: agendamentos.length,
            itemBuilder: (context, index) {
              final ag = agendamentos[index];
              final data = DateTime.parse(ag['data_hora']).toLocal();

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: const Icon(
                    Icons.cut,
                    color: Colors.orange,
                  ), // Ícone de tesoura
                  title: Text(
                    ag['servico_nome'] ??
                        'Corte de Cabelo', // Mostra o nome do serviço
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Data: ${DateFormat('dd/MM/yyyy').format(data)}'),
                      Text('Horário: ${DateFormat('HH:mm').format(data)}h'),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Etiqueta de Status
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          // ignore: deprecated_member_use
                          color: _getStatusColor(ag['status']).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _getStatusColor(ag['status']),
                          ),
                        ),
                        child: Text(
                          ag['status'].toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: _getStatusColor(ag['status']),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      // Lixeira
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () => _confirmarCancelamento(
                          context,
                          ag['id'].toString(),
                        ),
                      ),
                    ],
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

Color _getStatusColor(String status) {
  switch (status) {
    case 'pendente':
      return Colors.orange;
    case 'confirmado':
      return Colors.blue;
    case 'concluido':
      return Colors.green;
    case 'cancelado':
      return Colors.red;
    default:
      return Colors.grey;
  }
}
