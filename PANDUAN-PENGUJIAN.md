# Panduan Pengujian Seluruh Fitur — CEKFAKTA

Lakukan pengujian berurutan berikut setelah website terhubung ke Supabase dan di-deploy ke InfinityFree (atau dijalankan melalui server lokal seperti Live Server / `php -S localhost:8000`).

## 1. Pengujian Beranda (`index.html`)
- [ ] Navbar tampil rapi, responsif di layar HP, dan tidak ada banner peringatan konfigurasi Supabase.
- [ ] Kartu statistik menampilkan angka dari database (bukan error atau `NaN`).
- [ ] Artikel edukasi awal dari `sql/schema.sql` tampil pada bagian **Artikel Edukasi Literasi Digital**.

## 2. Pengujian Registrasi & Login (`login.html`)
- [ ] Buka tab **Daftar**, isi nama lengkap, email valid, dan password minimal 6 karakter, lalu klik **Buat Akun**.
- [ ] Pastikan akun masuk ke **Authentication > Users** dan baris profil baru otomatis terbuat di tabel `public.profiles` dengan `role = 'user'`.
- [ ] Uji login menggunakan akun tersebut dan pastikan nama pengguna muncul di pojok kanan atas navbar.
- [ ] Uji tombol **Keluar** dan pastikan sesi berakhir.

## 3. Pengujian Laporan Informasi (`laporan.html`)
- [ ] Isi formulir laporan dengan judul, kategori, deskripsi, dan unggah gambar bukti (< 5 MB).
- [ ] Klik **Kirim Laporan** dan pastikan muncul notifikasi berhasil.
- [ ] Cek tabel `public.reports` di Supabase dan bucket Storage `report-evidence` untuk memastikan data dan file gambar tersimpan.
- [ ] Buka halaman dalam mode Incognito (tanpa login): pastikan data pelapor tidak dapat diakses oleh publik (terlindung RLS).

## 4. Pengujian Dashboard Admin (`admin.html`)
- [ ] Akses `admin.html` menggunakan akun `role = 'user'`: pastikan muncul pesan **Akses ditolak**.
- [ ] Ubah role akun Anda menjadi `'admin'` melalui SQL Editor Supabase, lalu login ulang.
- [ ] Akses `admin.html`:
  - [ ] Statistik laporan tampil akurat.
  - [ ] Lihat detail laporan beserta gambar bukti di modal.
  - [ ] Ubah status laporan (misalnya `Menunggu` -> `Diproses` -> `Terverifikasi`).
  - [ ] Klik tombol **Publikasikan ke Cek Fakta** pada salah satu laporan, lengkapi status (`Fakta`/`Hoaks`/`Menyesatkan`), penjelasan, dan **sumber bukti**, lalu simpan.
  - [ ] Uji tambah, edit, dan hapus artikel di tab **Artikel Edukasi**.
  - [ ] Uji hapus laporan tidak valid.
  - [ ] Cek tab **Log Aktivitas** untuk memastikan setiap aksi tercatat.

## 5. Pengujian Pemeriksaan Informasi (`cek-fakta.html`)
- [ ] Cari kata kunci atau status pada bagian **Riwayat Pemeriksaan Fakta** dan uji pagination.
- [ ] Klik **Lihat Detail** dan pastikan penjelasan serta tautan sumber bukti dapat diklik.
- [ ] Uji formulir **Periksa Informasi**:
  - [ ] Masukkan klaim yang sudah dipublikasikan admin -> sistem menampilkan hasil verifikasi beserta sumber bukti.
  - [ ] Masukkan klaim baru yang belum ada di arsip -> sistem menampilkan status **Belum Terverifikasi** dan menawarkan tombol **Ajukan untuk Ditinjau Admin**.

## 6. Pengujian Edukasi (`edukasi.html`) & Tentang Kami (`tentang.html`)
- [ ] Uji pencarian artikel, modal baca artikel lengkap, dan pagination di `edukasi.html`.
- [ ] Pastikan seluruh halaman tampil rapi pada ukuran layar desktop dan mobile.
