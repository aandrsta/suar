# Pemeriksaan Android • 18 Desember 2026

## Dua jalur belajar

1. Buka profil lama. Pastikan DevOps tetap menampilkan XP, riwayat jawaban dan jurnal yang tersimpan.
2. Dari bab kedelapan DevOps, pilih Web Dev di peta. Periksa bab Redaksi Nara, empat suar, dan 17 topik di Peta belajar. Buka referensi video dan dokumentasi dari bacaan opsional.
3. Jawab satu soal WEB-1, tulis catatan dan buka ulang aplikasi. Pastikan Web Dev tetap aktif. Kembali ke DevOps dan cocokkan catatan awal.
4. Selesaikan 17 quest Web Dev (50 soal, 500 XP). Periksa demo Kabar Nara dan pertanyaan wawancara. Coba berganti jalur lewat profil dan cek portofolio tiap jalur.

## Pembaruan kuis v2 • DevOps

Format kuis menggantikan isian bukti. Periksa 43 quest, 124 soal, 980 XP wajib dan 1.130 XP maksimum. Untuk pratinjau lokal jalankan `flutter test test/preview.dart`. Gambar peta dan MQ-3 tersimpan di build. Ketiga font dimuat dari aset aplikasi. Uji pembaruan di perangkat juga perlu memeriksa catatan lama, perpindahan materi ke kuis, keyboard, tombol salin per blok, dan pembukaan tautan browser.

## Hasil lokal versi awal

Pengembangan menggunakan Windows, Flutter 3.50.1, Dart 3.14 dan proyek Android Gradle yang sudah ada. APK debug berhasil dibangun. Arsip memuat 8 berkas JSON. Pratinjau peta dirender lewat widget test 390 × 844 dengan font host. Untuk mengulang, jalankan `flutter test test/preview.dart --dart-define=PREVIEW_FONT=C:/Windows/Fonts/arial.ttf` dan lihat `build/map-preview.png`.

Tes host mencakup alur profil hingga bab kedua, kegagalan dan lanjut saat melawan B1, ukuran 320 × 640 dan 412 × 915 dengan skala teks 200% pada profil dan peta, 32 quest wajib, 8 opsional, 960/1.080 XP, draf saat database dibuka ulang, transaksi gagal, ketukan ganda dan pemeriksaan struktur kampanye. Tes model memakai jawaban dari konten sehingga validasi pedagogis tetap memerlukan pemain.

Git Bash memeriksa sintaks 37 contoh shell. M1.1 berhasil memilih baris 404. M1.2 mengembalikan 0 untuk dua file valid termasuk path berspasi, dan 1 untuk file dua baris, file hilang serta data salah. Docker dan seluruh rangkaian lab Linux belum diuji dari awal sampai akhir.

## Keputusan implementasi

- Peta berupa pulau aktif dan daftar perjalanan vertikal. Sprite dan logo orisinal digambar lewat `lib/core/widgets/sea.dart` dan `logo.dart`. Semua bab memakai dasar ilustrasi yang sama dengan variasi warna, langit dan boss. Tidak ada paket gambar eksternal.
- Dungeon dan boss berbagi mesin soal di `quest_screen.dart` dan `campaign_controller.dart`. Tahap dan jumlah soal dibedakan oleh jenis quest. Tes host digabung dalam `season_test.dart` dan `widget_test.dart`.
- Progres dan draf disimpan sebagai JSON per ID di tabel records. Hadiah dan percobaan memiliki tabel tersendiri. XP bergantung pada bukti yang diisi pemain. Belum ada migrasi dari versi aplikasi terdahulu atau sinkronisasi eksternal.

## Belum terverifikasi

ADB tidak mendeteksi perangkat dan SDK lokal belum memiliki emulator. GitHub Actions belum dijalankan di remote. Jalankan pengujian berikut pada perangkat uji tanpa data penting. Catat model, versi Android, hasil, dan gejala kegagalan.

1. Gunakan `flutter devices` lalu `flutter test integration_test/season_test.dart -d <device-id>` untuk progres seluruh musim dan pembukaan ulang SQLite Android.
2. Instal APK debug pada target uji. Buka offline, rotasi ponsel, periksa portrait, input keyboard, pembaca layar, navigasi kembali dan mode minim gerak.
3. Salah jawab pada perisai kedua, tutup paksa dan buka lagi. Pastikan perisai pertama tetap pecah. Jawab satu soal, tutup, lanjut, lalu cek hadiah tunggal setelah replay.
4. Uji instalasi pembaruan di atas save lama saat build pembanding tersedia. Periksa penyimpanan penuh, pemulihan setelah ruang tersedia, dan status jurnal. Hindari uninstall pada perangkat yang menyimpan progres penting.
5. Minta pemain baru mengerjakan B1 dan menjelaskan status keluar tanpa jawaban contoh. Ulangi lab pada Linux bersih sampai demo B8. Uji CI lokal dan remote secara terpisah.
