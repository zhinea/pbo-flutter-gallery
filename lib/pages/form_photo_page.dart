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
  bool _menyimpan = false;

  bool get _modeEdit => widget.photo != null;

  @override
  void initState() {
    super.initState();
    _judul = TextEditingController(text: widget.photo?.title ?? '');
    _deskripsi = TextEditingController(text: widget.photo?.description ?? '');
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
    if (!_modeEdit && _gambarBaru == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Pilih gambar terlebih dahulu')));
      return;
    }

    setState(() => _menyimpan = true); // tampilkan indikator loading
    try {
      final judul = _judul.text.trim();
      final deskripsi = _deskripsi.text.trim().isEmpty ? null : _deskripsi.text.trim();
      if (_modeEdit) {
        await photoService.updatePhoto(
            photo: widget.photo!, title: judul, description: deskripsi, newImage: _gambarBaru);
      } else {
        await photoService.createPhoto(title: judul, description: deskripsi, image: _gambarBaru!);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Foto tersimpan')));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  Widget _pratinjau() {
    if (_gambarBaru != null) {
      return Image.file(File(_gambarBaru!.path), fit: BoxFit.cover);
    }
    if (_modeEdit) {
      return Image.network(widget.photo!.imageUrl, fit: BoxFit.cover);
    }
    return const Center(child: Text('Belum ada gambar'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_modeEdit ? 'Edit Foto' : 'Tambah Foto')),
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
                  onPressed: _menyimpan ? null : () => _pilihGambar(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Galeri'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _menyimpan ? null : () => _pilihGambar(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Kamera'),
                ),
              ),
            ]),
            const SizedBox(height: 16),
            TextFormField(
              controller: _judul,
              enabled: !_menyimpan,
              maxLength: 100,
              decoration: const InputDecoration(labelText: 'Judul', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _deskripsi,
              enabled: !_menyimpan,
              maxLines: 3,
              decoration: const InputDecoration(
                  labelText: 'Deskripsi (opsional)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _menyimpan ? null : _simpan,
              child: _menyimpan
                  ? const SizedBox(
                      height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
