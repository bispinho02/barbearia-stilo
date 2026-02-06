import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class AgendaTotalPage extends StatefulWidget {
  const AgendaTotalPage({super.key});

  @override
  State<AgendaTotalPage> createState() => _AgendaTotalPageState();
}

class _AgendaTotalPageState extends State<AgendaTotalPage> {
  final supabase = Supabase.instance.client;
  String filtroBarbeiro = "Todos"; // Estado do filtro

  // Função para mudar o status do agendamento
  Future<void> _atualizarStatus(String id, String novoStatus) async {
    await supabase
        .from('agendamentos')
        .update({'status': novoStatus})
        .eq('id', id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('AGENDA GERAL'),
        backgroundColor: Colors.black,
      ),
      body: Column(
        children: [
          // SELETOR DE BARBEIRO (FILTRO)
          _buildFiltro(),

          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: supabase
                  .from('agendamentos')
                  .stream(primaryKey: ['id'])
                  .order('data_hora', ascending: true),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.orange),
                  );
                }

                // Aplicando o filtro na lista que vem do Stream
                final todosAgendamentos = snapshot.data!;
                final agendamentos = filtroBarbeiro == "Todos"
                    ? todosAgendamentos
                    : todosAgendamentos
                          .where((a) => a['barbeiro_nome'] == filtroBarbeiro)
                          .toList();

                if (agendamentos.isEmpty) {
                  return const Center(
                    child: Text(
                      'Nenhum agendamento encontrado.',
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: agendamentos.length,
                  itemBuilder: (context, index) {
                    final ag = agendamentos[index];
                    final data = DateTime.parse(ag['data_hora']).toLocal();
                    final status = ag['status'];

                    return Card(
                      color: const Color(0xFF1E1E1E),
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: ListTile(
                        leading: _buildDataTime(data),
                        title: Text(
                          ag['cliente_nome'],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        subtitle: Text(
                          "Barbeiro: ${ag['barbeiro_nome'] ?? 'Não definido'}",
                          style: const TextStyle(color: Colors.grey),
                        ),
                        trailing: _buildAcoes(ag['id'], status),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Widget do Carrossel de Filtro
  Widget _buildFiltro() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: supabase.from('perfis').select('nome').eq('eh_barbeiro', true),
      builder: (context, snapshot) {
        final nomes = ["Todos"];
        if (snapshot.hasData) {
          nomes.addAll(snapshot.data!.map((e) => e['nome'].toString()));
        }

        return Container(
          height: 60,
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: nomes.map((nome) {
              final selecionado = filtroBarbeiro == nome;
              return GestureDetector(
                onTap: () => setState(() => filtroBarbeiro = nome),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: selecionado ? Colors.orange : Colors.grey[900],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    nome,
                    style: TextStyle(
                      color: selecionado ? Colors.black : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildDataTime(DateTime data) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          DateFormat('dd/MM').format(data),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.orange,
          ),
        ),
        Text(
          DateFormat('HH:mm').format(data),
          style: const TextStyle(color: Colors.white),
        ),
      ],
    );
  }

  // Botões de Concluir/Cancelar
  Widget _buildAcoes(String id, String status) {
    if (status == 'pendente') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.check_circle, color: Colors.green),
            onPressed: () => _atualizarStatus(id, 'concluido'),
          ),
          IconButton(
            icon: const Icon(Icons.cancel, color: Colors.red),
            onPressed: () => _atualizarStatus(id, 'cancelado'),
          ),
        ],
      );
    }
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: _getStatusColor(status),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toUpperCase(),
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'concluido':
        return Colors.green;
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }
}
