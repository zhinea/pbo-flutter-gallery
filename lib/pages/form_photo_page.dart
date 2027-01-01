import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/photo.dart';
import '../services/services.dart';

class FormPhotoPage extends StatefulWidget {
  final Photo? photo; // null = mode tambah, terisi = mode edit
  const FormPhotoPage({super.key, this.photo});

  @override
  State<FormPhotoPage> createState() => _FormPhotoPageState();
}

class _FormPhotoPageState extends State<FormPhotoPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judul;
  late final TextEditingController _deskripsi;
  XFile? _gambarBaru;

  @override
  void initState() {
    super.initState();
    _judul = TextEditingController();
    _deskripsi = TextEditingController();
  }

  @override
  void dispose() {
    _judul.dispose();
    _deskripsi.dispose();
    super.dispose();
  }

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

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_gambarBaru == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Pilih gambar terlebih dahulu')));
      return;
    }

    try {
      final judul = _judul.text.trim();
      final deskripsi = _deskripsi.text.trim().isEmpty ? null : _deskripsi.text.trim();
      await photoService.createPhoto(title: judul, description: deskripsi, image: _gambarBaru!);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Foto tersimpan')));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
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
      body: Form(
        key: _formKey,
        child: ListView(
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
            const SizedBox(height: 16),
            TextFormField(
              controller: _judul,
              maxLength: 100,
              decoration: const InputDecoration(labelText: 'Judul', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _deskripsi,
              maxLines: 3,
              decoration: const InputDecoration(
                  labelText: 'Deskripsi (opsional)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _simpan,
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
