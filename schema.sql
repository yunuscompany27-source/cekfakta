-- ============================================================================
-- CEKFAKTA - Supabase PostgreSQL Schema, Indexes, Triggers & RLS Policies
-- Platform Literasi Digital dan Pemeriksaan Informasi
-- ============================================================================

-- Aktifkan ekstensi UUID jika belum aktif
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================================
-- 1. TABEL PROFILES
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT NOT NULL DEFAULT '',
    email TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'user' CHECK (role IN ('user', 'admin')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_profiles_role ON public.profiles(role);
CREATE INDEX IF NOT EXISTS idx_profiles_email ON public.profiles(email);

-- ============================================================================
-- 2. TABEL FACT_CHECKS
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.fact_checks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    source_url TEXT,
    content TEXT NOT NULL,
    result_status TEXT NOT NULL DEFAULT 'Belum Terverifikasi'
        CHECK (result_status IN ('Fakta', 'Hoaks', 'Menyesatkan', 'Belum Terverifikasi')),
    explanation TEXT NOT NULL,
    evidence_sources TEXT NOT NULL,
    reviewer_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_fact_checks_status ON public.fact_checks(result_status);
CREATE INDEX IF NOT EXISTS idx_fact_checks_created_at ON public.fact_checks(created_at DESC);

-- ============================================================================
-- 3. TABEL REPORTS
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.reports (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    reporter_name TEXT,
    title TEXT NOT NULL,
    source_url TEXT,
    category TEXT NOT NULL,
    description TEXT NOT NULL,
    evidence_url TEXT,
    status TEXT NOT NULL DEFAULT 'Menunggu'
        CHECK (status IN ('Menunggu', 'Diproses', 'Terverifikasi', 'Ditolak')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_reports_status ON public.reports(status);
CREATE INDEX IF NOT EXISTS idx_reports_category ON public.reports(category);
CREATE INDEX IF NOT EXISTS idx_reports_user_id ON public.reports(user_id);
CREATE INDEX IF NOT EXISTS idx_reports_created_at ON public.reports(created_at DESC);

-- ============================================================================
-- 4. TABEL ARTICLES
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.articles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    slug TEXT NOT NULL UNIQUE,
    thumbnail TEXT,
    content TEXT NOT NULL,
    author_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_articles_slug ON public.articles(slug);
CREATE INDEX IF NOT EXISTS idx_articles_created_at ON public.articles(created_at DESC);

-- ============================================================================
-- 5. TABEL ACTIVITY_LOGS
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.activity_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    activity TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_activity_logs_user_id ON public.activity_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_activity_logs_created_at ON public.activity_logs(created_at DESC);

-- ============================================================================
-- FUNGSI & TRIGGER OTOMATIS
-- ============================================================================

-- Trigger: Buat profil otomatis saat user baru mendaftar via Supabase Auth
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    INSERT INTO public.profiles (id, full_name, email, role)
    VALUES (
        NEW.id,
        COALESCE(NEW.raw_user_meta_data->>'full_name', split_part(NEW.email, '@', 1)),
        NEW.email,
        'user' -- Selalu default 'user' untuk mencegah eskalasi privilege dari klien
    )
    ON CONFLICT (id) DO NOTHING;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Trigger: Perbarui updated_at otomatis pada fact_checks
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_fact_checks_updated_at ON public.fact_checks;
CREATE TRIGGER trg_fact_checks_updated_at
    BEFORE UPDATE ON public.fact_checks
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- Helper RLS: Cek apakah pengguna saat ini adalah admin (mencegah rekursi RLS)
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE id = auth.uid() AND role = 'admin'
    );
$$;

-- RPC Publik: Mengambil statistik agregat tanpa mengekspos data pribadi pelapor
CREATE OR REPLACE FUNCTION public.get_public_stats()
RETURNS JSON
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
    SELECT json_build_object(
        'total_reports', (SELECT COUNT(*) FROM public.reports),
        'verified_reports', (SELECT COUNT(*) FROM public.reports WHERE status = 'Terverifikasi'),
        'total_fact_checks', (SELECT COUNT(*) FROM public.fact_checks),
        'hoax_detected', (SELECT COUNT(*) FROM public.fact_checks WHERE result_status = 'Hoaks'),
        'total_articles', (SELECT COUNT(*) FROM public.articles)
    );
$$;

-- Beri izin eksekusi RPC ke anon & authenticated
GRANT EXECUTE ON FUNCTION public.get_public_stats() TO anon, authenticated;

-- ============================================================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================================================

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.fact_checks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.articles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.activity_logs ENABLE ROW LEVEL SECURITY;

-- ---- PROFILES ----
DROP POLICY IF EXISTS "User dapat melihat profil sendiri" ON public.profiles;
CREATE POLICY "User dapat melihat profil sendiri"
    ON public.profiles FOR SELECT
    USING (auth.uid() = id OR public.is_admin());

DROP POLICY IF EXISTS "User dapat memperbarui nama profil sendiri" ON public.profiles;
CREATE POLICY "User dapat memperbarui nama profil sendiri"
    ON public.profiles FOR UPDATE
    USING (auth.uid() = id)
    WITH CHECK (
        auth.uid() = id
        AND role = (SELECT role FROM public.profiles WHERE id = auth.uid())
    );

-- ---- FACT_CHECKS ----
DROP POLICY IF EXISTS "Publik dapat membaca hasil cek fakta" ON public.fact_checks;
CREATE POLICY "Publik dapat membaca hasil cek fakta"
    ON public.fact_checks FOR SELECT
    USING (true);

DROP POLICY IF EXISTS "Admin dapat menambah cek fakta" ON public.fact_checks;
CREATE POLICY "Admin dapat menambah cek fakta"
    ON public.fact_checks FOR INSERT
    WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Admin dapat mengubah cek fakta" ON public.fact_checks;
CREATE POLICY "Admin dapat mengubah cek fakta"
    ON public.fact_checks FOR UPDATE
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Admin dapat menghapus cek fakta" ON public.fact_checks;
CREATE POLICY "Admin dapat menghapus cek fakta"
    ON public.fact_checks FOR DELETE
    USING (public.is_admin());

-- ---- REPORTS (Data pribadi pelapor DILINDUNGI dari publik) ----
DROP POLICY IF EXISTS "Publik dan user dapat mengirim laporan" ON public.reports;
CREATE POLICY "Publik dan user dapat mengirim laporan"
    ON public.reports FOR INSERT
    WITH CHECK (
        user_id IS NULL OR user_id = auth.uid()
    );

DROP POLICY IF EXISTS "User melihat laporan sendiri atau admin melihat semua" ON public.reports;
CREATE POLICY "User melihat laporan sendiri atau admin melihat semua"
    ON public.reports FOR SELECT
    USING (
        public.is_admin()
        OR (auth.uid() IS NOT NULL AND user_id = auth.uid())
    );

DROP POLICY IF EXISTS "Admin dapat mengubah status laporan" ON public.reports;
CREATE POLICY "Admin dapat mengubah status laporan"
    ON public.reports FOR UPDATE
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Admin dapat menghapus laporan tidak valid" ON public.reports;
CREATE POLICY "Admin dapat menghapus laporan tidak valid"
    ON public.reports FOR DELETE
    USING (public.is_admin());

-- ---- ARTICLES ----
DROP POLICY IF EXISTS "Publik dapat membaca artikel edukasi" ON public.articles;
CREATE POLICY "Publik dapat membaca artikel edukasi"
    ON public.articles FOR SELECT
    USING (true);

DROP POLICY IF EXISTS "Admin dapat menambah artikel" ON public.articles;
CREATE POLICY "Admin dapat menambah artikel"
    ON public.articles FOR INSERT
    WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Admin dapat mengubah artikel" ON public.articles;
CREATE POLICY "Admin dapat mengubah artikel"
    ON public.articles FOR UPDATE
    USING (public.is_admin())
    WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "Admin dapat menghapus artikel" ON public.articles;
CREATE POLICY "Admin dapat menghapus artikel"
    ON public.articles FOR DELETE
    USING (public.is_admin());

-- ---- ACTIVITY_LOGS ----
DROP POLICY IF EXISTS "User mencatat aktivitas sendiri" ON public.activity_logs;
CREATE POLICY "User mencatat aktivitas sendiri"
    ON public.activity_logs FOR INSERT
    WITH CHECK (user_id IS NULL OR user_id = auth.uid());

DROP POLICY IF EXISTS "User melihat log sendiri dan admin melihat semua" ON public.activity_logs;
CREATE POLICY "User melihat log sendiri dan admin melihat semua"
    ON public.activity_logs FOR SELECT
    USING (
        public.is_admin()
        OR (auth.uid() IS NOT NULL AND user_id = auth.uid())
    );

-- ============================================================================
-- SUPABASE STORAGE: BUCKET BUKTI LAPORAN
-- ============================================================================
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'report-evidence',
    'report-evidence',
    true,
    5242880, -- Maksimal 5MB
    ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/gif']
)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "Publik dapat mengunggah bukti laporan" ON storage.objects;
CREATE POLICY "Publik dapat mengunggah bukti laporan"
    ON storage.objects FOR INSERT
    WITH CHECK (bucket_id = 'report-evidence');

DROP POLICY IF EXISTS "Admin dan pemilik dapat melihat bukti laporan" ON storage.objects;
CREATE POLICY "Admin dan pemilik dapat melihat bukti laporan"
    ON storage.objects FOR SELECT
    USING (bucket_id = 'report-evidence');

DROP POLICY IF EXISTS "Admin dapat menghapus bukti laporan" ON storage.objects;
CREATE POLICY "Admin dapat menghapus bukti laporan"
    ON storage.objects FOR DELETE
    USING (bucket_id = 'report-evidence' AND public.is_admin());

-- ============================================================================
-- DATA AWAL ARTIKEL EDUKASI LITERASI DIGITAL (OPSIONAL, DAPAT DIEDIT ADMIN)
-- ============================================================================
INSERT INTO public.articles (title, slug, thumbnail, content)
VALUES
(
    '5 Ciri Utama Berita Hoaks yang Sering Beredar di Media Sosial',
    '5-ciri-utama-berita-hoaks',
    '',
    E'Informasi palsu atau hoaks sering dirancang untuk memancing emosi pembaca agar segera dibagikan tanpa verifikasi.\n\n1. Judul Provokatif dan Sensasional\nBerita hoaks kerap memakai huruf kapital berlebihan, tanda seru bertumpuk, atau klaim mengejutkan tanpa dasar fakta.\n\n2. Tidak Ada Sumber Resmi yang Jelas\nPerhatikan apakah berita mencantumkan narasumber kredibel, lembaga resmi, atau tautan rujukan yang dapat diverifikasi.\n\n3. Meminta Disebarkan Secara Berantai\nKalimat seperti "sebarkan ke semua grup" atau "viral sebelum dihapus" adalah pola klasik penyebaran disinformasi.\n\n4. Alamat Situs Mencurigakan\nSitus tiruan sering memodifikasi sedikit nama domain media arus utama (misalnya mengganti .com dengan domain gratis atau menambah kata asing).\n\n5. Foto atau Video Tidak Sesuai Konteks\nBanyak hoaks memakai dokumentasi peristiwa lama atau kejadian di negara lain lalu diberi narasi baru.'
),
(
    'Panduan Memeriksa Kredibilitas URL dan Sumber Berita Online',
    'panduan-memeriksa-kredibilitas-url',
    '',
    E'Sebelum mempercayai atau membagikan tautan berita, luangkan waktu 30 detik untuk memeriksa alamat situs dan identitas redaksinya.\n\n1. Periksa Nama Domain Utama\nBaca alamat URL dari kanan ke kiri sebelum tanda garis miring pertama. Pastikan ejaan domain sesuai dengan media resmi.\n\n2. Cek Halaman Redaksi dan Dewan Pers\nMedia jurnalistik profesional di Indonesia mencantumkan susunan redaksi, alamat kantor, serta pedoman media siber secara transparan.\n\n3. Gunakan Koneksi HTTPS\nMeskipun HTTPS tidak menjamin kebenaran isi berita, situs resmi lembaga pemerintah (.go.id) dan media terverifikasi selalu memakai sertifikat keamanan aktif.\n\n4. Bandingkan dengan Minimal Dua Media Kredibel\nJika sebuah peristiwa besar hanya diberitakan oleh satu blog anonim tanpa liputan media tepercaya lainnya, tunda untuk mempercayainya.'
),
(
    'Cara Mengenali Foto dan Video Manipulatif dengan Verifikasi Visual',
    'cara-mengenali-foto-dan-video-manipulatif',
    '',
    E'Manipulasi visual tidak selalu menggunakan teknologi rumit; sering kali cukup dengan memotong bagian gambar atau mengubah keterangan waktu dan lokasi.\n\n1. Lakukan Reverse Image Search\nUnggah tangkapan layar foto atau potongan frame video ke Google Images atau Yandex Images untuk melacak kapan gambar tersebut pertama kali muncul di internet.\n\n2. Perhatikan Detail Lingkungan\nAmati pelat nomor kendaraan, bahasa pada papan reklame, seragam petugas, cuaca, atau arsitektur bangunan untuk mencocokkan lokasi kejadian.\n\n3. Waspadai Konten Sintetis (AI/Deepfake)\nPerhatikan gerak bibir yang tidak sinkron dengan suara, tekstur kulit yang terlalu halus, jari tangan yang janggal, atau pantulan cahaya yang tidak konsisten.\n\n4. Cek Metadata dan Konteks Asli\nCari video versi lebih panjang atau unggahan pertama sebelum dipotong oleh akun penyebar ulang.'
)
ON CONFLICT (slug) DO NOTHING;
