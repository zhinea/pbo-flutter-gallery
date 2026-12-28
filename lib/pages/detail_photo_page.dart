import 'package:flutter/material.dart';
import '../models/photo.dart';
import 'form_photo_page.dart';

class DetailPhotoPage extends StatelessWidget {
    final Photo photo;
    const DetailPhotoPage({super.key, required this.photo});
    String _tanggal(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2,
    '0')}/${d.year}';
 
    @override
    Widget build(BuildContext context) {
        final teks = Theme.of(context).textTheme;
            return Scaffold(
            appBar: AppBar(
            title: Text(photo.title),
            actions: [
                IconButton(
                    icon: const Icon(Icons.edit),
                    tooltip: 'Edit',
                    // pushReplacement: setelah form disimpan, pengguna kembali ke
                    // halaman utama yang datanya sudah diperbarui.
                    onPressed: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => FormPhotoPage(photo: photo)),
                    ),
                ),
            ],
            ),
            body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                    ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                            photo.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const SizedBox(height: 200, child: Icon(Icons.broken_image,
                                size: 48)),
                        ),
                    ),
                    const SizedBox(height: 16),
                    Text(photo.title, style: teks.headlineSmall),
                    const SizedBox(height: 4),
                    Text('Ditambahkan ${_tanggal(photo.createdAt.toLocal())}', style:
                    teks.bodySmall),
                    const SizedBox(height: 12),
                    Text(photo.description ?? 'Tanpa deskripsi'),
                ],
            ),
        );
    }
}
