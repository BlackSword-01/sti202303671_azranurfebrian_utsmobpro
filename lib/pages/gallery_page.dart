import 'dart:io';
import 'package:flutter/material.dart';
import '../utils/storage.dart';

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final images = Storage.entries.where((e) => e.imagePath != null).toList();
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(title: const Text('Galeri')),
        body: images.isEmpty
            ? const Center(child: Text('Belum ada foto.'))
            : GridView.builder(
                padding: const EdgeInsets.all(8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 8, mainAxisSpacing: 8),
                itemCount: images.length,
                itemBuilder: (context, i) {
                  final e = images[i];
                  return GestureDetector(
                    onTap: () => showDialog(context: context, builder: (_) => Dialog(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [ if (e.imagePath != null) Image.file(File(e.imagePath!)), Text(e.title), Text('${e.date} ${e.time}') ]),
                    )),
                    child: Card(child: e.imagePath == null ? const Icon(Icons.photo) : Image.file(File(e.imagePath!), fit: BoxFit.cover)),
                  );
                },
              ),
      ),
    );
  }
}