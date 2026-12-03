# Panduan Deployment ke InfinityFree

Seluruh file frontend berada di dalam folder `htdocs/` dan tidak memerlukan Node.js, sehingga kompatibel 100% dengan hosting InfinityFree.

## 1. Membuat Akun InfinityFree
1. Buka [https://www.infinityfree.com](https://www.infinityfree.com) dan klik **Register**.
2. Isi email dan kata sandi, lalu verifikasi alamat email Anda melalui tautan yang dikirimkan.

## 2. Membuat Hosting dan Domain / Subdomain
1. Setelah masuk ke Client Area InfinityFree, klik **Create Account**.
2. Pilih paket gratis (**Free Hosting**).
3. Pada bagian domain:
   - Gunakan **Subdomain Gratis** (misalnya `cekfakta-literasi.infinityfreeapp.com` atau `.rf.gd`), atau
   - Pilih **Custom Domain** jika Anda sudah memiliki domain sendiri (arahkan Nameserver domain ke `ns1.epizy.com` dan `ns2.epizy.com`).
4. Klik **Create Account** dan tunggu beberapa menit hingga status akun menjadi **Active**.

## 3. Menghubungkan Domain & SSL (HTTPS)
1. Buka detail akun hosting Anda di Client Area InfinityFree.
2. Masuk ke menu **Free SSL Certificates** untuk mengaktifkan sertifikat HTTPS (disarankan agar koneksi ke Supabase aman).

## 4. Upload File Website ke `htdocs`
Anda dapat memilih salah satu dari dua cara berikut:

### Cara A: Melalui File Manager (Browser)
1. Di halaman akun InfinityFree, klik **File Manager**.
2. Buka folder **`htdocs/`**.
3. Hapus file bawaan seperti `index2.html` jika ada.
4. Upload **seluruh isi** dari folder `cekfakta/htdocs/` (`index.html`, `cek-fakta.html`, `edukasi.html`, `laporan.html`, `tentang.html`, `login.html`, `admin.html`, folder `css/`, dan folder `js/`).
   > **Penting:** Pastikan `index.html` berada langsung di dalam `/htdocs/index.html`, bukan di `/htdocs/htdocs/index.html`.

### Cara B: Melalui FTP (FileZilla)
1. Catat **FTP Hostname**, **FTP Username**, dan **FTP Password** di panel akun InfinityFree.
2. Buka aplikasi **FileZilla**, masukkan kredensial FTP, lalu klik **Quickconnect**.
3. Di panel kanan (Remote site), buka folder `/htdocs/`.
4. Di panel kiri (Local site), buka folder `cekfakta/htdocs/` lalu seret seluruh isinya ke `/htdocs/`.

## 5. Menghubungkan Website ke Supabase
1. Pastikan file `htdocs/js/config.js` yang sudah di-upload berisi `url` dan `anonKey` project Supabase Anda.
2. Di dashboard Supabase (**Authentication > URL Configuration**), pastikan domain InfinityFree Anda sudah ditambahkan ke **Site URL** dan **Redirect URLs**.

## 6. Menguji Setelah Online
Buka domain Anda di browser (misalnya `https://namasitusanda.infinityfreeapp.com`) dan jalankan checklist pada [Panduan Pengujian](PANDUAN-PENGUJIAN.md).
