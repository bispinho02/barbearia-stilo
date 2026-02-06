import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ConfiguracoesPage extends StatefulWidget {
  const ConfiguracoesPage({super.key});

  @override
  State<ConfiguracoesPage> createState() => _ConfiguracoesPageState();
}

class _ConfiguracoesPageState extends State<ConfiguracoesPage> {
  final supabase = Supabase.instance.client;
  final _nomeController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _enderecoController = TextEditingController();
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _buscarDados();
  }

  Future<void> _buscarDados() async {
    final data = await supabase.from('barbearia').select().single();
    setState(() {
      _nomeController.text = data['nome'] ?? '';
      _telefoneController.text = data['telefone'] ?? '';
      _enderecoController.text = data['endereco'] ?? '';
      _carregando = false;
    });
  }

  Future<void> _salvarDados() async {
    try {
      await supabase
          .from('barbearia')
          .update({
            'nome': _nomeController.text,
            'telefone': _telefoneController.text,
            'endereco': _enderecoController.text,
          })
          .eq('id', 1);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Configurações salvas!"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint("Erro ao salvar: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text("DADOS DA BARBEARIA"),
        backgroundColor: Colors.black,
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator(color: Colors.orange))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildField(
                    "Nome da Barbearia",
                    _nomeController,
                    Icons.store,
                  ),
                  const SizedBox(height: 15),
                  _buildField(
                    "Telefone/WhatsApp",
                    _telefoneController,
                    Icons.phone,
                  ),
                  const SizedBox(height: 15),
                  _buildField(
                    "Endereço",
                    _enderecoController,
                    Icons.location_on,
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                      ),
                      onPressed: _salvarDados,
                      child: const Text(
                        "SALVAR ALTERAÇÕES",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller,
    IconData icon,
  ) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.orange),
        prefixIcon: Icon(icon, color: Colors.orange),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.grey),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.orange),
        ),
      ),
    );
  }
}
