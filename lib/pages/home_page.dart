import 'dart:io'; //
import 'package:flutter/material.dart';
import '../models/journal_entry.dart';
import '../utils/storage.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final entries = Storage.entries;
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(title: const Text('Personal Journal')),
        body: entries.isEmpty
            ? const Center(child: Text('Belum ada catatan. Tekan tab Tambah untuk menambahkan.'))
            : ListView.builder(
                itemCount: entries.length,
                itemBuilder: (context, i) {
                  final e = entries[i];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      leading: e.imagePath == null ? const Icon(Icons.note) : Image.file(
                        File(e.imagePath!), width: 56, height: 56, fit: BoxFit.cover),
                      title: Text(e.title),
                      subtitle: Text('${e.date} ${e.time}'),
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) async {
                          if (v == 'hapus') {
                            await Storage.deleteEntry(e.id);
                            _refresh();
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Catatan dihapus')));
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                        ],
                      ),
                      onTap: () {
                        showDialog(context: context, builder: (_) {
                          return AlertDialog(
                            title: Text(e.title),
                            content: SingleChildScrollView(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (e.imagePath != null) Image.file(File(e.imagePath!)),
                                const SizedBox(height: 8),
                                Text(e.description),
                                const SizedBox(height: 8),
                                Text('Waktu: ${e.date} ${e.time}'),
                              ],
                            )),
                            actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup'))],
                          );
                        });
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}