import 'package:flutter/material.dart';
import '../models/photo.dart';

class DetailPhotoPage extends StatelessWidget {
    final Photo photo;

    const DetailPhotoPage({super.key, required this.photo});
    
    @override

    Widget build(BuildContext context) {
        return Scaffold(appBar: AppBar(title: Text(photo.title)));
    }
}