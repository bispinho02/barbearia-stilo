import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ServicosPage extends StatefulWidget {
  const ServicosPage({super.key});

  @override
  State<ServicosPage> createState() => _ServicosPageState();
}

class _ServicosPageState extends State<ServicosPage> {
  final _nomeController = TextEditingController();
  final _precoController = TextEditingController();
  final supabase = Supabase.instance.client;

  Future<void> _salvarServico() async {
    final nome = _nomeController.text.trim();
    final precoInput = _precoController.text.replaceFirst(',', '.');
    final preco = double.tryParse(precoInput) ?? 0.0;

    if (nome.isEmpty || preco <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Insira um nome e preço válidos!")),
      );
      return;
    }

    try {
      await supabase.from('servicos').insert({'nome': nome, 'preco': preco});

      if (mounted) {
        _nomeController.clear();
        _precoController.clear();
        Navigator.pop(context); // Fecha o modal
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Serviço adicionado!"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint("Erro ao salvar: $e");
    }
  }

  void _abrirFormulario() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Novo Serviço",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextField(
              controller: _nomeController,
              decoration: const InputDecoration(labelText: "Nome do Corte"),
            ),
            TextField(
              controller: _precoController,
              decoration: const InputDecoration(labelText: "Preço (ex: 35.00)"),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _salvarServico,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 45),
              ),
              child: const Text("SALVAR NO SISTEMA"),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("TABELA DE PREÇOS")),
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirFormulario,
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: supabase.from('servicos').stream(primaryKey: ['id']),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final lista = snapshot.data!;

          if (lista.isEmpty) {
            return const Center(child: Text("Nenhum serviço cadastrado."));
          }

          return ListView.builder(
            itemCount: lista.length,
            itemBuilder: (context, index) {
              final item = lista[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  leading: const Icon(Icons.cut, color: Colors.orange),
                  title: Text(item['nome']),
                  subtitle: Text("R\$ ${item['preco']}"),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      // Diálogo de confirmação
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text("Excluir Serviço"),
                          content: Text(
                            "Deseja realmente apagar '${item['nome']}'?",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text("Cancelar"),
                            ),
                            TextButton(
                              onPressed: () async {
                                Navigator.pop(ctx);
                                await supabase
                                    .from('servicos')
                                    .delete()
                                    .eq('id', item['id']);
                                if (mounted) {
                                  // ignore: use_build_context_synchronously
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("Serviço removido!"),
                                    ),
                                  );
                                }
                              },
                              child: const Text(
                                "Excluir",
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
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
