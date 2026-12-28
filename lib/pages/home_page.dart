import 'package:flutter/material.dart';

import '../app_info.dart';
import '../models/photo.dart';
import '../services/services.dart';
import 'detail_photo_page.dart';
import 'form_photo_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Stream<List<Photo>> _stream;
  String _kataKunci = '';

  @override
  void initState() {
    super.initState();
    // Stream disimpan di initState, bukan di build, supaya aplikasi
    // tidak berlangganan ulang ke database setiap kali layar digambar.
    _stream = photoService.streamPhotos();
  }

  void _muatUlang() => setState(() => _stream = photoService.streamPhotos());

  Future<void> _hapus(Photo photo) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus foto?'),
        content: Text('"${photo.title}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;

    try {
      await photoService.deletePhoto(photo);
      if (!mounted) return; // layar mungkin sudah ditutup selama menunggu
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Foto dihapus')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(appTitle),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari judul foto',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) =>
                  setState(() => _kataKunci = v.trim().toLowerCase()),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah foto',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FormPhotoPage()),
        ),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Photo>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Gagal memuat data:\n${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _muatUlang,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          // Pencarian dilakukan di aplikasi karena stream realtime
          // Supabase tidak mendukung filter teks.
          final foto = snapshot.data!
              .where((p) => p.title.toLowerCase().contains(_kataKunci))
              .toList();
          if (foto.isEmpty) {
            return Center(
              child: Text(_kataKunci.isEmpty
                  ? 'Belum ada foto'
                  : 'Tidak ada foto yang cocok'),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.8,
            ),
            itemCount: foto.length,
            itemBuilder: (context, i) => _kartu(foto[i]),
          );
        },
      ),
    );
  }

  Widget _kartu(Photo photo) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailPhotoPage(photo: photo)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Image.network(
                photo.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                const Center(child: Icon(Icons.broken_image)),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      photo.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Hapus',
                  onPressed: () => _hapus(photo),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}