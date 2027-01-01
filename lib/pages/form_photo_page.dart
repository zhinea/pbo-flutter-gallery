import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/photo.dart';

class FormPhotoPage extends StatefulWidget {
  final Photo? photo; // null = mode tambah, terisi = mode edit
  const FormPhotoPage({super.key, this.photo});

  @override
  State<FormPhotoPage> createState() => _FormPhotoPageState();
}

class _FormPhotoPageState extends State<FormPhotoPage> {
  XFile? _gambarBaru;

  Future<void> _pilihGambar(ImageSource sumber) async {
    try {
      final hasil = await ImagePicker()
          .pickImage(source: sumber, maxWidth: 1280, imageQuality: 80);
      if (hasil != null) setState(() => _gambarBaru = hasil); // null = dibatalkan
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Tidak bisa membuka gambar: $e')));
    }
  }

  Widget _pratinjau() {
    if (_gambarBaru != null) {
      return Image.file(File(_gambarBaru!.path), fit: BoxFit.cover);
    }
    return const Center(child: Text('Belum ada gambar'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.photo != null ? 'Edit Foto' : 'Tambah Foto')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ColoredBox(color: Colors.black12, child: _pratinjau()),
            ),
          ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pilihGambar(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: const Text('Galeri'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pilihGambar(ImageSource.camera),
                icon: const Icon(Icons.photo_camera),
                label: const Text('Kamera'),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}
