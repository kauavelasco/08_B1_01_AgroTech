import 'package:flutter/material.dart';
import '../src/animal_service.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:convert';

class CadastroAnimalScreen extends StatefulWidget {
  const CadastroAnimalScreen({super.key});

  @override
  State<CadastroAnimalScreen> createState() => _CadastroAnimalScreenState();
}

class _CadastroAnimalScreenState extends State<CadastroAnimalScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nomeController = TextEditingController();
  final TextEditingController pesoController = TextEditingController();
  final TextEditingController idadeController = TextEditingController();

  String? racaSelecionada;
  String? loteSelecionado;
  String? sexoSelecionado;
  bool castrado = false;

  List<dynamic> animaisExistentes = [];
  List<String> racas = [];
  List<String> lotes = [];

  @override
  void initState() {
    super.initState();
    carregarDadosExistentes();
  }

  Future<void> carregarDadosExistentes() async {
    animaisExistentes = await AnimalService.readAnimals();

    final String jsonAssets = await rootBundle.loadString('media_files/animals.json');
    final List<dynamic> animaisOriginais = jsonDecode(jsonAssets);

    final racasSet = <String>{'Sem raça'};

    for (var a in animaisOriginais) {
      if (a['raca'] != null && a['raca'].toString().isNotEmpty) {
        racasSet.add(a['raca']);
      }
    }

    for (var a in animaisExistentes) {
      if (a['raca'] != null && a['raca'].toString().isNotEmpty) {
        racasSet.add(a['raca']);
      }
    }

    final lotesSet = <String>{};
    for (int i = 1; i <= 10; i++) {
      lotesSet.add(i.toString().padLeft(5, '0'));
    }

    setState(() {
      racas = racasSet.toList()..sort();
      lotes = lotesSet.toList();
    });
  }

  void cadastrarAnimal() async {
    if (_formKey.currentState!.validate() &&
        sexoSelecionado != null &&
        racaSelecionada != null &&
        loteSelecionado != null) {
      final novoAnimal = {
        "nome": nomeController.text,
        "especie": "",
        "raca": racaSelecionada!,
        "peso": double.tryParse(pesoController.text) ?? 0,
        "sexo": sexoSelecionado!,
        "castrado": castrado,
        "idade": int.tryParse(idadeController.text) ?? 0,
        "lote": loteSelecionado!,
        "percentualAbate": 0,
        "habitat": "Misto",
        "dataCadastro": DateTime.now().toIso8601String().split('T').first,
        "imagem": "",
        "vacinas": [],
        "exercicios": [],
      };

      await AnimalService.saveAnimal(novoAnimal);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Animal cadastrado com sucesso')),
      );

      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha todos os campos obrigatórios')),
      );
    }
  }

  Widget buildTile({required String label, required Widget child}) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CADASTRO DE ANIMAL')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              buildTile(
                label: 'Nome do Animal',
                child: TextFormField(
                  controller: nomeController,
                  decoration: const InputDecoration(hintText: 'Digite o nome'),
                  validator: (v) => (v == null || v.isEmpty) ? 'Informe o nome' : null,
                ),
              ),
              buildTile(
                label: 'Pesagem em KG',
                child: TextFormField(
                  controller: pesoController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: 'Digite o peso em KG'),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Informe o peso';
                    if (double.tryParse(v) == null) return 'Informe um número válido';
                    return null;
                  },
                ),
              ),
              buildTile(
                label: 'Raça',
                child: racas.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : DropdownButtonFormField<String>(
                        value: racaSelecionada,
                        items: racas
                            .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                            .toList(),
                        onChanged: (v) => setState(() => racaSelecionada = v),
                        validator: (v) => v == null ? 'Selecione a raça' : null,
                      ),
              ),
              buildTile(
                label: 'Tipo',
                child: Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Macho'),
                        value: 'Macho',
                        groupValue: sexoSelecionado,
                        onChanged: (v) => setState(() => sexoSelecionado = v),
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Fêmea'),
                        value: 'Fêmea',
                        groupValue: sexoSelecionado,
                        onChanged: (v) => setState(() => sexoSelecionado = v),
                      ),
                    ),
                  ],
                ),
              ),
              buildTile(
                label: 'Castrado / Inseminado',
                child: Checkbox(
                  value: castrado,
                  onChanged: (v) => setState(() => castrado = v ?? false),
                ),
              ),
              buildTile(
                label: 'Idade',
                child: TextFormField(
                  controller: idadeController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: 'Digite a idade em anos'),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Informe a idade';
                    if (int.tryParse(v) == null) return 'Informe um número válido';
                    return null;
                  },
                ),
              ),
              buildTile(
                label: 'Lote',
                child: lotes.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : DropdownButtonFormField<String>(
                        value: loteSelecionado,
                        items: lotes
                            .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                            .toList(),
                        onChanged: (v) => setState(() => loteSelecionado = v),
                        validator: (v) => v == null ? 'Selecione o lote' : null,
                      ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: cadastrarAnimal,
                child: const Text('Cadastrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}