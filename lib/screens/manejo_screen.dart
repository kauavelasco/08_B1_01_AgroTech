import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:agrotech/src/animal_service.dart';

class ManejoScreen extends StatefulWidget {
  const ManejoScreen({super.key});

  @override
  State<ManejoScreen> createState() => _ManejoScreenState();
}

class _ManejoScreenState extends State<ManejoScreen> {
  List<dynamic> animais = [];

  @override
  void initState() {
    super.initState();
    loadAnimais();
  }

  Future<void> loadAnimais() async {
    final loaded = await AnimalService.readAnimals();
    setState(() {
      animais = loaded;
    });
  }

  void removerAnimal(int index) async {
    final animalId = animais[index]['id'];
    await AnimalService.deleteAnimal(animalId);

    setState(() {
      animais.removeAt(index);
    });
  }

  void confirmarRemocao(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Remover animal'),
        content: const Text('Deseja excluir este animal?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              removerAnimal(index);
              Navigator.pop(context);
            },
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  void mostrarDetalhes(dynamic animal) {
    showDialog(
      context: context,
      builder: (_) => DetalhesManejoModal(animal: animal),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MANEJO DE ANIMAIS'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ElevatedButton(
              onPressed: () async {
                final result = await Navigator.pushNamed(context, '/cadastro-animal');
                if(result == true) {
                  await loadAnimais();
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                foregroundColor: Colors.black,
                backgroundColor: Colors.grey.shade300,
              ),
              child: const Text('Cadastrar novo animal'),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: animais.length,
              itemBuilder: (context, index) {
                final animal = animais[index];

                return Dismissible(
                  key: Key(animal['id'].toString()),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  confirmDismiss: (_) async {
                    confirmarRemocao(index);
                    return false;
                  },
                  child: GestureDetector(
                    onLongPress: () => mostrarDetalhes(animal),
                    child: Card(
                      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              color: Colors.grey.shade300,
                              child: (animal['imagem'] != null && animal['imagem'].toString().isNotEmpty)
                                  ? Image.asset(
                                      'assets/images/${animal['imagem']}',
                                      fit: BoxFit.cover,
                                    )
                                  : const Icon(Icons.pets, size: 30, color: Colors.grey),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    animal['nome'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(animal['especie']),
                                  const SizedBox(height: 10),
                                  LinearProgressIndicator(
                                    value: (animal['percentualAbate'] ?? 0) / 100,
                                    color: Colors.green,
                                    backgroundColor: Colors.grey.shade300,
                                  ),
                                  const SizedBox(height: 5),
                                  Text("Percentual para abate: ${animal['percentualAbate']}%"),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class DetalhesManejoModal extends StatefulWidget {
  final Map<String, dynamic> animal;
  const DetalhesManejoModal({Key? key, required this.animal}) : super(key: key);

  @override
  State<DetalhesManejoModal> createState() => _DetalhesManejoModalState();
}

class _DetalhesManejoModalState extends State<DetalhesManejoModal> {
  late String habitatSelecionado;
  late List<List<bool>> vacinacoes;
  late bool fezExercicioHoje;

  @override
  void initState() {
    super.initState();
    habitatSelecionado = widget.animal['habitat'] ?? 'Misto';

    vacinacoes = List.generate(10, (_) => List.generate(4, (_) => false));
    final vacinasJson = widget.animal['vacinas'] as List<dynamic>? ?? [];
    for (int i = 0; i < vacinasJson.length && i < 40; i++) {
      int row = i ~/ 10;
      int col = i % 10;
      vacinacoes[col][row] = vacinasJson[i]['aplicada'] ?? false;
    }

    fezExercicioHoje = _checkExercicioHoje(widget.animal['exercicios'] ?? []);
  }

  bool _checkExercicioHoje(List<dynamic> exercicios) {
    final now = DateTime.now();
    final hojeStr = "${now.year.toString().padLeft(4,'0')}-"
        "${now.month.toString().padLeft(2,'0')}-"
        "${now.day.toString().padLeft(2,'0')}";
    for (final ex in exercicios) {
      if (ex['data'] == hojeStr) return ex['realizado'] ?? false;
    }
    return false;
  }

  Widget _buildHabitatSelector() {
    final options = ['Interno', 'Externo', 'Misto'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          'HABITAT',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: options.map((option) {
            final isSelected = habitatSelecionado == option;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: ChoiceChip(
                label: Text(option),
                selected: isSelected,
                selectedColor: Colors.green.shade200,
                backgroundColor: Colors.grey.shade200,
                onSelected: (selected) {
                  if (selected) {
                    setState(() => habitatSelecionado = option);
                  }
                },
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildVacinationTable() {
    List<TableRow> rows = [];
    rows.add(TableRow(
        children: List.generate(10, (i) => Center(child: Text('V${i + 1}')))));
    for (int row = 0; row < 4; row++) {
      rows.add(TableRow(
          children: List.generate(10, (col) {
        return Checkbox(
          value: vacinacoes[col][row],
          onChanged: (val) {
            setState(() => vacinacoes[col][row] = val ?? false);
          },
        );
      })));
    }
    return Table(
      border: TableBorder.all(color: Colors.grey.shade300),
      children: rows,
    );
  }

  Widget _buildExerciseSection() {
    final now = DateTime.now();
    final formattedDate = "${now.day.toString().padLeft(2,'0')}/"
        "${now.month.toString().padLeft(2,'0')}/${now.year}";
    final dayOfWeek = ["Seg", "Ter", "Qua", "Qui", "Sex", "Sáb", "Dom"][now.weekday - 1];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          const Text(
            'EXERCÍCIOS DIÁRIOS',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 6),
          Text(
            '$formattedDate - $dayOfWeek',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Fez exercício hoje?', style: TextStyle(fontSize: 14)),
              const SizedBox(width: 10),
              Checkbox(
                value: fezExercicioHoje,
                onChanged: (val) {
                  setState(() => fezExercicioHoje = val ?? false);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: SizedBox(
        width: 380,
        height: 650,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'DETALHES DO MANEJO',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                ),
                const SizedBox(height: 10),
                Text(widget.animal['nome'] ?? 'Nome', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                Text('Lote: ${widget.animal['lote'] ?? '00000'}'),
                const SizedBox(height: 20),
                Container(
                  width: 300,
                  height: 150,
                  color: Colors.grey.shade300,
                  alignment: Alignment.center,
                  child: const Text('Vídeos indisponíveis', style: TextStyle(color: Colors.black54)),
                ),
                const SizedBox(height: 20),
                _buildHabitatSelector(),
                const SizedBox(height: 20),
                const Text('Vacinação', style: TextStyle(fontWeight: FontWeight.bold)),
                _buildVacinationTable(),
                const SizedBox(height: 20),
                _buildExerciseSection(),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Fechar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}