# CEKFAKTA — Platform Literasi Digital & Pemeriksaan Informasi

> **"Kenali Informasinya, Periksa Faktanya."**

CEKFAKTA adalah platform web literasi digital dan pemeriksaan informasi berbasis bukti yang dirancang untuk membantu masyarakat Indonesia mengenali berita palsu (hoaks), memeriksa kredibilitas sumber informasi, mempelajari panduan literasi digital, serta melaporkan informasi mencurigakan kepada tim pemeriksa fakta.

## Fitur Utama

- **Beranda (`index.html`)**: Ringkasan platform, tombol aksi cepat, statistik laporan agregat real-time (`get_public_stats`), hasil cek fakta terbaru, dan artikel edukasi terbaru.
- **Pemeriksaan Informasi (`cek-fakta.html`)**: Pencocokan klaim terhadap arsip pemeriksaan fakta terverifikasi (`Fakta`, `Hoaks`, `Menyesatkan`, `Belum Terverifikasi`), pencarian kata kunci, filter status, pagination, serta pengajuan tinjauan ke antrean admin (tidak mengklaim deteksi otomatis tanpa bukti).
- **Edukasi Literasi Digital (`edukasi.html`)**: Panduan mengenali hoaks, cek kredibilitas sumber/URL, deteksi manipulasi foto/video, serta daftar artikel edukasi dengan pencarian dan pagination.
- **Laporan Informasi (`laporan.html`)**: Formulir pelaporan informasi mencurigakan lengkap dengan upload bukti gambar ke Supabase Storage (`report-evidence`) dan perlindungan privasi pelapor via RLS.
- **Tentang Kami (`tentang.html`)**: Tujuan, visi, misi, manfaat literasi digital, dan informasi pengembang.
- **Autentikasi (`login.html`)**: Registrasi, login, logout, validasi formulir, dan pengelolaan sesi menggunakan Supabase Auth.
- **Dashboard Admin (`admin.html`)**: Dilindungi role `admin` dan RLS untuk mengelola laporan masyarakat, mempublikasikan hasil cek fakta bersumber bukti, mengelola artikel edukasi (CRUD), dan memantau log aktivitas.

## Teknologi

- **Frontend**: HTML5, CSS3, JavaScript (ES6+), Bootstrap 5.3, Bootstrap Icons
- **Backend & Database**: Supabase (PostgreSQL, Auth, Storage, Row Level Security)
- **Hosting Target**: InfinityFree (kompatibel 100% tanpa Node.js)
- **Version Control**: Git & GitHub

## Struktur Folder

```text
cekfakta/
├── .gitignore
├── README.md
├── docs/
│   ├── PANDUAN-GITHUB.md
│   ├── PANDUAN-INFINITYFREE.md
│   ├── PANDUAN-PENGUJIAN.md
│   └── PANDUAN-SUPABASE.md
├── sql/
│   └── schema.sql
└── htdocs/                 # Upload seluruh isi folder ini ke htdocs InfinityFree
    ├── index.html
    ├── cek-fakta.html
    ├── edukasi.html
    ├── laporan.html
    ├── tentang.html
    ├── login.html
    ├── admin.html
    ├── css/
    │   └── style.css
    └── js/
        ├── config.js       # Konfigurasi URL & Anon Key Supabase
        ├── supabase-client.js
        ├── components.js
        ├── home.js
        ├── cek-fakta.js
        ├── edukasi.js
        ├── laporan.js
        ├── auth.js
        └── admin.js
```

## Dokumentasi Lengkap

1. [Panduan Setup Supabase & Database](docs/PANDUAN-SUPABASE.md)
2. [Panduan Upload ke GitHub](docs/PANDUAN-GITHUB.md)
3. [Panduan Deployment ke InfinityFree](docs/PANDUAN-INFINITYFREE.md)
4. [Panduan Pengujian Seluruh Fitur](docs/PANDUAN-PENGUJIAN.md)
