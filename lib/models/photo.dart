/// Model data satu foto. Dipakai oleh semua halaman dan service.
class Photo {
    final int id;
    final String title;
    final String? description; // boleh kosong (null safety)
    final String imageUrl; // alamat gambar untuk ditampilkan
    final String imagePath; // lokasi file, dipakai saat menghapus
    final DateTime createdAt;

    const Photo({
        required this.id,
        required this.title,
        this.description,
        required this.imageUrl,
        required this.imagePath,
        required this.createdAt,
    });

    /// Mengubah satu baris tabel (Map) menjadi objek Photo.
    factory Photo.fromMap(Map<String, dynamic> map) {
        return Photo(
            id: (map['id'] as num).toInt(),
            title: map['title'] as String,
            description: map['description'] as String?,
            imageUrl: map['image_url'] as String,
            imagePath: map['image_path'] as String,
            createdAt: DateTime.parse(map['created_at'] as String),
        );
    }
}