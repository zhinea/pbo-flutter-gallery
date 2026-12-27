import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/photo.dart';

class PhotoService {
  final SupabaseClient _client = Supabase.instance.client;
  static const String _table = 'photos';
  static const String _bucket = 'photos';

  Stream<List<Photo>> streamPhotos() {
    return _client
        .from(_table)
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) => rows.map(_mapToPhoto).toList());
  }

  Future<List<Photo>> getPhotos({String? keyword}) async {
    var query = _client.from(_table).select();
    if (keyword != null && keyword.trim().isNotEmpty) {
      query = query.ilike('title', '%${keyword.trim()}%');
    }
    final rows = await query.order('created_at', ascending: false);
    return (rows as List).map((e) => _mapToPhoto(e)).toList();
  }

  Future<Photo> createPhoto({
    required String title,
    String? description,
    required XFile image,
  }) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${image.name}';
    final filePath = 'uploads/$fileName';

    await _client.storage.from(_bucket).upload(filePath, File(image.path));
    final imageUrl = _client.storage.from(_bucket).getPublicUrl(filePath);

    final row = await _client
        .from(_table)
        .insert({
          'title': title,
          'description': description,
          'image_url': imageUrl,
          'image_path': filePath,
        })
        .select()
        .single();

    return _mapToPhoto(row);
  }

  Future<Photo> updatePhoto({
    required Photo photo,
    required String title,
    String? description,
    XFile? newImage,
  }) async {
    String imageUrl = photo.imageUrl;
    String imagePath = photo.imagePath;

    if (newImage != null) {
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${newImage.name}';
      final newPath = 'uploads/$fileName';

      await _client.storage.from(_bucket).upload(newPath, File(newImage.path));
      imageUrl = _client.storage.from(_bucket).getPublicUrl(newPath);

      if (photo.imagePath.isNotEmpty) {
        await _client.storage.from(_bucket).remove([photo.imagePath]);
      }
      imagePath = newPath;
    }

    final row = await _client
        .from(_table)
        .update({
          'title': title,
          'description': description,
          'image_url': imageUrl,
          'image_path': imagePath,
        })
        .eq('id', photo.id)
        .select()
        .single();

    return _mapToPhoto(row);
  }

  Future<void> deletePhoto(Photo photo) async {
    if (photo.imagePath.isNotEmpty) {
      await _client.storage.from(_bucket).remove([photo.imagePath]);
    }
    await _client.from(_table).delete().eq('id', photo.id);
  }

  Photo _mapToPhoto(Map<String, dynamic> map) {
    return Photo(
      id: map['id'] as int,
      title: map['title'] as String,
      description: map['description'] as String?,
      imageUrl: map['image_url'] as String,
      imagePath: map['image_path'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
