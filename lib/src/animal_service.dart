import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class AnimalService {
  static Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}animals.json');
  }

  static Future<List<dynamic>> readAnimals() async {
    try {
      final file = await _getFile();

      if (!await file.exists()) {
        await file.writeAsString(jsonEncode([]));
      }

      final content = await file.readAsString();
      return jsonDecode(content);
    } catch (e) {
      return [];
    }
  }

  static Future<void> saveAnimal(Map<String, dynamic> newAnimal) async {
    final animals = await readAnimals();

    int newId = 1;
    if (animals.isNotEmpty) {
      final ids = animals.map<int>((a) => a['id'] as int).toList();
      newId = (ids.reduce((a, b) => a > b ? a : b)) + 1;
    }
    newAnimal['id'] = newId;

    animals.add(newAnimal);

    final file = await _getFile();
    await file.writeAsString(jsonEncode(animals));
  }

  static Future<void> deleteAnimal(int id) async {
    final animais = await readAnimals();
    animais.removeWhere((a) => a['id'] == id);
    final file = await _getFile();
    await file.writeAsString(jsonEncode(animais));
  }
}