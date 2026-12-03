# Panduan Konfigurasi Supabase — CEKFAKTA

## 1. Membuat Project Supabase
1. Buka [https://supabase.com](https://supabase.com) dan masuk menggunakan akun Anda.
2. Klik **New Project**, pilih organisasi, isi nama project (misalnya `cekfakta-db`), buat password database yang kuat, pilih region terdekat (misalnya **Singapore / ap-southeast-1**), lalu klik **Create new project**.

## 2. Menjalankan Skema Database (`sql/schema.sql`)
1. Di sidebar kiri dashboard Supabase, buka menu **SQL Editor**.
2. Klik **New query**.
3. Salin seluruh isi file `sql/schema.sql` dari repository ini dan tempelkan ke editor.
4. Klik **Run** (atau `Ctrl + Enter`).
5. Pastikan muncul pesan sukses tanpa error. Skema ini otomatis membuat:
   - 5 tabel: `profiles`, `fact_checks`, `reports`, `articles`, `activity_logs`
   - Relasi & index performa
   - Trigger pembuatan profil otomatis saat user mendaftar
   - Fungsi RPC `get_public_stats()` untuk statistik aman tanpa membocorkan data pelapor
   - Kebijakan **Row Level Security (RLS)** pada seluruh tabel
   - Bucket Storage `report-evidence` untuk upload bukti gambar

## 3. Mengambil URL & Anon Key
1. Buka **Project Settings** (ikon roda gigi) > **API**.
2. Salin **Project URL** (contoh: `https://xyzcompany.supabase.co`).
3. Salin **anon / public** key.
4. **PERINGATAN KEAMANAN**: Jangan pernah menyalin atau menaruh `service_role` key ke file frontend (`htdocs/js/config.js`).

## 4. Menghubungkan ke Frontend (`htdocs/js/config.js`)
Buka `htdocs/js/config.js` dan isi kredensial Anda:

```javascript
const SUPABASE_CONFIG = {
    url: 'https://PROJECT_ID_ANDA.supabase.co',
    anonKey: 'ANON_KEY_PUBLIK_ANDA',
    storageBucket: 'report-evidence'
};
```

## 5. Mengatur Akun Admin Pertama
Demi keamanan, setiap pendaftaran akun baru otomatis diberi role `user`. Untuk menjadikan akun Anda sebagai `admin`:
1. Daftar akun melalui halaman `login.html` di website Anda.
2. Buka **SQL Editor** di Supabase, lalu jalankan perintah berikut (ganti email dengan email akun Anda):

```sql
UPDATE public.profiles
SET role = 'admin'
WHERE email = 'email-admin@contoh.com';
```

3. Logout lalu login kembali di website. Tombol **Dashboard Admin** akan muncul di navbar.

## 6. Pengaturan Auth URL (Setelah Online)
1. Buka **Authentication > URL Configuration** di Supabase.
2. Isi **Site URL** dengan alamat domain InfinityFree Anda (misalnya `https://cekfakta.rf.gd`).
3. Tambahkan domain tersebut ke **Redirect URLs**.
