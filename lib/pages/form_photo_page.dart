import 'package:flutter/material.dart';
import '../models/photo.dart';

class FormPhotoPage extends StatelessWidget {
  final Photo? photo; // null = mode tambah, terisi = mode edit
  const FormPhotoPage({super.key, this.photo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(photo == null ? 'Tambah Foto' : 'Edit Foto')),
      body: const Center(child: Text('Form dibuat di Minggu 2')),
    );
  }
}
