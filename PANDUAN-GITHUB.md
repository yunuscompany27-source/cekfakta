# Panduan Penggunaan Git & Upload ke GitHub

## 1. Persiapan
- Pastikan Git sudah terpasang di komputer Anda (`git --version`).
- Buat repository baru (kosong, tanpa README) di [https://github.com](https://github.com), misalnya bernama `cekfakta-web`.

## 2. Inisialisasi & Upload Pertama Kali
Buka terminal di dalam folder root proyek `cekfakta/`:

```bash
# 1. Inisialisasi repository Git
git init

# 2. Pastikan branch utama bernama main
git branch -M main

# 3. Tambahkan seluruh file (file di .gitignore otomatis diabaikan)
git add .

# 4. Buat commit pertama
git commit -m "Initial commit: Platform CekFakta (HTML, Bootstrap 5, Supabase)"

# 5. Hubungkan ke repository GitHub Anda (ganti URL dengan repo Anda)
git remote add origin https://github.com/USERNAME/cekfakta-web.git

# 6. Push ke GitHub
git push -u origin main
```

## 3. Alur Update Kode Selanjutnya
Setiap kali Anda mengubah kode (misalnya menambah artikel atau memperbaiki tampilan):

```bash
git status
git add .
git commit -m "Deskripsi perubahan yang dilakukan"
git push
```

## 4. Catatan Keamanan Repository
- File `htdocs/js/config.js` hanya berisi `url` dan `anonKey` publik Supabase, yang memang aman berada di frontend selama RLS aktif.
- Jangan pernah melakukan commit file `.env` atau `service_role` key ke GitHub.
