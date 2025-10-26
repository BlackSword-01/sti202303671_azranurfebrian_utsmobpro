import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../models/journal_entry.dart';
import '../utils/storage.dart';

class AddJournalPage extends StatefulWidget {
  const AddJournalPage({super.key});

  @override
  State<AddJournalPage> createState() => _AddJournalPageState();
}

class _AddJournalPageState extends State<AddJournalPage> {
  final titleController = TextEditingController();
  final descController = TextEditingController();
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  File? imageFile;

  final picker = ImagePicker();

  Future<void> pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => imageFile = File(picked.path));
  }

  Future<void> saveEntry() async {
    final title = titleController.text.trim();
    final desc = descController.text.trim();
    final date = selectedDate != null ? selectedDate!.toIso8601String().split('T')[0] : DateTime.now().toIso8601String().split('T')[0];
    final time = selectedTime != null ? selectedTime!.format(context) : TimeOfDay.now().format(context);

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Judul wajib diisi')));
      return;
    }

    String? savedImagePath;
    if (imageFile != null) {
      final newName = 'img_${const Uuid().v4()}.jpg';
      savedImagePath = await Storage.saveImageFile(imageFile!.path, newName);
    }

    final entry = JournalEntry(
      id: const Uuid().v4(),
      title: title,
      description: desc,
      date: date,
      time: time,
      imagePath: savedImagePath,
    );

    await Storage.addEntry(entry);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Catatan disimpan')));
    // clear fields
    titleController.clear();
    descController.clear();
    setState(() { imageFile = null; selectedDate = null; selectedTime = null; });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(title: const Text('Tambah Catatan')),
        body: Padding(
          padding: const EdgeInsets.all(12.0),
          child: ListView(
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Judul')),
              const SizedBox(height: 8),
              TextField(controller: descController, decoration: const InputDecoration(labelText: 'Deskripsi'), maxLines: 4),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (date != null) setState(() => selectedDate = date);
                    },
                    child: Text(selectedDate == null ? 'Pilih Tanggal' : selectedDate!.toIso8601String().split('T')[0]),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final t = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                      if (t != null) setState(() => selectedTime = t);
                    },
                    child: Text(selectedTime == null ? 'Pilih Waktu' : selectedTime!.format(context)),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              imageFile == null
                  ? ElevatedButton.icon(onPressed: pickImage, icon: const Icon(Icons.image), label: const Text('Pilih Foto'))
                  : Column(children: [Image.file(imageFile!, height: 180), TextButton(onPressed: () => setState(() => imageFile = null), child: const Text('Hapus Foto'))]),
              const SizedBox(height: 20),
              ElevatedButton.icon(onPressed: saveEntry, icon: const Icon(Icons.save), label: const Text('Simpan')),
            ],
          ),
        ),
      ),
    );
  }
}