import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class AgendamentoPage extends StatefulWidget {
  final Map<String, dynamic> servico;
  const AgendamentoPage({super.key, required this.servico});

  @override
  State<AgendamentoPage> createState() => _AgendamentoPageState();
}

class _AgendamentoPageState extends State<AgendamentoPage> {
  DateTime dataEscolhida = DateTime.now();
  String horarioSelecionado = "";
  String barbeiroSelecionado = "";
  List<String> horariosOcupados =
      []; // Lista que armazena o que já foi agendado

  final List<String> listaBarbeiros = ["João", "Carlos", "Marcos"];
  final List<String> horariosOpcoes = [
    "09:00",
    "10:00",
    "11:00",
    "13:00",
    "14:00",
    "15:00",
    "16:00",
    "17:00",
    "18:00",
  ];

  // FUNÇÃO QUE BUSCA NO BANCO O QUE ESTÁ OCUPADO
  Future<void> _verificarHorariosDisponiveis() async {
    if (barbeiroSelecionado.isEmpty) return;

    final dataFormatada = dataEscolhida.toIso8601String().split('T')[0];

    try {
      final response = await Supabase.instance.client
          .from('agendamentos')
          .select('data_hora')
          .eq('barbeiro_nome', barbeiroSelecionado)
          .filter('data_hora', 'gte', '${dataFormatada}T00:00:00')
          .filter('data_hora', 'lte', '${dataFormatada}T23:59:59');

      setState(() {
        horariosOcupados = (response as List).map((item) {
          final data = DateTime.parse(item['data_hora']).toLocal();
          return DateFormat('HH:mm').format(data);
        }).toList();
      });
    } catch (e) {
      print("Erro ao buscar horários: $e");
    }
  }

  Future<void> _salvarAgendamento() async {
    final user = Supabase.instance.client.auth.currentUser;

    if (barbeiroSelecionado.isEmpty || horarioSelecionado.isEmpty) {
      _mostrarErro("Preencha todos os campos!");
      return;
    }

    try {
      // 1. Monta a data e hora final para checagem
      final partesHora = horarioSelecionado.split(':');
      final dataFinal = DateTime(
        dataEscolhida.year,
        dataEscolhida.month,
        dataEscolhida.day,
        int.parse(partesHora[0]),
        int.parse(partesHora[1]),
      );
      final dataIso = dataFinal.toIso8601String();

      // 2. TRAVA DE SEGURANÇA: Verifica se alguém não pegou esse horário nos últimos segundos
      final check = await Supabase.instance.client
          .from('agendamentos')
          .select()
          .eq('barbeiro_nome', barbeiroSelecionado)
          .eq('data_hora', dataIso);

      if ((check as List).isNotEmpty) {
        _mostrarErro("Poxa, alguém acabou de pegar esse horário! 😫");
        _verificarHorariosDisponiveis(); // Atualiza os botões para cinza
        return;
      }

      // 3. Se estiver livre, aí sim salva
      await Supabase.instance.client.from('agendamentos').insert({
        'cliente_nome': user?.userMetadata?['nome'] ?? 'Cliente',
        'cliente_email': user?.email,
        'servico_nome': widget.servico['nome'],
        'preco': widget.servico['preco'],
        'data_hora': dataIso,
        'barbeiro_nome': barbeiroSelecionado,
        'status': 'pendente',
      });

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Agendado! ✂️'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      _mostrarErro("Erro ao salvar: $e");
    }
  }

  void _mostrarErro(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.orange),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Agendar ${widget.servico['nome']}'),
        backgroundColor: Colors.grey[900],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "1. Escolha o dia:",
              style: TextStyle(color: Colors.white),
            ),
            ListTile(
              tileColor: Colors.grey[900],
              title: Text(
                DateFormat('dd/MM/yyyy').format(dataEscolhida),
                style: const TextStyle(color: Colors.white),
              ),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: dataEscolhida,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                );
                if (date != null) {
                  setState(() {
                    dataEscolhida = date;
                    horarioSelecionado = ""; // Reseta seleção
                  });
                  _verificarHorariosDisponiveis(); // ATUALIZA BLOQUEIOS
                }
              },
            ),
            const SizedBox(height: 20),
            const Text("2. Barbeiro:", style: TextStyle(color: Colors.white)),
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: listaBarbeiros.length,
                itemBuilder: (context, index) {
                  final nome = listaBarbeiros[index];
                  final isSelected = barbeiroSelecionado == nome;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        barbeiroSelecionado = nome;
                        horarioSelecionado = ""; // Reseta seleção
                      });
                      _verificarHorariosDisponiveis(); // ATUALIZA BLOQUEIOS
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.orange : Colors.grey[900],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        nome,
                        style: TextStyle(
                          color: isSelected ? Colors.black : Colors.white,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            const Text("3. Horário:", style: TextStyle(color: Colors.white)),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2,
              ),
              itemCount: horariosOpcoes.length,
              itemBuilder: (context, index) {
                final hora = horariosOpcoes[index];
                final estaOcupado = horariosOcupados.contains(
                  hora,
                ); // CHECA OCUPAÇÃO
                final isSelected = horarioSelecionado == hora;

                return InkWell(
                  onTap: estaOcupado
                      ? null
                      : () => setState(() => horarioSelecionado = hora),
                  child: Container(
                    decoration: BoxDecoration(
                      color: estaOcupado
                          ? Colors.grey[850] // Cor de bloqueado
                          : (isSelected ? Colors.orange : Colors.grey[900]),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      hora,
                      style: TextStyle(
                        color: estaOcupado
                            ? Colors.grey[600]
                            : (isSelected ? Colors.black : Colors.white),
                        decoration: estaOcupado
                            ? TextDecoration.lineThrough
                            : null, // RISCA O TEXTO
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: _salvarAgendamento,
              child: const Text(
                "CONFIRMAR",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
