# Galeri Foto (PBO Flutter Gallery)

Aplikasi Galeri Foto berbasis Flutter dan Supabase untuk proyek kelompok mata kuliah Pemrograman Berorientasi Objek Kelas 3A - Kelompok 1.

## Anggota Kelompok & Peran

| NIM | Nama | Peran | Tanggung Jawab |
| :--- | :--- | :--- | :--- |
| 25090029 | Muhamad Zidna Fadla | Mahasiswa A | Repo & Integrasi |
| 25090032 | Raihan Putra Khairullah | Mahasiswa B | Data & Halaman Galeri |
| 25090014 | Aliza Rizki Beria | Mahasiswa C | Form & Dokumentasi |

## Cara Setup Supabase

1. Buat proyek baru di [Supabase](https://supabase.com/).
2. Buka menu **SQL Editor** di dashboard Supabase.
3. Salin dan jalankan skrip SQL yang tersedia di file `supabase/setup.sql` untuk membuat tabel `photos`, kebijakan RLS (*Row Level Security*), Realtime, dan bucket storage `photos`.
4. Masuk ke menu **Project Settings → API**, lalu catat **Project URL** dan **anon public key**.

## Cara Menjalankan Aplikasi

1. Clone repositori ini:
   ```bash
   git clone https://github.com/zhinea/pbo-flutter-gallery.git
   cd pbo-flutter-gallery
   ```
2. Pasang paket:
   ```bash
   flutter pub get
   ```
3. Salin `env.example.json` menjadi `env.json`, lalu isi URL dan anon key Supabase:
   ```bash
   cp env.example.json env.json
   ```
   File `env.json` tidak boleh di-commit (sudah ada di `.gitignore`).
4. Jalankan aplikasi:
   ```bash
   flutter run --dart-define-from-file=env.json
   ```
