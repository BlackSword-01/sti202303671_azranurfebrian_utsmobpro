import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import '../models/journal_entry.dart';

class Storage {
  static List<JournalEntry> entries = [];
  static late Directory _appDir;
  static File? _dataFile;

  static Future<void> init() async {
    _appDir = await getApplicationDocumentsDirectory();
    final dataPath = _appDir.path + '/journal_data.json';
    _dataFile = File(dataPath);
    if (await _dataFile!.exists()) {
      try {
        final raw = await _dataFile!.readAsString();
        final jsonList = json.decode(raw) as List<dynamic>;
        entries = jsonList.map((e) => JournalEntry.fromJson(e)).toList();
      } catch (e) {
        entries = [];
      }
    } else {
      await _dataFile!.writeAsString('[]');
      entries = [];
    }
  }

  static Future<void> saveAll() async {
    if (_dataFile == null) return;
    final jsonList = entries.map((e) => e.toJson()).toList();
    await _dataFile!.writeAsString(json.encode(jsonList));
  }

  // save image file to app dir and return new path
  static Future<String> saveImageFile(String sourcePath, String newName) async {
    final dest = File('${_appDir.path}/$newName');
    final src = File(sourcePath);
    await src.copy(dest.path);
    return dest.path;
  }

  static Future<void> addEntry(JournalEntry e) async {
    entries.insert(0, e);
    await saveAll();
  }

  static Future<void> deleteEntry(String id) async {
    final idx = entries.indexWhere((x) => x.id == id);
    if (idx == -1) return;
    final entry = entries[idx];
    if (entry.imagePath != null) {
      try {
        final f = File(entry.imagePath!);
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
    entries.removeAt(idx);
    await saveAll();
  }

  static Future<void> updateEntry(JournalEntry updated) async {
    final idx = entries.indexWhere((x) => x.id == updated.id);
    if (idx == -1) return;
    entries[idx] = updated;
    await saveAll();
  }
}