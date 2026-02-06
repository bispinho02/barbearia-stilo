import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class AgendaBarbeiroPage extends StatefulWidget {
  const AgendaBarbeiroPage({super.key});

  @override
  State<AgendaBarbeiroPage> createState() => _AgendaBarbeiroPageState();
}

class _AgendaBarbeiroPageState extends State<AgendaBarbeiroPage> {
  final supabase = Supabase.instance.client;
  DateTime _diaSelecionado = DateTime.now();

  // A FUNÇÃO DEVE FICAR AQUI (FORA DO BUILD)
  Future<void> _atualizarStatus(String id, String novoStatus) async {
    try {
      await supabase.from('agendamentos').update({'status': novoStatus}).match({
        'id': id,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status atualizado para $novoStatus'),
            backgroundColor: novoStatus == 'concluido'
                ? Colors.green
                : Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro ao atualizar status')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agenda do Dia'),
        actions: [
          IconButton(
            icon: const Icon(Icons.event),
            onPressed: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _diaSelecionado,
                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (date != null) setState(() => _diaSelecionado = date);
            },
          ),
        ],
      ),
      body: StreamBuilder(
        stream: supabase
            .from('agendamentos')
            .stream(primaryKey: ['id'])
            .order('data_hora', ascending: true),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Nenhum agendamento encontrado.'));
          }

          final agendamentos = (snapshot.data as List).where((ag) {
            final dataAg = DateTime.parse(ag['data_hora']).toLocal();
            return dataAg.year == _diaSelecionado.year &&
                dataAg.month == _diaSelecionado.month &&
                dataAg.day == _diaSelecionado.day;
          }).toList();

          if (agendamentos.isEmpty) {
            return const Center(child: Text('Agenda vazia para este dia.'));
          }

          return ListView.builder(
            itemCount: agendamentos.length,
            itemBuilder: (context, index) {
              final ag = agendamentos[index];
              final dataHora = DateTime.parse(ag['data_hora']).toLocal();
              final horaFormatada = DateFormat('HH:mm').format(dataHora);
              final status = ag['status'] ?? 'pendente';

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      horaFormatada,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                  ),
                  title: Text(ag['cliente_nome'] ?? 'Cliente'),
                  subtitle: Text(
                    'Status: ${status.toUpperCase()}',
                    style: TextStyle(
                      color: status == 'concluido'
                          ? Colors.green
                          : (status == 'cancelado' ? Colors.red : Colors.grey),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  // ADICIONADO O MENU DE AÇÕES AQUI
                  trailing: PopupMenuButton<String>(
                    onSelected: (novoStatus) =>
                        _atualizarStatus(ag['id'], novoStatus),
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'concluido',
                        child: Text('Concluir'),
                      ),
                      const PopupMenuItem(
                        value: 'cancelado',
                        child: Text('Cancelar'),
                      ),
                    ],
                    icon: const Icon(Icons.more_vert),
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
