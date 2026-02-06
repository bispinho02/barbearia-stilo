import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddBarbeiroPage extends StatefulWidget {
  const AddBarbeiroPage({super.key});

  @override
  State<AddBarbeiroPage> createState() => _AddBarbeiroPageState();
}

class _AddBarbeiroPageState extends State<AddBarbeiroPage> {
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  bool _loading = false;

  Future<void> _salvarBarbeiro() async {
    if (_nomeController.text.isEmpty || _emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Preencha todos os campos!")),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      // Como não podemos criar o AUTH de outra pessoa sem privilégios de Admin no Supabase (GoTrue)
      // O admin vai apenas cadastrar os dados na tabela 'perfis'.
      // O barbeiro depois se cadastra com esse e-mail e o sistema o reconhecerá.

      await Supabase.instance.client.from('perfis').insert({
        'nome': _nomeController.text.trim(),
        'email': _emailController.text.trim().toLowerCase(),
        'role': 'barbeiro', // Definindo como barbeiro automaticamente
      });

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Barbeiro pré-cadastrado com sucesso!")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Erro: $e")));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("NOVO BARBEIRO")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _nomeController,
              decoration: const InputDecoration(labelText: "Nome do Barbeiro"),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: "E-mail para login"),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 30),
            _loading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.orange,
                    ),
                    onPressed: _salvarBarbeiro,
                    child: const Text(
                      "CADASTRAR BARBEIRO",
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
