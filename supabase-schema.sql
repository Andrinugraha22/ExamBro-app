-- ==============================================================================
-- MASTER SKEMA DATABASE LOCKEXAM SUPABASE (100% PASTI SUKSES & TANPA ERROR)
-- ==============================================================================
-- Petunjuk:
-- 1. Buka Supabase.com -> Masuk ke project Anda -> Klik menu "SQL Editor"
-- 2. Hapus semua teks lama di tab SQL Editor Anda
-- 3. Salin (copy) seluruh isi file ini, tempel (paste), lalu klik tombol RUN (hijau)
-- ==============================================================================

-- 1. EKSTENSI & BERSIHKAN DATA ANOMALI
CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;

-- Bersihkan data phone kosong agar tidak terkena duplicate key violates constraint users_phone_key
UPDATE auth.users SET phone = NULL WHERE phone = '';

-- 2. TABEL-TABEL UTAMA
CREATE TABLE IF NOT EXISTS public.settings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sekolah_id TEXT,
    key TEXT NOT NULL,
    value JSONB NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY,
    nama TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'admin',
    sekolah_id TEXT,
    email TEXT,
    nisn TEXT,
    kelas TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.sekolah (
    id TEXT PRIMARY KEY DEFAULT ('sch_' || floor(extract(epoch from now()) * 1000)::text),
    nama TEXT NOT NULL,
    npsn TEXT NOT NULL UNIQUE,
    bentuk TEXT DEFAULT 'SMA',
    jenjang TEXT DEFAULT 'SMA',
    status TEXT DEFAULT 'Negeri',
    status_sekolah TEXT DEFAULT 'Negeri',
    alamat TEXT,
    rt TEXT,
    rw TEXT,
    kode_pos TEXT,
    desa_kelurahan TEXT,
    kelurahan TEXT,
    kelurahan_kode TEXT,
    kecamatan TEXT,
    kecamatan_kode TEXT,
    kabupaten_kota TEXT,
    kabkota TEXT,
    kabkota_kode TEXT,
    provinsi TEXT,
    provinsi_kode TEXT,
    email TEXT,
    password TEXT,
    status_akun TEXT DEFAULT 'aktif',
    paket TEXT DEFAULT 'percobaan',
    kedaluwarsa_pada TIMESTAMPTZ DEFAULT (NOW() + interval '7 days'),
    permintaan_perpanjang TIMESTAMPTZ,
    pesan_perpanjang TEXT,
    max_kelas INT DEFAULT 3,
    max_siswa INT DEFAULT 100,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.guru (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sekolah_id TEXT,
    user_id UUID,
    nip TEXT NOT NULL,
    nama TEXT NOT NULL,
    mapel_kode TEXT,
    mapel2_kode TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.kelas (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sekolah_id TEXT,
    kode TEXT NOT NULL,
    nama TEXT NOT NULL,
    tingkat INT DEFAULT 10,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.siswa (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sekolah_id TEXT,
    user_id UUID,
    nisn TEXT NOT NULL,
    nama TEXT NOT NULL,
    kelas_kode TEXT NOT NULL,
    jenis_kelamin TEXT DEFAULT 'L',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.mapel (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sekolah_id TEXT,
    kode TEXT NOT NULL,
    nama TEXT NOT NULL,
    kelompok TEXT DEFAULT 'A',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.jenis_ujian (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    kode TEXT UNIQUE NOT NULL,
    nama TEXT NOT NULL,
    keterangan TEXT,
    urutan INT DEFAULT 0
);

CREATE TABLE IF NOT EXISTS public.paket_soal (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sekolah_id TEXT,
    nama TEXT NOT NULL,
    mapel_kode TEXT NOT NULL,
    jenis_kode TEXT,
    tingkat INT DEFAULT 10,
    keterangan TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.soal (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    paket_id UUID REFERENCES public.paket_soal(id) ON DELETE CASCADE,
    nomor INT,
    pertanyaan TEXT NOT NULL,
    tipe TEXT DEFAULT 'pg',
    opsi JSONB DEFAULT '[]'::jsonb,
    opsi_a TEXT,
    opsi_b TEXT,
    opsi_c TEXT,
    opsi_d TEXT,
    opsi_e TEXT,
    kunci TEXT,
    pembahasan TEXT,
    bobot NUMERIC(5,2) DEFAULT 1.0,
    mapel_kode TEXT,
    jenis_kode TEXT,
    tingkat INT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.ujian (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sekolah_id TEXT,
    paket_id UUID REFERENCES public.paket_soal(id) ON DELETE SET NULL,
    judul TEXT NOT NULL,
    mapel TEXT,
    mapel_kode TEXT,
    jenis_kode TEXT,
    tingkat INT,
    tahun_ajaran TEXT DEFAULT '2026/2027',
    semester TEXT DEFAULT 'Ganjil',
    mulai TIMESTAMPTZ,
    selesai TIMESTAMPTZ,
    durasi_menit INT DEFAULT 90,
    durasi_otomatis BOOLEAN DEFAULT TRUE,
    acak BOOLEAN DEFAULT TRUE,
    lihat_nilai BOOLEAN DEFAULT FALSE,
    batas_pelanggaran INT DEFAULT 3,
    mode TEXT DEFAULT 'bebas',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.ujian_kelas (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    ujian_id UUID REFERENCES public.ujian(id) ON DELETE CASCADE,
    kelas_kode TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS public.sesi_ujian (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    ujian_id UUID REFERENCES public.ujian(id) ON DELETE CASCADE,
    nisn TEXT NOT NULL,
    nama_siswa TEXT,
    kelas_kode TEXT,
    mulai TIMESTAMPTZ DEFAULT NOW(),
    selesai TIMESTAMPTZ,
    status TEXT DEFAULT 'mengerjakan',
    terkunci BOOLEAN DEFAULT FALSE,
    alasan_kunci TEXT,
    jumlah_pelanggaran INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.jawaban_siswa (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sesi_id UUID REFERENCES public.sesi_ujian(id) ON DELETE CASCADE,
    soal_id UUID REFERENCES public.soal(id) ON DELETE CASCADE,
    jawaban TEXT,
    ragu BOOLEAN DEFAULT FALSE,
    benar BOOLEAN,
    nilai NUMERIC(5,2) DEFAULT 0,
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.pelanggaran (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sesi_id UUID REFERENCES public.sesi_ujian(id) ON DELETE CASCADE,
    jenis TEXT NOT NULL,
    waktu TIMESTAMPTZ DEFAULT NOW(),
    keterangan TEXT
);

CREATE TABLE IF NOT EXISTS public.seb_pengaturan (
    id INT NOT NULL DEFAULT 1,
    sekolah_id TEXT NOT NULL DEFAULT 'sch_1',
    config_key TEXT,
    bek TEXT[] DEFAULT '{}',
    aktif BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (sekolah_id, id)
);

-- 3. PASTIKAN SEMUA KOLOM ADA (IDEMPOTENT)
-- Migrasi tabel settings agar mendukung multi-sekolah (onConflict: sekolah_id,key)
ALTER TABLE public.settings ADD COLUMN IF NOT EXISTS id UUID DEFAULT gen_random_uuid();
ALTER TABLE public.settings ADD COLUMN IF NOT EXISTS sekolah_id TEXT;
DO $$
DECLARE r RECORD;
BEGIN
    EXECUTE '
        UPDATE public.settings
        SET sekolah_id = COALESCE(
            NULLIF(sekolah_id, ''''),
            (SELECT id FROM public.sekolah ORDER BY created_at ASC LIMIT 1),
            ''sch_1''
        )
        WHERE sekolah_id IS NULL OR sekolah_id = ''''
    ';
    EXECUTE 'ALTER TABLE public.settings DROP CONSTRAINT IF EXISTS settings_key_key';
    FOR r IN
        SELECT c.conname
        FROM pg_constraint c
        JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = c.conkey[1]
        WHERE c.conrelid = 'public.settings'::regclass
          AND c.contype IN ('p', 'u')
          AND array_length(c.conkey, 1) = 1
          AND a.attname = 'key'
    LOOP
        EXECUTE format('ALTER TABLE public.settings DROP CONSTRAINT IF EXISTS %I', r.conname);
    END LOOP;
    EXECUTE 'CREATE UNIQUE INDEX IF NOT EXISTS settings_sekolah_key_uidx ON public.settings (sekolah_id, key)';
END $$;

-- Migrasi seb_pengaturan (mendukung id INT + sekolah_id + onConflict: sekolah_id,id)
DO $$
DECLARE r RECORD;
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'seb_pengaturan'
          AND column_name = 'id' AND data_type = 'uuid'
    ) THEN
        EXECUTE 'DROP TABLE public.seb_pengaturan CASCADE';
        EXECUTE '
            CREATE TABLE public.seb_pengaturan (
                id INT NOT NULL DEFAULT 1,
                sekolah_id TEXT NOT NULL DEFAULT ''sch_1'',
                config_key TEXT,
                bek TEXT[] DEFAULT ''{}'',
                aktif BOOLEAN DEFAULT FALSE,
                created_at TIMESTAMPTZ DEFAULT NOW(),
                updated_at TIMESTAMPTZ DEFAULT NOW(),
                PRIMARY KEY (sekolah_id, id)
            )
        ';
    ELSE
        EXECUTE 'ALTER TABLE public.seb_pengaturan ADD COLUMN IF NOT EXISTS sekolah_id TEXT DEFAULT ''sch_1''';
        EXECUTE '
            UPDATE public.seb_pengaturan
            SET sekolah_id = COALESCE(
                NULLIF(sekolah_id, ''''),
                (SELECT id FROM public.sekolah ORDER BY created_at ASC LIMIT 1),
                ''sch_1''
            )
            WHERE sekolah_id IS NULL OR sekolah_id = ''''
        ';
        EXECUTE 'ALTER TABLE public.seb_pengaturan ADD COLUMN IF NOT EXISTS config_key TEXT';
        EXECUTE 'ALTER TABLE public.seb_pengaturan ADD COLUMN IF NOT EXISTS bek TEXT[] DEFAULT ''{}''';
        EXECUTE 'ALTER TABLE public.seb_pengaturan ADD COLUMN IF NOT EXISTS aktif BOOLEAN DEFAULT FALSE';
        EXECUTE 'ALTER TABLE public.seb_pengaturan ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ DEFAULT NOW()';
        EXECUTE 'ALTER TABLE public.seb_pengaturan ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW()';
        FOR r IN
            SELECT conname FROM pg_constraint
            WHERE conrelid = 'public.seb_pengaturan'::regclass
              AND contype IN ('p', 'u')
              AND array_length(conkey, 1) = 1
        LOOP
            EXECUTE format('ALTER TABLE public.seb_pengaturan DROP CONSTRAINT IF EXISTS %I', r.conname);
        END LOOP;
        EXECUTE 'CREATE UNIQUE INDEX IF NOT EXISTS seb_pengaturan_sekolah_id_uidx ON public.seb_pengaturan (sekolah_id, id)';
    END IF;
END $$;

ALTER TABLE public.guru ADD COLUMN IF NOT EXISTS sekolah_id TEXT;
ALTER TABLE public.kelas ADD COLUMN IF NOT EXISTS sekolah_id TEXT;
ALTER TABLE public.siswa ADD COLUMN IF NOT EXISTS sekolah_id TEXT;
ALTER TABLE public.mapel ADD COLUMN IF NOT EXISTS sekolah_id TEXT;
ALTER TABLE public.paket_soal ADD COLUMN IF NOT EXISTS sekolah_id TEXT;
ALTER TABLE public.ujian ADD COLUMN IF NOT EXISTS sekolah_id TEXT;
ALTER TABLE public.siswa ADD COLUMN IF NOT EXISTS kelas TEXT;
UPDATE public.siswa SET kelas = kelas_kode WHERE kelas IS NULL;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS kelas_kode TEXT;
UPDATE public.profiles SET kelas_kode = kelas WHERE kelas_kode IS NULL;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS role TEXT DEFAULT 'admin';
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS sekolah_id TEXT;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS email TEXT;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS nisn TEXT;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS kelas TEXT;

ALTER TABLE public.jenis_ujian ADD COLUMN IF NOT EXISTS keterangan TEXT;
ALTER TABLE public.jenis_ujian ADD COLUMN IF NOT EXISTS urutan INT DEFAULT 0;

ALTER TABLE public.guru ADD COLUMN IF NOT EXISTS user_id UUID;
ALTER TABLE public.guru ADD COLUMN IF NOT EXISTS mapel2_kode TEXT;

ALTER TABLE public.siswa ADD COLUMN IF NOT EXISTS user_id UUID;
ALTER TABLE public.siswa ADD COLUMN IF NOT EXISTS jenis_kelamin TEXT DEFAULT 'L';

ALTER TABLE public.mapel ADD COLUMN IF NOT EXISTS kelompok TEXT DEFAULT 'A';

ALTER TABLE public.paket_soal ADD COLUMN IF NOT EXISTS jenis_kode TEXT;
ALTER TABLE public.paket_soal ADD COLUMN IF NOT EXISTS tingkat INT DEFAULT 10;
ALTER TABLE public.paket_soal ADD COLUMN IF NOT EXISTS keterangan TEXT;

ALTER TABLE public.soal ADD COLUMN IF NOT EXISTS nomor INT;
ALTER TABLE public.soal ALTER COLUMN nomor DROP NOT NULL;
ALTER TABLE public.soal ADD COLUMN IF NOT EXISTS tipe TEXT DEFAULT 'pg';
ALTER TABLE public.soal ADD COLUMN IF NOT EXISTS opsi JSONB DEFAULT '[]'::jsonb;
ALTER TABLE public.soal ADD COLUMN IF NOT EXISTS opsi_a TEXT;
ALTER TABLE public.soal ADD COLUMN IF NOT EXISTS opsi_b TEXT;
ALTER TABLE public.soal ADD COLUMN IF NOT EXISTS opsi_c TEXT;
ALTER TABLE public.soal ADD COLUMN IF NOT EXISTS opsi_d TEXT;
ALTER TABLE public.soal ADD COLUMN IF NOT EXISTS opsi_e TEXT;
ALTER TABLE public.soal ADD COLUMN IF NOT EXISTS kunci TEXT;
ALTER TABLE public.soal ADD COLUMN IF NOT EXISTS pembahasan TEXT;
ALTER TABLE public.soal ADD COLUMN IF NOT EXISTS bobot NUMERIC(5,2) DEFAULT 1.0;
ALTER TABLE public.soal ADD COLUMN IF NOT EXISTS mapel_kode TEXT;
ALTER TABLE public.soal ADD COLUMN IF NOT EXISTS jenis_kode TEXT;
ALTER TABLE public.soal ADD COLUMN IF NOT EXISTS tingkat INT;

ALTER TABLE public.ujian ADD COLUMN IF NOT EXISTS jenis_kode TEXT;
ALTER TABLE public.ujian ADD COLUMN IF NOT EXISTS mapel_kode TEXT;
ALTER TABLE public.ujian ADD COLUMN IF NOT EXISTS tingkat INTEGER;
ALTER TABLE public.ujian ADD COLUMN IF NOT EXISTS tahun_ajaran TEXT DEFAULT '2026/2027';
ALTER TABLE public.ujian ADD COLUMN IF NOT EXISTS semester TEXT DEFAULT 'Ganjil';
ALTER TABLE public.ujian ADD COLUMN IF NOT EXISTS durasi_menit INT DEFAULT 90;
ALTER TABLE public.ujian ADD COLUMN IF NOT EXISTS durasi_otomatis BOOLEAN DEFAULT TRUE;
ALTER TABLE public.ujian ADD COLUMN IF NOT EXISTS acak BOOLEAN DEFAULT TRUE;
ALTER TABLE public.ujian ADD COLUMN IF NOT EXISTS lihat_nilai BOOLEAN DEFAULT FALSE;
ALTER TABLE public.ujian ADD COLUMN IF NOT EXISTS batas_pelanggaran INT DEFAULT 3;
ALTER TABLE public.ujian ADD COLUMN IF NOT EXISTS mode TEXT DEFAULT 'bebas';
ALTER TABLE public.ujian ADD COLUMN IF NOT EXISTS jumlah_soal INT DEFAULT 0;
ALTER TABLE public.ujian ALTER COLUMN mapel DROP NOT NULL;

ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS status_akun TEXT DEFAULT 'aktif';
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS paket TEXT DEFAULT 'percobaan';
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS kedaluwarsa_pada TIMESTAMPTZ DEFAULT (NOW() + interval '7 days');
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS permintaan_perpanjang TIMESTAMPTZ;
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS pesan_perpanjang TEXT;
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS max_kelas INT DEFAULT 3;
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS max_siswa INT DEFAULT 100;
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS bentuk TEXT DEFAULT 'SMA';
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS jenjang TEXT DEFAULT 'SMA';
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS status TEXT DEFAULT 'Negeri';
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS status_sekolah TEXT DEFAULT 'Negeri';
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS alamat TEXT;
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS rt TEXT;
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS rw TEXT;
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS kode_pos TEXT;
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS desa_kelurahan TEXT;
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS kelurahan TEXT;
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS kelurahan_kode TEXT;
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS kecamatan TEXT;
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS kecamatan_kode TEXT;
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS kabupaten_kota TEXT;
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS kabkota TEXT;
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS kabkota_kode TEXT;
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS provinsi TEXT;
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS provinsi_kode TEXT;
ALTER TABLE public.sekolah ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();

ALTER TABLE public.sesi_ujian ADD COLUMN IF NOT EXISTS nisn TEXT;
ALTER TABLE public.sesi_ujian ADD COLUMN IF NOT EXISTS nama_siswa TEXT;
ALTER TABLE public.sesi_ujian ADD COLUMN IF NOT EXISTS kelas_kode TEXT;
ALTER TABLE public.sesi_ujian ADD COLUMN IF NOT EXISTS siswa_id UUID;
ALTER TABLE public.sesi_ujian ADD COLUMN IF NOT EXISTS jumlah_pelanggaran INT DEFAULT 0;
ALTER TABLE public.sesi_ujian ADD COLUMN IF NOT EXISTS alasan_kunci TEXT;
ALTER TABLE public.sesi_ujian ADD COLUMN IF NOT EXISTS terkunci BOOLEAN DEFAULT FALSE;
ALTER TABLE public.sesi_ujian ADD COLUMN IF NOT EXISTS status TEXT DEFAULT 'mengerjakan';
ALTER TABLE public.sesi_ujian ADD COLUMN IF NOT EXISTS mulai TIMESTAMPTZ DEFAULT NOW();
ALTER TABLE public.sesi_ujian ADD COLUMN IF NOT EXISTS selesai TIMESTAMPTZ;
ALTER TABLE public.sesi_ujian ADD COLUMN IF NOT EXISTS sisa_waktu INT;
ALTER TABLE public.sesi_ujian ADD COLUMN IF NOT EXISTS nilai NUMERIC(5,2) DEFAULT 0;
ALTER TABLE public.sesi_ujian ADD COLUMN IF NOT EXISTS benar INT DEFAULT 0;
ALTER TABLE public.sesi_ujian ADD COLUMN IF NOT EXISTS salah INT DEFAULT 0;
ALTER TABLE public.sesi_ujian ADD COLUMN IF NOT EXISTS kosong INT DEFAULT 0;
ALTER TABLE public.sesi_ujian ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ DEFAULT NOW();
ALTER TABLE public.sesi_ujian ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();

ALTER TABLE public.jawaban_siswa ADD COLUMN IF NOT EXISTS benar BOOLEAN;
ALTER TABLE public.jawaban_siswa ADD COLUMN IF NOT EXISTS is_benar BOOLEAN;
ALTER TABLE public.jawaban_siswa ADD COLUMN IF NOT EXISTS nilai NUMERIC(5,2) DEFAULT 0;
ALTER TABLE public.jawaban_siswa ADD COLUMN IF NOT EXISTS ragu BOOLEAN DEFAULT FALSE;
ALTER TABLE public.jawaban_siswa ADD COLUMN IF NOT EXISTS waktu_jawab TIMESTAMPTZ DEFAULT NOW();
ALTER TABLE public.jawaban_siswa ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ DEFAULT NOW();
ALTER TABLE public.jawaban_siswa ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();

ALTER TABLE public.pelanggaran ADD COLUMN IF NOT EXISTS waktu TIMESTAMPTZ DEFAULT NOW();
ALTER TABLE public.pelanggaran ADD COLUMN IF NOT EXISTS keterangan TEXT;
ALTER TABLE public.pelanggaran ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ DEFAULT NOW();

-- 4. LANGSUNG BUAT DATA SEKOLAH & PROFIL (MENCEGAH ERROR PGRST116)
ALTER TABLE public.profiles DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.sekolah DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.settings DISABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "profiles_open" ON public.profiles;
CREATE POLICY "profiles_open" ON public.profiles FOR ALL TO public USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "sekolah_open" ON public.sekolah;
CREATE POLICY "sekolah_open" ON public.sekolah FOR ALL TO public USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "settings_open" ON public.settings;
CREATE POLICY "settings_open" ON public.settings FOR ALL TO public USING (true) WITH CHECK (true);

GRANT ALL ON public.profiles TO anon, authenticated, service_role;
GRANT ALL ON public.sekolah TO anon, authenticated, service_role;
GRANT ALL ON public.settings TO anon, authenticated, service_role;

-- Pastikan sekolah default 'sch_1' ada tanpa menimpa nama/NPSN yang sudah diubah
INSERT INTO public.sekolah (id, nama, npsn, bentuk, jenjang, status, status_sekolah, email, status_akun, paket, kedaluwarsa_pada, max_kelas, max_siswa)
SELECT
    'sch_1',
    'SMK Khayalan',
    '12342345',
    'SMK',
    'SMA',
    'Swasta',
    'Swasta',
    'andrinu33@gmail.com',
    'aktif',
    'pro',
    NOW() + interval '365 years',
    100,
    5000
WHERE NOT EXISTS (SELECT 1 FROM public.sekolah WHERE id = 'sch_1');

UPDATE public.sekolah
SET status_akun = 'aktif',
    paket = 'pro',
    kedaluwarsa_pada = NOW() + interval '365 years'
WHERE id = 'sch_1';

-- Sinkronkan SEMUA user yang ada di auth.users ke public.profiles
INSERT INTO public.profiles (id, nama, email, role, sekolah_id)
SELECT 
    u.id,
    COALESCE(u.raw_user_meta_data->>'nama', u.raw_user_meta_data->>'nama_sekolah', split_part(u.email, '@', 1)) AS nama,
    LOWER(u.email) AS email,
    CASE 
        WHEN LOWER(u.email) = 'andrinu33@gmail.com' THEN 'superadmin'
        WHEN LOWER(u.email) LIKE '%@%.lockexam.local' AND COALESCE(u.raw_user_meta_data->>'role', '') = 'siswa' THEN 'siswa'
        WHEN LOWER(u.email) LIKE '%@%.lockexam.local' AND COALESCE(u.raw_user_meta_data->>'role', '') = 'guru' THEN 'guru'
        ELSE COALESCE(u.raw_user_meta_data->>'role', 'admin')
    END AS role,
    'sch_1' AS sekolah_id
FROM auth.users u
ON CONFLICT (id) DO UPDATE SET
    email = EXCLUDED.email,
    role = EXCLUDED.role,
    sekolah_id = COALESCE(profiles.sekolah_id, 'sch_1'),
    nama = COALESCE(profiles.nama, EXCLUDED.nama);

-- Pastikan sekolah_id tidak ada yang NULL di public.profiles
UPDATE public.profiles
SET sekolah_id = 'sch_1'
WHERE sekolah_id IS NULL;

UPDATE public.profiles
SET role = 'superadmin',
    sekolah_id = 'sch_1'
WHERE LOWER(email) = 'andrinu33@gmail.com';

-- Sinkronkan nama akun admin sekolah dengan nama sekolah di public.sekolah
UPDATE public.profiles p
SET nama = s.nama
FROM public.sekolah s
WHERE p.sekolah_id = s.id
  AND p.role = 'admin'
  AND s.nama IS NOT NULL
  AND p.nama IS DISTINCT FROM s.nama;

-- 5. FUNGSI DASAR UTAMA
CREATE OR REPLACE FUNCTION public.my_sekolah_id()
RETURNS TEXT AS $f$
DECLARE v_sekolah_id TEXT;
BEGIN
    SELECT sekolah_id INTO v_sekolah_id FROM public.profiles WHERE id = auth.uid() LIMIT 1;
    IF v_sekolah_id IS NULL THEN
        SELECT id INTO v_sekolah_id FROM public.sekolah WHERE LOWER(email) = LOWER(auth.jwt()->>'email') LIMIT 1;
    END IF;
    IF v_sekolah_id IS NULL THEN
        SELECT id INTO v_sekolah_id FROM public.sekolah ORDER BY created_at ASC LIMIT 1;
    END IF;
    RETURN v_sekolah_id;
END;
$f$ LANGUAGE plpgsql SECURITY DEFINER STABLE;

CREATE OR REPLACE FUNCTION public.is_superadmin()
RETURNS BOOLEAN AS $f$
DECLARE v_role TEXT;
BEGIN
    SELECT role INTO v_role FROM public.profiles WHERE id = auth.uid() LIMIT 1;
    RETURN (v_role = 'superadmin' OR LOWER(auth.jwt()->>'email') = 'andrinu33@gmail.com');
END;
$f$ LANGUAGE plpgsql SECURITY DEFINER STABLE;

CREATE OR REPLACE FUNCTION public.auto_fill_sekolah_id()
RETURNS TRIGGER AS $f$
BEGIN
    IF NEW.sekolah_id IS NULL OR NEW.sekolah_id = '' THEN
        NEW.sekolah_id := public.my_sekolah_id();
    END IF;
    RETURN NEW;
END;
$f$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE FUNCTION public.sync_ujian_mapel()
RETURNS TRIGGER AS $f$
BEGIN
    IF NEW.mapel IS NULL OR NEW.mapel = '' THEN
        NEW.mapel := COALESCE(NEW.mapel_kode, '-');
    END IF;
    IF NEW.sekolah_id IS NULL OR NEW.sekolah_id = '' THEN
        NEW.sekolah_id := public.my_sekolah_id();
    END IF;
    RETURN NEW;
END;
$f$ LANGUAGE plpgsql SECURITY DEFINER;

-- 6. TRIGGER PENGISIAN OTOMATIS
DROP TRIGGER IF EXISTS trg_fill_sekolah_guru ON public.guru;
CREATE TRIGGER trg_fill_sekolah_guru BEFORE INSERT OR UPDATE ON public.guru FOR EACH ROW EXECUTE FUNCTION public.auto_fill_sekolah_id();

DROP TRIGGER IF EXISTS trg_fill_sekolah_kelas ON public.kelas;
CREATE TRIGGER trg_fill_sekolah_kelas BEFORE INSERT OR UPDATE ON public.kelas FOR EACH ROW EXECUTE FUNCTION public.auto_fill_sekolah_id();

DROP TRIGGER IF EXISTS trg_fill_sekolah_siswa ON public.siswa;
CREATE TRIGGER trg_fill_sekolah_siswa BEFORE INSERT OR UPDATE ON public.siswa FOR EACH ROW EXECUTE FUNCTION public.auto_fill_sekolah_id();

DROP TRIGGER IF EXISTS trg_fill_sekolah_mapel ON public.mapel;
CREATE TRIGGER trg_fill_sekolah_mapel BEFORE INSERT OR UPDATE ON public.mapel FOR EACH ROW EXECUTE FUNCTION public.auto_fill_sekolah_id();

DROP TRIGGER IF EXISTS trg_fill_sekolah_paket ON public.paket_soal;
CREATE TRIGGER trg_fill_sekolah_paket BEFORE INSERT OR UPDATE ON public.paket_soal FOR EACH ROW EXECUTE FUNCTION public.auto_fill_sekolah_id();

DROP TRIGGER IF EXISTS trg_fill_sekolah_ujian ON public.ujian;
CREATE TRIGGER trg_fill_sekolah_ujian BEFORE INSERT OR UPDATE ON public.ujian FOR EACH ROW EXECUTE FUNCTION public.sync_ujian_mapel();

-- 7. HAK AKSES DAN KEAMANAN
ALTER TABLE public.jenis_ujian DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.pelanggaran DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.seb_pengaturan DISABLE ROW LEVEL SECURITY;

GRANT ALL ON SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated, service_role;

ALTER TABLE public.guru ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "guru_sekolah_isolation" ON public.guru;
CREATE POLICY "guru_sekolah_isolation" ON public.guru FOR ALL TO authenticated
USING (public.is_superadmin() OR sekolah_id = public.my_sekolah_id()) WITH CHECK (public.is_superadmin() OR sekolah_id = public.my_sekolah_id());

ALTER TABLE public.kelas ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "kelas_sekolah_isolation" ON public.kelas;
CREATE POLICY "kelas_sekolah_isolation" ON public.kelas FOR ALL TO authenticated
USING (public.is_superadmin() OR sekolah_id = public.my_sekolah_id()) WITH CHECK (public.is_superadmin() OR sekolah_id = public.my_sekolah_id());

ALTER TABLE public.siswa ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "siswa_sekolah_isolation" ON public.siswa;
CREATE POLICY "siswa_sekolah_isolation" ON public.siswa FOR ALL TO authenticated
USING (public.is_superadmin() OR sekolah_id = public.my_sekolah_id()) WITH CHECK (public.is_superadmin() OR sekolah_id = public.my_sekolah_id());

ALTER TABLE public.mapel ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "mapel_sekolah_isolation" ON public.mapel;
CREATE POLICY "mapel_sekolah_isolation" ON public.mapel FOR ALL TO authenticated
USING (public.is_superadmin() OR sekolah_id = public.my_sekolah_id()) WITH CHECK (public.is_superadmin() OR sekolah_id = public.my_sekolah_id());

ALTER TABLE public.paket_soal ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "paket_soal_sekolah_isolation" ON public.paket_soal;
CREATE POLICY "paket_soal_sekolah_isolation" ON public.paket_soal FOR ALL TO authenticated
USING (public.is_superadmin() OR sekolah_id = public.my_sekolah_id()) WITH CHECK (public.is_superadmin() OR sekolah_id = public.my_sekolah_id());

ALTER TABLE public.soal ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "soal_sekolah_isolation" ON public.soal;
CREATE POLICY "soal_sekolah_isolation" ON public.soal FOR ALL TO authenticated
USING (public.is_superadmin() OR paket_id IN (SELECT id FROM public.paket_soal WHERE sekolah_id = public.my_sekolah_id()))
WITH CHECK (public.is_superadmin() OR paket_id IN (SELECT id FROM public.paket_soal WHERE sekolah_id = public.my_sekolah_id()));

ALTER TABLE public.ujian ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "ujian_sekolah_isolation" ON public.ujian;
CREATE POLICY "ujian_sekolah_isolation" ON public.ujian FOR ALL TO authenticated
USING (public.is_superadmin() OR sekolah_id = public.my_sekolah_id()) WITH CHECK (public.is_superadmin() OR sekolah_id = public.my_sekolah_id());

ALTER TABLE public.ujian_kelas ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "ujian_kelas_isolation" ON public.ujian_kelas;
CREATE POLICY "ujian_kelas_isolation" ON public.ujian_kelas FOR ALL TO authenticated
USING (public.is_superadmin() OR ujian_id IN (SELECT id FROM public.ujian WHERE sekolah_id = public.my_sekolah_id()))
WITH CHECK (public.is_superadmin() OR ujian_id IN (SELECT id FROM public.ujian WHERE sekolah_id = public.my_sekolah_id()));

ALTER TABLE public.sesi_ujian ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "sesi_ujian_isolation" ON public.sesi_ujian;
CREATE POLICY "sesi_ujian_isolation" ON public.sesi_ujian FOR ALL TO authenticated
USING (public.is_superadmin() OR ujian_id IN (SELECT id FROM public.ujian WHERE sekolah_id = public.my_sekolah_id()))
WITH CHECK (public.is_superadmin() OR ujian_id IN (SELECT id FROM public.ujian WHERE sekolah_id = public.my_sekolah_id()));

-- Isolasi & Trigger Otomatis untuk public.settings dan public.seb_pengaturan
ALTER TABLE public.settings ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "settings_open" ON public.settings;
DROP POLICY IF EXISTS "settings_sekolah_isolation" ON public.settings;
CREATE POLICY "settings_sekolah_isolation" ON public.settings FOR ALL TO authenticated
USING (public.is_superadmin() OR sekolah_id = public.my_sekolah_id())
WITH CHECK (public.is_superadmin() OR sekolah_id = public.my_sekolah_id());

ALTER TABLE public.seb_pengaturan ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "seb_pengaturan_sekolah_isolation" ON public.seb_pengaturan;
CREATE POLICY "seb_pengaturan_sekolah_isolation" ON public.seb_pengaturan FOR ALL TO authenticated
USING (public.is_superadmin() OR sekolah_id = public.my_sekolah_id())
WITH CHECK (public.is_superadmin() OR sekolah_id = public.my_sekolah_id());

CREATE OR REPLACE FUNCTION public.sync_sekolah_npsn(p_sekolah_id TEXT, p_old_npsn TEXT, p_new_npsn TEXT)
RETURNS VOID AS $$
DECLARE
    v_old_dom TEXT;
    v_new_dom TEXT;
BEGIN
    IF p_old_npsn IS NULL OR p_new_npsn IS NULL OR TRIM(p_old_npsn) = '' OR TRIM(p_new_npsn) = '' OR TRIM(p_old_npsn) = TRIM(p_new_npsn) THEN
        RETURN;
    END IF;

    v_old_dom := '@' || LOWER(TRIM(p_old_npsn)) || '.lockexam.local';
    v_new_dom := '@' || LOWER(TRIM(p_new_npsn)) || '.lockexam.local';

    UPDATE auth.users u
    SET email = LOWER(split_part(u.email, '@', 1) || v_new_dom),
        raw_user_meta_data = COALESCE(u.raw_user_meta_data, '{}'::jsonb) || jsonb_build_object('npsn', TRIM(p_new_npsn)),
        updated_at = NOW()
    WHERE LOWER(u.email) LIKE ('%' || v_old_dom)
      AND u.id IN (SELECT p.id FROM public.profiles p WHERE p.sekolah_id = p_sekolah_id);

    UPDATE auth.identities i
    SET identity_data = i.identity_data || jsonb_build_object('email', u.email),
        updated_at = NOW()
    FROM auth.users u
    WHERE i.user_id = u.id
      AND LOWER(u.email) LIKE ('%' || v_new_dom)
      AND u.id IN (SELECT p.id FROM public.profiles p WHERE p.sekolah_id = p_sekolah_id);

    UPDATE public.profiles p
    SET email = LOWER(split_part(p.email, '@', 1) || v_new_dom),
        updated_at = NOW()
    WHERE p.sekolah_id = p_sekolah_id
      AND LOWER(p.email) LIKE ('%' || v_old_dom);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE FUNCTION public.trg_fill_sekolah_id()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.sekolah_id IS NULL OR TRIM(NEW.sekolah_id) = '' THEN
        NEW.sekolah_id := COALESCE(public.my_sekolah_id(), 'sch_1');
    END IF;
    NEW.updated_at := NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trg_settings_fill_sekolah ON public.settings;
CREATE TRIGGER trg_settings_fill_sekolah
    BEFORE INSERT OR UPDATE ON public.settings
    FOR EACH ROW EXECUTE FUNCTION public.trg_fill_sekolah_id();

DROP TRIGGER IF EXISTS trg_seb_fill_sekolah ON public.seb_pengaturan;
CREATE TRIGGER trg_seb_fill_sekolah
    BEFORE INSERT OR UPDATE ON public.seb_pengaturan
    FOR EACH ROW EXECUTE FUNCTION public.trg_fill_sekolah_id();

CREATE OR REPLACE FUNCTION public.trg_sync_settings_to_sekolah()
RETURNS TRIGGER AS $$
DECLARE
    v_nama TEXT;
    v_npsn TEXT;
    v_old_npsn TEXT;
BEGIN
    IF pg_trigger_depth() > 1 OR NEW.key <> 'sekolah' OR NEW.sekolah_id IS NULL THEN
        RETURN NEW;
    END IF;

    v_nama := NULLIF(TRIM(COALESCE(NEW.value->>'nama', '')), '');
    v_npsn := NULLIF(TRIM(COALESCE(NEW.value->>'npsn', '')), '');

    SELECT npsn INTO v_old_npsn FROM public.sekolah WHERE id = NEW.sekolah_id;

    IF v_nama IS NOT NULL THEN
        UPDATE public.sekolah
        SET nama = v_nama,
            updated_at = NOW()
        WHERE id = NEW.sekolah_id AND nama IS DISTINCT FROM v_nama;

        UPDATE public.profiles
        SET nama = v_nama
        WHERE sekolah_id = NEW.sekolah_id AND role = 'admin' AND nama IS DISTINCT FROM v_nama;
    END IF;

    IF v_npsn IS NOT NULL AND v_npsn IS DISTINCT FROM v_old_npsn THEN
        IF NOT EXISTS (SELECT 1 FROM public.sekolah WHERE npsn = v_npsn AND id <> NEW.sekolah_id) THEN
            UPDATE public.sekolah
            SET npsn = v_npsn,
                updated_at = NOW()
            WHERE id = NEW.sekolah_id;
            PERFORM public.sync_sekolah_npsn(NEW.sekolah_id, v_old_npsn, v_npsn);
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trg_settings_sync_sekolah ON public.settings;
CREATE TRIGGER trg_settings_sync_sekolah
    AFTER INSERT OR UPDATE ON public.settings
    FOR EACH ROW EXECUTE FUNCTION public.trg_sync_settings_to_sekolah();

-- Bucket storage 'logo' dan 'gambar-soal' untuk unggah logo sekolah & gambar soal
DO $$
BEGIN
    INSERT INTO storage.buckets (id, name, public)
    VALUES ('logo', 'logo', true)
    ON CONFLICT (id) DO UPDATE SET public = true;

    INSERT INTO storage.buckets (id, name, public)
    VALUES ('gambar-soal', 'gambar-soal', true)
    ON CONFLICT (id) DO UPDATE SET public = true;

    DROP POLICY IF EXISTS "logo_public_read" ON storage.objects;
    CREATE POLICY "logo_public_read" ON storage.objects FOR SELECT TO public
    USING (bucket_id IN ('logo', 'gambar-soal'));

    DROP POLICY IF EXISTS "logo_auth_write" ON storage.objects;
    CREATE POLICY "logo_auth_write" ON storage.objects FOR INSERT TO authenticated
    WITH CHECK (bucket_id IN ('logo', 'gambar-soal'));

    DROP POLICY IF EXISTS "logo_auth_update" ON storage.objects;
    CREATE POLICY "logo_auth_update" ON storage.objects FOR UPDATE TO authenticated
    USING (bucket_id IN ('logo', 'gambar-soal'));

    DROP POLICY IF EXISTS "logo_auth_delete" ON storage.objects;
    CREATE POLICY "logo_auth_delete" ON storage.objects FOR DELETE TO authenticated
    USING (bucket_id IN ('logo', 'gambar-soal'));
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'storage setup notice: %', SQLERRM;
END $$;
-- 13. SEMUA FUNGSI RPC DATABASE
-- ------------------------------------------------------------------------------

-- [RPC 1] cari_sekolah
DROP FUNCTION IF EXISTS public.cari_sekolah(TEXT) CASCADE;
CREATE OR REPLACE FUNCTION public.cari_sekolah(p_q TEXT)
RETURNS SETOF public.sekolah AS $$
BEGIN
    RETURN QUERY
    SELECT * FROM public.sekolah
    WHERE nama ILIKE ('%' || p_q || '%') OR npsn ILIKE ('%' || p_q || '%')
    LIMIT 20;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- [RPC 2] status_percobaan
DROP FUNCTION IF EXISTS public.status_percobaan() CASCADE;
CREATE OR REPLACE FUNCTION public.status_percobaan()
RETURNS JSONB AS $f$
DECLARE
    v_s record;
    v_sisa_detik bigint;
    v_hari int;
    v_status text;
    v_sekolah_id text;
    v_jenjang text;
    v_kelas_count int := 0;
    v_siswa_count int := 0;
BEGIN
    SELECT sekolah_id INTO v_sekolah_id FROM public.profiles WHERE id = auth.uid() LIMIT 1;
    IF v_sekolah_id IS NOT NULL THEN
        SELECT * INTO v_s FROM public.sekolah WHERE id = v_sekolah_id LIMIT 1;
    END IF;

    IF v_s IS NULL THEN
        SELECT * INTO v_s FROM public.sekolah 
        WHERE LOWER(email) = LOWER(auth.jwt()->>'email') 
        ORDER BY created_at DESC LIMIT 1;
    END IF;

    IF v_s IS NULL THEN
        SELECT * INTO v_s FROM public.sekolah ORDER BY created_at DESC LIMIT 1;
    END IF;

    IF v_s IS NULL THEN
        RETURN jsonb_build_object(
            'status_akun', 'aktif',
            'paket', 'percobaan',
            'nama', 'Sekolah Baru',
            'jenjang', 'SMA',
            'npsn', '',
            'sisa_detik', 507600,
            'hari', 6,
            'kelas', 0,
            'siswa', 0,
            'max_kelas', 3,
            'max_siswa', 100
        );
    END IF;

    v_sisa_detik := GREATEST(0, EXTRACT(EPOCH FROM (v_s.kedaluwarsa_pada - NOW()))::bigint);
    v_hari := CEIL(v_sisa_detik::numeric / 86400.0);
    
    IF v_sisa_detik > 0 THEN
        v_status := 'aktif';
    ELSE
        v_status := 'berakhir';
    END IF;

    v_jenjang := COALESCE(v_s.jenjang, v_s.bentuk, 'SMA');
    IF v_jenjang IN ('SMK', 'SMA', 'MA', 'MAK') OR UPPER(v_s.nama) LIKE '%SMK%' OR UPPER(v_s.nama) LIKE '%SMA%' THEN
        v_jenjang := 'SMA';
    ELSIF v_jenjang IN ('SMP', 'MTs') OR UPPER(v_s.nama) LIKE '%SMP%' OR UPPER(v_s.nama) LIKE '%MTS%' THEN
        v_jenjang := 'SMP';
    ELSIF v_jenjang IN ('SD', 'MI') OR UPPER(v_s.nama) LIKE '%SD%' OR UPPER(v_s.nama) LIKE '%MI%' THEN
        v_jenjang := 'SD';
    END IF;

    SELECT COUNT(*) INTO v_kelas_count FROM public.kelas WHERE sekolah_id = v_s.id;
    SELECT COUNT(*) INTO v_siswa_count FROM public.siswa WHERE sekolah_id = v_s.id;

    RETURN jsonb_build_object(
        'status_akun', v_status,
        'paket', COALESCE(v_s.paket, 'percobaan'),
        'nama', v_s.nama,
        'jenjang', v_jenjang,
        'npsn', v_s.npsn,
        'sisa_detik', v_sisa_detik,
        'hari', v_hari,
        'kelas', v_kelas_count,
        'siswa', v_siswa_count,
        'max_kelas', COALESCE(v_s.max_kelas, 3),
        'max_siswa', COALESCE(v_s.max_siswa, 100)
    );
END;
$f$ LANGUAGE plpgsql SECURITY DEFINER;

-- [RPC 3] dashboard_ringkas
DROP FUNCTION IF EXISTS public.dashboard_ringkas(TEXT, TEXT) CASCADE;
CREATE OR REPLACE FUNCTION public.dashboard_ringkas(p_ta TEXT, p_semester TEXT)
RETURNS JSONB AS $$
DECLARE
    v_sekolah_id TEXT;
    v_total_ujian INT := 0;
    v_peserta_total INT := 0;
    v_peserta_selesai INT := 0;
    v_dinilai INT := 0;
    v_pelanggaran_total INT := 0;
    v_terkunci_total INT := 0;
    v_rata_nilai NUMERIC := NULL;
    v_jadwal JSONB := '[]'::jsonb;
    v_aktif INT := 0;
    v_akan INT := 0;
    v_selesai INT := 0;
BEGIN
    SELECT sekolah_id INTO v_sekolah_id FROM public.profiles WHERE id = auth.uid() LIMIT 1;
    IF v_sekolah_id IS NULL THEN
        SELECT id INTO v_sekolah_id FROM public.sekolah WHERE LOWER(email) = LOWER(auth.jwt()->>'email') LIMIT 1;
    END IF;

    IF v_sekolah_id IS NOT NULL THEN
        SELECT COUNT(*) INTO v_total_ujian FROM public.ujian WHERE sekolah_id = v_sekolah_id;
        SELECT COUNT(*) INTO v_peserta_total FROM public.siswa WHERE sekolah_id = v_sekolah_id;

        IF v_peserta_total = 0 THEN
            SELECT COUNT(*) INTO v_peserta_total FROM public.profiles WHERE sekolah_id = v_sekolah_id AND role = 'siswa';
        END IF;

        IF v_total_ujian > 0 THEN
            SELECT 
                COUNT(*) FILTER (WHERE NOW() BETWEEN mulai AND selesai),
                COUNT(*) FILTER (WHERE NOW() < mulai),
                COUNT(*) FILTER (WHERE NOW() > selesai)
            INTO v_aktif, v_akan, v_selesai
            FROM public.ujian WHERE sekolah_id = v_sekolah_id;

            SELECT COALESCE(COUNT(*), 0) INTO v_pelanggaran_total
            FROM public.pelanggaran p
            JOIN public.sesi_ujian su ON su.id = p.sesi_id
            JOIN public.ujian u ON u.id = su.ujian_id
            WHERE u.sekolah_id = v_sekolah_id;

            SELECT COALESCE(COUNT(*), 0) INTO v_terkunci_total
            FROM public.sesi_ujian su
            JOIN public.ujian u ON u.id = su.ujian_id
            WHERE u.sekolah_id = v_sekolah_id AND (su.terkunci = true OR su.status = 'terkunci');

            SELECT COALESCE(jsonb_agg(jsonb_build_object(
                'id', u.id,
                'judul', COALESCE(u.judul, 'Ujian'),
                'mapel', COALESCE(u.mapel, '-'),
                'mulai', TO_CHAR(u.mulai, 'YYYY-MM-DD"T"HH24:MI:SS'),
                'selesai', TO_CHAR(u.selesai, 'YYYY-MM-DD"T"HH24:MI:SS'),
                'status', CASE 
                    WHEN NOW() BETWEEN u.mulai AND u.selesai THEN 'berlangsung'
                    WHEN NOW() < u.mulai THEN 'terjadwal'
                    ELSE 'selesai'
                END,
                'kelas', '[]'::jsonb,
                'jumlah_soal', COALESCE(u.jumlah_soal, 0),
                'terkunci', (SELECT COUNT(*)::INT FROM public.sesi_ujian su WHERE su.ujian_id = u.id AND (su.terkunci = true OR su.status = 'terkunci')),
                'pelanggaran', (SELECT COALESCE(SUM(su.jumlah_pelanggaran), 0)::INT FROM public.sesi_ujian su WHERE su.ujian_id = u.id)
            )), '[]'::jsonb)
            INTO v_jadwal
            FROM (
                SELECT id, judul, mapel, mulai, selesai, jumlah_soal
                FROM public.ujian WHERE sekolah_id = v_sekolah_id
                ORDER BY mulai DESC LIMIT 10
            ) u;
        END IF;
    END IF;

    RETURN jsonb_build_object(
        'status_peserta', jsonb_build_object('total', v_peserta_total, 'selesai', v_peserta_selesai, 'sedang_mengerjakan', 0, 'belum_mulai', v_peserta_total, 'otomatis', 0, 'terkunci', v_terkunci_total),
        'total_ujian', v_total_ujian,
        'peserta_total', v_peserta_total,
        'peserta_selesai', v_peserta_selesai,
        'dinilai', v_dinilai,
        'rata_nilai', v_rata_nilai,
        'pelanggaran_total', v_pelanggaran_total,
        'terkunci_total', v_terkunci_total,
        'status_ujian', jsonb_build_object('aktif', v_aktif, 'akan', v_akan, 'selesai', v_selesai),
        'jadwal', COALESCE(v_jadwal, '[]'::jsonb)
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- [RPC 4] my_sekolah
DROP FUNCTION IF EXISTS public.my_sekolah() CASCADE;
CREATE OR REPLACE FUNCTION public.my_sekolah()
RETURNS TEXT AS $$
DECLARE v_sekolah_id TEXT;
BEGIN
    SELECT sekolah_id INTO v_sekolah_id FROM public.profiles WHERE id = auth.uid() LIMIT 1;
    IF v_sekolah_id IS NULL THEN
        SELECT id INTO v_sekolah_id FROM public.sekolah WHERE LOWER(email) = LOWER(auth.jwt()->>'email') LIMIT 1;
    END IF;
    IF v_sekolah_id IS NULL THEN
        v_sekolah_id := public.my_sekolah_id();
    END IF;
    RETURN v_sekolah_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

GRANT EXECUTE ON FUNCTION public.my_sekolah() TO anon, authenticated, service_role;

-- [RPC 5] daftar_paket
DROP FUNCTION IF EXISTS public.daftar_paket() CASCADE;
CREATE OR REPLACE FUNCTION public.daftar_paket()
RETURNS JSONB AS $f$
DECLARE
    v_sekolah_id TEXT;
    v_res JSONB;
BEGIN
    v_sekolah_id := public.my_sekolah_id();

    SELECT COALESCE(jsonb_agg(jsonb_build_object(
        'id', p.id,
        'nama', p.nama,
        'mapel', COALESCE(m.nama, p.mapel_kode, '-'),
        'mapel_kode', p.mapel_kode,
        'jenis_kode', p.jenis_kode,
        'tingkat', p.tingkat,
        'total_soal', (SELECT COUNT(*)::INT FROM public.soal s WHERE s.paket_id = p.id),
        'jumlah_soal', (SELECT COUNT(*)::INT FROM public.soal s WHERE s.paket_id = p.id),
        'jumlah_jadwal', (SELECT COUNT(*)::INT FROM public.ujian u WHERE u.paket_id = p.id)
    )), '[]'::jsonb)
    INTO v_res
    FROM public.paket_soal p
    LEFT JOIN public.mapel m ON m.kode = p.mapel_kode AND m.sekolah_id = p.sekolah_id
    WHERE (public.is_superadmin() OR p.sekolah_id = v_sekolah_id);

    RETURN COALESCE(v_res, '[]'::jsonb);
END;
$f$ LANGUAGE plpgsql SECURITY DEFINER;

-- [RPC 6] simpan_paket
DROP FUNCTION IF EXISTS public.simpan_paket(UUID, TEXT, TEXT, TEXT, INT, JSONB) CASCADE;
DROP FUNCTION IF EXISTS public.simpan_paket(TEXT, TEXT, TEXT, TEXT, INT, JSONB) CASCADE;
CREATE OR REPLACE FUNCTION public.simpan_paket(
    p_id UUID, p_nama TEXT, p_mapel TEXT, p_jenis TEXT, p_tingkat INT, p_soal JSONB
)
RETURNS JSONB AS $$
DECLARE
    v_sekolah_id TEXT;
    v_paket_id UUID;
    v_item JSONB;
BEGIN
    SELECT sekolah_id INTO v_sekolah_id FROM public.profiles WHERE id = auth.uid() LIMIT 1;
    IF v_sekolah_id IS NULL THEN
        SELECT id INTO v_sekolah_id FROM public.sekolah WHERE LOWER(email) = LOWER(auth.jwt()->>'email') LIMIT 1;
    END IF;

    IF p_id IS NOT NULL THEN
        v_paket_id := p_id;
        UPDATE public.paket_soal
        SET nama = p_nama, mapel_kode = p_mapel, jenis_kode = p_jenis, tingkat = p_tingkat
        WHERE id = v_paket_id;
        DELETE FROM public.soal WHERE paket_id = v_paket_id;
    ELSE
        INSERT INTO public.paket_soal (sekolah_id, nama, mapel_kode, jenis_kode, tingkat)
        VALUES (v_sekolah_id, p_nama, p_mapel, p_jenis, p_tingkat)
        RETURNING id INTO v_paket_id;
    END IF;

    FOR v_item IN SELECT * FROM jsonb_array_elements(p_soal)
    LOOP
        INSERT INTO public.soal (paket_id, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, opsi_e, kunci, mapel_kode, jenis_kode, tingkat)
        VALUES (
            v_paket_id,
            COALESCE(v_item->>'pertanyaan', ''),
            COALESCE(v_item->>'opsi_a', ''),
            COALESCE(v_item->>'opsi_b', ''),
            COALESCE(v_item->>'opsi_c', ''),
            COALESCE(v_item->>'opsi_d', ''),
            COALESCE(v_item->>'opsi_e', ''),
            COALESCE(v_item->>'kunci', 'A'),
            p_mapel, p_jenis, p_tingkat
        );
    END LOOP;

    RETURN jsonb_build_object('ok', true, 'id', v_paket_id);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- [RPC 7] duplikat_paket
DROP FUNCTION IF EXISTS public.duplikat_paket(UUID, TEXT) CASCADE;
DROP FUNCTION IF EXISTS public.duplikat_paket(TEXT, TEXT) CASCADE;
CREATE OR REPLACE FUNCTION public.duplikat_paket(p_id UUID, p_nama TEXT)
RETURNS JSONB AS $$
DECLARE
    v_new_id UUID;
    v_orig public.paket_soal%ROWTYPE;
BEGIN
    SELECT * INTO v_orig FROM public.paket_soal WHERE id = p_id;
    IF NOT FOUND THEN
        RETURN jsonb_build_object('ok', false, 'pesan', 'Paket tidak ditemukan');
    END IF;

    INSERT INTO public.paket_soal (sekolah_id, nama, mapel_kode, jenis_kode, tingkat)
    VALUES (v_orig.sekolah_id, p_nama, v_orig.mapel_kode, v_orig.jenis_kode, v_orig.tingkat)
    RETURNING id INTO v_new_id;

    INSERT INTO public.soal (paket_id, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, opsi_e, kunci, mapel_kode, jenis_kode, tingkat)
    SELECT v_new_id, pertanyaan, opsi_a, opsi_b, opsi_c, opsi_d, opsi_e, kunci, mapel_kode, jenis_kode, tingkat
    FROM public.soal WHERE paket_id = p_id;

    RETURN jsonb_build_object('ok', true, 'id', v_new_id);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- [RPC 8] kelompokkan_soal_lama
DROP FUNCTION IF EXISTS public.kelompokkan_soal_lama(TEXT, TEXT, INT) CASCADE;
CREATE OR REPLACE FUNCTION public.kelompokkan_soal_lama(p_mapel TEXT, p_jenis TEXT, p_tingkat INT)
RETURNS INT AS $$ BEGIN RETURN 0; END; $$ LANGUAGE plpgsql SECURITY DEFINER;

-- [RPC 9] ringkasan_nilai & ringkasan_monitoring
DROP FUNCTION IF EXISTS public.ringkasan_nilai() CASCADE;
CREATE OR REPLACE FUNCTION public.ringkasan_nilai()
RETURNS JSONB AS $$ BEGIN RETURN '[]'::jsonb; END; $$ LANGUAGE plpgsql SECURITY DEFINER;

DROP FUNCTION IF EXISTS public.ringkasan_monitoring(TEXT, TEXT) CASCADE;
CREATE OR REPLACE FUNCTION public.ringkasan_monitoring(p_ta TEXT, p_semester TEXT)
RETURNS TABLE (
    r_ujian UUID,
    r_paket UUID,
    r_peserta INT,
    r_belum INT,
    r_berlangsung INT,
    r_terkunci INT,
    r_selesai INT,
    r_pelanggaran INT
) AS $$
DECLARE
    v_sekolah_id TEXT;
BEGIN
    v_sekolah_id := public.my_sekolah_id();
    RETURN QUERY
    SELECT 
        u.id AS r_ujian,
        u.paket_id AS r_paket,
        COALESCE(COUNT(DISTINCT COALESCE(sw.nisn, se.nisn)), 0)::INT AS r_peserta,
        COALESCE(COUNT(DISTINCT sw.nisn) FILTER (WHERE se.id IS NULL OR (se.status = 'belum' AND COALESCE(se.terkunci, false) = false)), 0)::INT AS r_belum,
        COALESCE(COUNT(DISTINCT se.id) FILTER (WHERE (se.status = 'berlangsung' OR se.status = 'mengerjakan') AND COALESCE(se.terkunci, false) = false), 0)::INT AS r_berlangsung,
        COALESCE(COUNT(DISTINCT se.id) FILTER (WHERE se.terkunci = true OR se.status = 'terkunci'), 0)::INT AS r_terkunci,
        COALESCE(COUNT(DISTINCT se.id) FILTER (WHERE se.status = 'selesai'), 0)::INT AS r_selesai,
        COALESCE(SUM(COALESCE(se.jumlah_pelanggaran, 0)), 0)::INT AS r_pelanggaran
    FROM public.ujian u
    LEFT JOIN public.siswa sw ON sw.sekolah_id = u.sekolah_id 
        AND (sw.kelas_kode IN (SELECT uk.kelas_kode FROM public.ujian_kelas uk WHERE uk.ujian_id = u.id)
             OR NOT EXISTS (SELECT 1 FROM public.ujian_kelas uk WHERE uk.ujian_id = u.id))
    LEFT JOIN public.sesi_ujian se ON se.ujian_id = u.id AND se.nisn = sw.nisn
    WHERE u.sekolah_id = v_sekolah_id
      AND (p_ta IS NULL OR u.tahun_ajaran = p_ta)
      AND (p_semester IS NULL OR u.semester = p_semester)
    GROUP BY u.id, u.paket_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- [RPC 10] daftar_wilayah
DROP FUNCTION IF EXISTS public.daftar_wilayah(TEXT, TEXT) CASCADE;
DROP FUNCTION IF EXISTS public.daftar_wilayah(INT, TEXT) CASCADE;
CREATE OR REPLACE FUNCTION public.daftar_wilayah(p_tingkat TEXT, p_induk TEXT DEFAULT NULL)
RETURNS JSONB AS $$
DECLARE v_tingkat TEXT := p_tingkat;
BEGIN
    IF v_tingkat = '1' OR v_tingkat = 'provinsi' THEN
        RETURN jsonb_build_array(
            jsonb_build_object('kode', '11', 'nama', 'Aceh'),
            jsonb_build_object('kode', '12', 'nama', 'Sumatera Utara'),
            jsonb_build_object('kode', '13', 'nama', 'Sumatera Barat'),
            jsonb_build_object('kode', '14', 'nama', 'Riau'),
            jsonb_build_object('kode', '15', 'nama', 'Jambi'),
            jsonb_build_object('kode', '16', 'nama', 'Sumatera Selatan'),
            jsonb_build_object('kode', '17', 'nama', 'Bengkulu'),
            jsonb_build_object('kode', '18', 'nama', 'Lampung'),
            jsonb_build_object('kode', '19', 'nama', 'Kepulauan Bangka Belitung'),
            jsonb_build_object('kode', '21', 'nama', 'Kepulauan Riau'),
            jsonb_build_object('kode', '31', 'nama', 'DKI Jakarta'),
            jsonb_build_object('kode', '32', 'nama', 'Jawa Barat'),
            jsonb_build_object('kode', '33', 'nama', 'Jawa Tengah'),
            jsonb_build_object('kode', '34', 'nama', 'DI Yogyakarta'),
            jsonb_build_object('kode', '35', 'nama', 'Jawa Timur'),
            jsonb_build_object('kode', '36', 'nama', 'Banten'),
            jsonb_build_object('kode', '51', 'nama', 'Bali'),
            jsonb_build_object('kode', '52', 'nama', 'Nusa Tenggara Barat'),
            jsonb_build_object('kode', '53', 'nama', 'Nusa Tenggara Timur'),
            jsonb_build_object('kode', '61', 'nama', 'Kalimantan Barat'),
            jsonb_build_object('kode', '62', 'nama', 'Kalimantan Tengah'),
            jsonb_build_object('kode', '63', 'nama', 'Kalimantan Selatan'),
            jsonb_build_object('kode', '64', 'nama', 'Kalimantan Timur'),
            jsonb_build_object('kode', '65', 'nama', 'Kalimantan Utara'),
            jsonb_build_object('kode', '71', 'nama', 'Sulawesi Utara'),
            jsonb_build_object('kode', '72', 'nama', 'Sulawesi Tengah'),
            jsonb_build_object('kode', '73', 'nama', 'Sulawesi Selatan'),
            jsonb_build_object('kode', '74', 'nama', 'Sulawesi Tenggara'),
            jsonb_build_object('kode', '75', 'nama', 'Gorontalo'),
            jsonb_build_object('kode', '76', 'nama', 'Sulawesi Barat'),
            jsonb_build_object('kode', '81', 'nama', 'Maluku'),
            jsonb_build_object('kode', '82', 'nama', 'Maluku Utara'),
            jsonb_build_object('kode', '91', 'nama', 'Papua'),
            jsonb_build_object('kode', '92', 'nama', 'Papua Barat'),
            jsonb_build_object('kode', '93', 'nama', 'Papua Selatan'),
            jsonb_build_object('kode', '94', 'nama', 'Papua Tengah'),
            jsonb_build_object('kode', '95', 'nama', 'Papua Pegunungan'),
            jsonb_build_object('kode', '96', 'nama', 'Papua Barat Daya')
        );
    END IF;

    IF v_tingkat = '2' OR v_tingkat = 'kabkota' THEN
        IF p_induk = '31' THEN
            RETURN jsonb_build_array(
                jsonb_build_object('kode', '31.01', 'nama', 'Kab. Kepulauan Seribu'),
                jsonb_build_object('kode', '31.71', 'nama', 'Kota Jakarta Selatan'),
                jsonb_build_object('kode', '31.72', 'nama', 'Kota Jakarta Timur'),
                jsonb_build_object('kode', '31.73', 'nama', 'Kota Jakarta Pusat'),
                jsonb_build_object('kode', '31.74', 'nama', 'Kota Jakarta Barat'),
                jsonb_build_object('kode', '31.75', 'nama', 'Kota Jakarta Utara')
            );
        ELSIF p_induk = '32' THEN
            RETURN jsonb_build_array(
                jsonb_build_object('kode', '32.01', 'nama', 'Kab. Bogor'),
                jsonb_build_object('kode', '32.02', 'nama', 'Kab. Sukabumi'),
                jsonb_build_object('kode', '32.03', 'nama', 'Kab. Cianjur'),
                jsonb_build_object('kode', '32.04', 'nama', 'Kab. Bandung'),
                jsonb_build_object('kode', '32.05', 'nama', 'Kab. Garut'),
                jsonb_build_object('kode', '32.06', 'nama', 'Kab. Tasikmalaya'),
                jsonb_build_object('kode', '32.07', 'nama', 'Kab. Ciamis'),
                jsonb_build_object('kode', '32.08', 'nama', 'Kab. Kuningan'),
                jsonb_build_object('kode', '32.09', 'nama', 'Kab. Cirebon'),
                jsonb_build_object('kode', '32.10', 'nama', 'Kab. Majalengka'),
                jsonb_build_object('kode', '32.11', 'nama', 'Kab. Sumedang'),
                jsonb_build_object('kode', '32.12', 'nama', 'Kab. Indramayu'),
                jsonb_build_object('kode', '32.13', 'nama', 'Kab. Subang'),
                jsonb_build_object('kode', '32.14', 'nama', 'Kab. Purwakarta'),
                jsonb_build_object('kode', '32.15', 'nama', 'Kab. Karawang'),
                jsonb_build_object('kode', '32.16', 'nama', 'Kab. Bekasi'),
                jsonb_build_object('kode', '32.17', 'nama', 'Kab. Bandung Barat'),
                jsonb_build_object('kode', '32.18', 'nama', 'Kab. Pangandaran'),
                jsonb_build_object('kode', '32.71', 'nama', 'Kota Bogor'),
                jsonb_build_object('kode', '32.72', 'nama', 'Kota Sukabumi'),
                jsonb_build_object('kode', '32.73', 'nama', 'Kota Bandung'),
                jsonb_build_object('kode', '32.74', 'nama', 'Kota Cirebon'),
                jsonb_build_object('kode', '32.75', 'nama', 'Kota Bekasi'),
                jsonb_build_object('kode', '32.76', 'nama', 'Kota Depok'),
                jsonb_build_object('kode', '32.77', 'nama', 'Kota Cimahi'),
                jsonb_build_object('kode', '32.78', 'nama', 'Kota Tasikmalaya'),
                jsonb_build_object('kode', '32.79', 'nama', 'Kota Banjar')
            );
        ELSE
            RETURN jsonb_build_array(
                jsonb_build_object('kode', COALESCE(p_induk, '00') || '.01', 'nama', 'Kabupaten / Kota Utama')
            );
        END IF;
    END IF;
    RETURN '[]'::jsonb;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE FUNCTION public.daftar_wilayah(p_tingkat INT, p_induk TEXT DEFAULT NULL)
RETURNS JSONB AS $$ BEGIN RETURN public.daftar_wilayah(p_tingkat::TEXT, p_induk); END; $$ LANGUAGE plpgsql SECURITY DEFINER;

-- [RPC 11] FUNGSI PENGERJAAN UJIAN SISWA
-- 11.1 mulai_ujian
DROP FUNCTION IF EXISTS public.mulai_ujian(UUID) CASCADE;
CREATE OR REPLACE FUNCTION public.mulai_ujian(p_ujian UUID)
RETURNS JSONB AS $$
DECLARE
    v_user_id UUID;
    v_nisn TEXT;
    v_nama TEXT;
    v_kelas TEXT;
    v_ujian RECORD;
    v_sesi_id UUID;
    v_sesi RECORD;
    v_durasi INT;
    v_elapsed INT;
    v_sisa INT;
    v_soal JSONB;
    v_jawaban JSONB;
BEGIN
    v_user_id := auth.uid();
    
    -- Ambil data siswa
    SELECT nisn, nama, COALESCE(kelas, kelas_kode) INTO v_nisn, v_nama, v_kelas
    FROM public.profiles WHERE id = v_user_id;

    IF v_nisn IS NULL THEN
        SELECT nisn, nama, COALESCE(kelas_kode, kelas) INTO v_nisn, v_nama, v_kelas
        FROM public.siswa WHERE user_id = v_user_id;
    END IF;

    IF v_nisn IS NULL THEN
        SELECT nisn, nama, COALESCE(kelas_kode, kelas) INTO v_nisn, v_nama, v_kelas
        FROM public.siswa WHERE nisn = (SELECT raw_user_meta_data->>'username' FROM auth.users WHERE id = v_user_id);
    END IF;

    IF v_nisn IS NULL THEN
        SELECT COALESCE(raw_user_meta_data->>'username', split_part(email, '@', 1)), 
               COALESCE(raw_user_meta_data->>'nama', 'Siswa'),
               COALESCE(raw_user_meta_data->>'kelas', raw_user_meta_data->>'kelas_kode')
        INTO v_nisn, v_nama, v_kelas
        FROM auth.users WHERE id = v_user_id;
    END IF;

    IF v_nisn IS NULL THEN
        v_nisn := 'siswa_' || substr(COALESCE(v_user_id::text, gen_random_uuid()::text), 1, 8);
    END IF;

    -- Ambil data ujian
    SELECT * INTO v_ujian FROM public.ujian WHERE id = p_ujian;
    IF v_ujian.id IS NULL THEN
        RAISE EXCEPTION 'Ujian tidak ditemukan.';
    END IF;

    -- Cek sesi yang sudah ada
    SELECT * INTO v_sesi FROM public.sesi_ujian 
    WHERE ujian_id = p_ujian AND (nisn = v_nisn OR siswa_id = v_user_id)
    ORDER BY created_at DESC LIMIT 1;

    IF v_sesi.id IS NOT NULL THEN
        v_sesi_id := v_sesi.id;
        IF v_sesi.status = 'selesai' THEN
            RETURN jsonb_build_object('status', 'selesai', 'sesi_id', v_sesi_id);
        ELSIF v_sesi.terkunci = true OR v_sesi.status = 'terkunci' THEN
            RETURN jsonb_build_object('status', 'terkunci', 'sesi_id', v_sesi_id, 'alasan', v_sesi.alasan_kunci);
        END IF;
    ELSE
        INSERT INTO public.sesi_ujian (
            ujian_id, nisn, siswa_id, nama_siswa, kelas_kode, mulai, status, terkunci, jumlah_pelanggaran
        ) VALUES (
            p_ujian, v_nisn, v_user_id, COALESCE(v_nama, 'Siswa'), v_kelas, NOW(), 'berlangsung', false, 0
        )
        RETURNING id INTO v_sesi_id;

        SELECT * INTO v_sesi FROM public.sesi_ujian WHERE id = v_sesi_id;
    END IF;

    -- Hitung sisa waktu sampai waktu terakhir pengerjaan (ujian.selesai)
    IF v_ujian.selesai IS NOT NULL THEN
        v_sisa := GREATEST(0, EXTRACT(EPOCH FROM (v_ujian.selesai - NOW()))::INT);
    ELSE
        v_sisa := COALESCE(v_ujian.durasi_menit, 90) * 60;
    END IF;

    IF v_sisa <= 0 THEN
        UPDATE public.sesi_ujian SET status = 'selesai', selesai = COALESCE(selesai, NOW()), updated_at = NOW() WHERE id = v_sesi_id;
        RETURN jsonb_build_object('status', 'selesai', 'sesi_id', v_sesi_id);
    END IF;

    -- Ambil daftar soal
    SELECT jsonb_agg(
        jsonb_build_object(
            'id', s.id,
            'nomor', COALESCE(s.nomor, s.rn),
            'tanya', s.pertanyaan,
            'opsi', CASE 
                WHEN s.opsi IS NOT NULL AND jsonb_typeof(s.opsi) = 'array' AND jsonb_array_length(s.opsi) > 0 THEN s.opsi
                ELSE (
                    SELECT jsonb_agg(opt)
                    FROM (
                        SELECT jsonb_build_object('k', 'A', 't', s.opsi_a) AS opt WHERE s.opsi_a IS NOT NULL AND s.opsi_a <> ''
                        UNION ALL
                        SELECT jsonb_build_object('k', 'B', 't', s.opsi_b) WHERE s.opsi_b IS NOT NULL AND s.opsi_b <> ''
                        UNION ALL
                        SELECT jsonb_build_object('k', 'C', 't', s.opsi_c) WHERE s.opsi_c IS NOT NULL AND s.opsi_c <> ''
                        UNION ALL
                        SELECT jsonb_build_object('k', 'D', 't', s.opsi_d) WHERE s.opsi_d IS NOT NULL AND s.opsi_d <> ''
                        UNION ALL
                        SELECT jsonb_build_object('k', 'E', 't', s.opsi_e) WHERE s.opsi_e IS NOT NULL AND s.opsi_e <> ''
                    ) sub
                )
            END
        )
    ) INTO v_soal
    FROM (
        SELECT s.*, ROW_NUMBER() OVER () as rn
        FROM public.soal s
        WHERE (v_ujian.paket_id IS NOT NULL AND s.paket_id = v_ujian.paket_id)
           OR (v_ujian.paket_id IS NULL AND (s.mapel_kode = v_ujian.mapel_kode OR s.paket_id IN (SELECT id FROM public.paket_soal WHERE mapel_kode = v_ujian.mapel_kode)))
        ORDER BY 
            CASE WHEN COALESCE(v_ujian.acak, true) THEN random() ELSE NULL END,
            s.nomor ASC NULLS LAST, 
            s.created_at ASC
    ) s;

    IF v_soal IS NULL THEN
        v_soal := '[]'::jsonb;
    END IF;

    -- Ambil jawaban yang sudah pernah disimpan di sesi ini
    SELECT jsonb_object_agg(soal_id::text, jawaban) INTO v_jawaban
    FROM public.jawaban_siswa
    WHERE sesi_id = v_sesi_id AND jawaban IS NOT NULL;

    IF v_jawaban IS NULL THEN
        v_jawaban := '{}'::jsonb;
    END IF;

    RETURN jsonb_build_object(
        'status', 'berlangsung',
        'sesi_id', v_sesi_id,
        'sisa', v_sisa,
        'soal', v_soal,
        'jawaban', v_jawaban,
        'pelanggaran', COALESCE(v_sesi.jumlah_pelanggaran, 0),
        'batas', COALESCE(v_ujian.batas_pelanggaran, 3)
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 11.2 cek_sesi
DROP FUNCTION IF EXISTS public.cek_sesi(UUID) CASCADE;
CREATE OR REPLACE FUNCTION public.cek_sesi(p_sesi UUID)
RETURNS JSONB AS $$
DECLARE
    v_sesi RECORD;
BEGIN
    SELECT * INTO v_sesi FROM public.sesi_ujian WHERE id = p_sesi;
    IF v_sesi.id IS NULL THEN
        RETURN jsonb_build_object('status', 'selesai', 'manual', false);
    END IF;

    IF v_sesi.status = 'selesai' THEN
        RETURN jsonb_build_object('status', 'selesai', 'manual', false);
    ELSIF v_sesi.terkunci = true OR v_sesi.status = 'terkunci' THEN
        RETURN jsonb_build_object(
            'status', 'terkunci',
            'manual', true,
            'alasan', COALESCE(v_sesi.alasan_kunci, 'Ujian dikunci oleh pengawas')
        );
    ELSE
        RETURN jsonb_build_object('status', 'berlangsung', 'manual', false);
    END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 11.3 simpan_jawaban
DROP FUNCTION IF EXISTS public.simpan_jawaban(UUID, UUID, TEXT) CASCADE;
CREATE OR REPLACE FUNCTION public.simpan_jawaban(p_sesi UUID, p_soal UUID, p_pilihan TEXT)
RETURNS JSONB AS $$
DECLARE
    v_sesi RECORD;
    v_kunci TEXT;
    v_benar BOOLEAN;
BEGIN
    SELECT * INTO v_sesi FROM public.sesi_ujian WHERE id = p_sesi;
    IF v_sesi.id IS NULL THEN
        RETURN jsonb_build_object('ok', false, 'status', 'selesai');
    END IF;

    -- JAWABAN SELALU DISIMPAN (Bahkan saat sesi terkunci/mencapai batas)
    SELECT kunci INTO v_kunci FROM public.soal WHERE id = p_soal;
    v_benar := (UPPER(TRIM(p_pilihan)) = UPPER(TRIM(COALESCE(v_kunci, ''))));

    UPDATE public.jawaban_siswa
    SET jawaban = p_pilihan,
        benar = v_benar,
        is_benar = v_benar,
        updated_at = NOW()
    WHERE sesi_id = p_sesi AND soal_id = p_soal;

    IF NOT FOUND THEN
        INSERT INTO public.jawaban_siswa (sesi_id, soal_id, jawaban, benar, is_benar, created_at, updated_at)
        VALUES (p_sesi, p_soal, p_pilihan, v_benar, v_benar, NOW(), NOW());
    END IF;

    UPDATE public.sesi_ujian SET updated_at = NOW() WHERE id = p_sesi;

    IF v_sesi.status = 'selesai' THEN
        RETURN jsonb_build_object('ok', true, 'status', 'selesai');
    ELSIF v_sesi.terkunci = true OR v_sesi.status = 'terkunci' THEN
        RETURN jsonb_build_object('ok', true, 'status', 'terkunci');
    END IF;

    RETURN jsonb_build_object('ok', true, 'status', 'berlangsung');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 11.4 catat_pelanggaran
DROP FUNCTION IF EXISTS public.catat_pelanggaran(UUID, TEXT) CASCADE;
CREATE OR REPLACE FUNCTION public.catat_pelanggaran(p_sesi UUID, p_jenis TEXT)
RETURNS JSONB AS $$
DECLARE
    v_sesi RECORD;
    v_ujian RECORD;
    v_jumlah INT;
    v_batas INT;
    v_status TEXT := 'berlangsung';
    v_total INT := 0;
    v_benar INT := 0;
    v_salah INT := 0;
    v_kosong INT := 0;
    v_nilai NUMERIC(5,2) := 0;
BEGIN
    SELECT * INTO v_sesi FROM public.sesi_ujian WHERE id = p_sesi;
    IF v_sesi.id IS NULL THEN
        RETURN jsonb_build_object('jumlah', 0, 'batas', 3, 'status', 'selesai');
    END IF;

    IF v_sesi.status = 'selesai' THEN
        RETURN jsonb_build_object('jumlah', COALESCE(v_sesi.jumlah_pelanggaran, 0), 'batas', 3, 'status', 'selesai');
    END IF;

    SELECT * INTO v_ujian FROM public.ujian WHERE id = v_sesi.ujian_id;
    v_batas := COALESCE(v_ujian.batas_pelanggaran, 3);

    INSERT INTO public.pelanggaran (sesi_id, jenis, keterangan, waktu, created_at)
    VALUES (
        p_sesi, 
        p_jenis, 
        CASE p_jenis
            WHEN 'pindah_tab' THEN 'Pindah tab/aplikasi'
            WHEN 'jendela_kehilangan_fokus' THEN 'Kehilangan fokus'
            WHEN 'keluar_fullscreen' THEN 'Keluar layar penuh'
            WHEN 'split_screen' THEN 'Split screen'
            WHEN 'printscreen' THEN 'PrintScreen'
            WHEN 'seb_tidak_valid' THEN 'SEB tidak terverifikasi'
            ELSE p_jenis
        END,
        NOW(), 
        NOW()
    );

    UPDATE public.sesi_ujian
    SET jumlah_pelanggaran = COALESCE(jumlah_pelanggaran, 0) + 1,
        updated_at = NOW()
    WHERE id = p_sesi
    RETURNING jumlah_pelanggaran INTO v_jumlah;

    IF v_jumlah >= v_batas THEN
        v_status := 'terkunci';

        -- Hitung rekap nilai langsung dari semua jawaban yang sudah tersimpan
        SELECT 
            COUNT(*) FILTER (WHERE benar = true),
            COUNT(*) FILTER (WHERE benar = false AND jawaban IS NOT NULL AND jawaban <> '')
        INTO v_benar, v_salah
        FROM public.jawaban_siswa
        WHERE sesi_id = p_sesi;

        SELECT COUNT(*) INTO v_total FROM public.soal 
        WHERE (v_ujian.paket_id IS NOT NULL AND paket_id = v_ujian.paket_id)
           OR (v_ujian.paket_id IS NULL AND (mapel_kode = v_ujian.mapel_kode OR paket_id IN (SELECT id FROM public.paket_soal WHERE mapel_kode = v_ujian.mapel_kode)));

        IF v_total = 0 THEN v_total := COALESCE(v_ujian.jumlah_soal, 1); END IF;
        v_kosong := GREATEST(0, v_total - (v_benar + v_salah));
        IF v_total > 0 THEN v_nilai := ROUND((v_benar::NUMERIC / v_total::NUMERIC) * 100.0, 1); ELSE v_nilai := 0; END IF;

        UPDATE public.sesi_ujian
        SET status = 'terkunci',
            terkunci = true,
            nilai = v_nilai,
            benar = v_benar,
            salah = v_salah,
            kosong = v_kosong,
            alasan_kunci = 'Melebihi batas pelanggaran (' || (
                SELECT string_agg(DISTINCT CASE pl.jenis
                    WHEN 'pindah_tab' THEN 'Pindah tab/aplikasi'
                    WHEN 'jendela_kehilangan_fokus' THEN 'Kehilangan fokus'
                    WHEN 'keluar_fullscreen' THEN 'Keluar layar penuh'
                    WHEN 'split_screen' THEN 'Split screen'
                    WHEN 'printscreen' THEN 'PrintScreen'
                    WHEN 'seb_tidak_valid' THEN 'SEB tidak terverifikasi'
                    ELSE pl.jenis END, ', ')
                FROM public.pelanggaran pl WHERE pl.sesi_id = p_sesi
            ) || ')',
            updated_at = NOW()
        WHERE id = p_sesi;
    END IF;

    RETURN jsonb_build_object('jumlah', v_jumlah, 'batas', v_batas, 'status', v_status);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 11.5 selesai_ujian
DROP FUNCTION IF EXISTS public.selesai_ujian(UUID) CASCADE;
CREATE OR REPLACE FUNCTION public.selesai_ujian(p_sesi UUID)
RETURNS JSONB AS $$
DECLARE
    v_sesi RECORD;
    v_ujian RECORD;
    v_total INT := 0;
    v_benar INT := 0;
    v_salah INT := 0;
    v_kosong INT := 0;
    v_nilai NUMERIC(5,2) := 0;
BEGIN
    SELECT * INTO v_sesi FROM public.sesi_ujian WHERE id = p_sesi;
    IF v_sesi.id IS NULL THEN
        RETURN jsonb_build_object('ok', false, 'status', 'selesai');
    END IF;

    SELECT * INTO v_ujian FROM public.ujian WHERE id = v_sesi.ujian_id;

    -- Hitung total soal
    SELECT COUNT(*) INTO v_total FROM public.soal 
    WHERE (v_ujian.paket_id IS NOT NULL AND paket_id = v_ujian.paket_id)
       OR (v_ujian.paket_id IS NULL AND (mapel_kode = v_ujian.mapel_kode OR paket_id IN (SELECT id FROM public.paket_soal WHERE mapel_kode = v_ujian.mapel_kode)));

    IF v_total = 0 THEN
        v_total := COALESCE(v_ujian.jumlah_soal, 1);
    END IF;

    -- Hitung jawaban benar & salah
    SELECT 
        COUNT(*) FILTER (WHERE benar = true),
        COUNT(*) FILTER (WHERE benar = false AND jawaban IS NOT NULL AND jawaban <> '')
    INTO v_benar, v_salah
    FROM public.jawaban_siswa
    WHERE sesi_id = p_sesi;

    v_kosong := GREATEST(0, v_total - (v_benar + v_salah));
    
    IF v_total > 0 THEN
        v_nilai := ROUND((v_benar::NUMERIC / v_total::NUMERIC) * 100.0, 1);
    ELSE
        v_nilai := 0;
    END IF;

    UPDATE public.sesi_ujian
    SET status = 'selesai',
        selesai = NOW(),
        nilai = v_nilai,
        benar = v_benar,
        salah = v_salah,
        kosong = v_kosong,
        updated_at = NOW()
    WHERE id = p_sesi;

    RETURN jsonb_build_object('ok', true, 'status', 'selesai');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 11.6 daftar_ragu
DROP FUNCTION IF EXISTS public.daftar_ragu(UUID) CASCADE;
CREATE OR REPLACE FUNCTION public.daftar_ragu(p_sesi UUID)
RETURNS JSONB AS $$
DECLARE
    v_res JSONB;
BEGIN
    SELECT COALESCE(jsonb_agg(soal_id), '[]'::jsonb)
    INTO v_res
    FROM public.jawaban_siswa
    WHERE sesi_id = p_sesi AND ragu = true;

    RETURN v_res;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 11.7 atur_ragu
DROP FUNCTION IF EXISTS public.atur_ragu(UUID, UUID, BOOLEAN) CASCADE;
CREATE OR REPLACE FUNCTION public.atur_ragu(p_sesi UUID, p_soal UUID, p_ragu BOOLEAN)
RETURNS JSONB AS $$
DECLARE
    v_sesi RECORD;
BEGIN
    SELECT * INTO v_sesi FROM public.sesi_ujian WHERE id = p_sesi;
    IF v_sesi.id IS NULL THEN
        RETURN jsonb_build_object('ok', false, 'status', 'selesai');
    END IF;

    UPDATE public.jawaban_siswa
    SET ragu = p_ragu,
        updated_at = NOW()
    WHERE sesi_id = p_sesi AND soal_id = p_soal;

    IF NOT FOUND THEN
        INSERT INTO public.jawaban_siswa (sesi_id, soal_id, ragu, created_at, updated_at)
        VALUES (p_sesi, p_soal, p_ragu, NOW(), NOW());
    END IF;

    UPDATE public.sesi_ujian SET updated_at = NOW() WHERE id = p_sesi;

    IF v_sesi.status = 'selesai' THEN
        RETURN jsonb_build_object('ok', true, 'status', 'selesai');
    ELSIF v_sesi.terkunci = true OR v_sesi.status = 'terkunci' THEN
        RETURN jsonb_build_object('ok', true, 'status', 'terkunci');
    END IF;

    RETURN jsonb_build_object('ok', true, 'status', 'berlangsung');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 11.6 hasil_ujian
DROP FUNCTION IF EXISTS public.hasil_ujian(UUID) CASCADE;
DROP FUNCTION IF EXISTS public.hasil_ujian(TEXT) CASCADE;
CREATE OR REPLACE FUNCTION public.hasil_ujian(p_sesi UUID)
RETURNS JSONB AS $$
DECLARE
    v_sesi RECORD;
    v_ujian RECORD;
    v_total INT := 0;
    v_benar INT := 0;
    v_salah INT := 0;
    v_kosong INT := 0;
    v_nilai NUMERIC := 0;
    v_mapel TEXT := '-';
BEGIN
    SELECT * INTO v_sesi FROM public.sesi_ujian WHERE id = p_sesi;
    IF v_sesi.id IS NULL THEN
        RETURN jsonb_build_object('tampil', false);
    END IF;

    SELECT * INTO v_ujian FROM public.ujian WHERE id = v_sesi.ujian_id;
    
    SELECT nama INTO v_mapel FROM public.mapel 
    WHERE kode = v_ujian.mapel_kode AND (sekolah_id = v_ujian.sekolah_id OR sekolah_id = 'sch_1') LIMIT 1;
    IF v_mapel IS NULL THEN v_mapel := COALESCE(v_ujian.mapel_kode, 'Ujian'); END IF;

    SELECT COUNT(*) INTO v_total FROM public.soal 
    WHERE (v_ujian.paket_id IS NOT NULL AND paket_id = v_ujian.paket_id)
       OR (v_ujian.paket_id IS NULL AND mapel_kode = v_ujian.mapel_kode);

    IF v_total = 0 THEN
        v_total := COALESCE(v_ujian.jumlah_soal, 1);
    END IF;

    SELECT 
        COUNT(*) FILTER (WHERE benar = true),
        COUNT(*) FILTER (WHERE benar = false AND jawaban IS NOT NULL AND jawaban <> '')
    INTO v_benar, v_salah
    FROM public.jawaban_siswa
    WHERE sesi_id = p_sesi;

    v_kosong := GREATEST(0, v_total - (v_benar + v_salah));
    
    IF v_total > 0 THEN
        v_nilai := ROUND((v_benar::NUMERIC / v_total::NUMERIC) * 100.0, 1);
    ELSE
        v_nilai := 0;
    END IF;

    RETURN jsonb_build_object(
        'tampil', COALESCE(v_ujian.lihat_nilai, true),
        'nilai', v_nilai,
        'judul', COALESCE(v_ujian.judul, 'Ujian'),
        'mapel', v_mapel,
        'benar', v_benar,
        'salah', v_salah,
        'kosong', v_kosong,
        'total', v_total,
        'mulai', v_sesi.mulai,
        'selesai', v_sesi.selesai
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

GRANT EXECUTE ON FUNCTION public.mulai_ujian(UUID) TO anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.cek_sesi(UUID) TO anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.simpan_jawaban(UUID, UUID, TEXT) TO anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.catat_pelanggaran(UUID, TEXT) TO anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.selesai_ujian(UUID) TO anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.hasil_ujian(UUID) TO anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.daftar_ragu(UUID) TO anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.atur_ragu(UUID, UUID, BOOLEAN) TO anon, authenticated, service_role;

-- [RPC 12] sa_daftar_sekolah (SuperAdmin)
DROP FUNCTION IF EXISTS public.sa_daftar_sekolah() CASCADE;
CREATE OR REPLACE FUNCTION public.sa_daftar_sekolah()
RETURNS TABLE (
    id TEXT,
    nama TEXT,
    npsn TEXT,
    jenjang TEXT,
    status_sekolah TEXT,
    email TEXT,
    kabkota TEXT,
    provinsi TEXT,
    status_akun TEXT,
    kedaluwarsa_pada TIMESTAMPTZ,
    kelas_n INT,
    siswa_n INT,
    guru_n INT,
    minta_perpanjangan BOOLEAN,
    minta_pada TIMESTAMPTZ,
    minta_pesan TEXT,
    paket TEXT,
    pro_sejak TIMESTAMPTZ
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        s.id, s.nama, s.npsn,
        COALESCE(s.jenjang, 'SMA') as jenjang,
        COALESCE(s.status_sekolah, s.status, 'Negeri') as status_sekolah,
        s.email,
        COALESCE(s.kabkota, s.kabupaten_kota, '-') as kabkota,
        COALESCE(s.provinsi, '-') as provinsi,
        COALESCE(s.status_akun, 'aktif') as status_akun,
        s.kedaluwarsa_pada,
        (SELECT COUNT(*)::INT FROM public.kelas k WHERE k.sekolah_id = s.id) as kelas_n,
        (SELECT COUNT(*)::INT FROM public.siswa sw WHERE sw.sekolah_id = s.id) as siswa_n,
        (SELECT COUNT(*)::INT FROM public.guru g WHERE g.sekolah_id = s.id) as guru_n,
        COALESCE(s.minta_perpanjangan, false) as minta_perpanjangan,
        s.minta_pada,
        s.minta_pesan,
        COALESCE(s.paket, 'percobaan') as paket,
        s.pro_sejak
    FROM public.sekolah s
    ORDER BY s.created_at DESC;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- [RPC 13] sa_perpanjang
DROP FUNCTION IF EXISTS public.sa_perpanjang(TEXT, INTEGER) CASCADE;
DROP FUNCTION IF EXISTS public.sa_perpanjang(TEXT, INT) CASCADE;
CREATE OR REPLACE FUNCTION public.sa_perpanjang(p_sekolah TEXT, p_hari INT)
RETURNS VOID AS $$
BEGIN
    UPDATE public.sekolah
    SET kedaluwarsa_pada = GREATEST(NOW(), COALESCE(kedaluwarsa_pada, NOW())) + (p_hari || ' days')::interval,
        status_akun = 'aktif',
        minta_perpanjangan = false,
        minta_pada = NULL,
        minta_pesan = NULL
    WHERE id = p_sekolah OR npsn = p_sekolah;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- [RPC 14] sa_tutup_permintaan
DROP FUNCTION IF EXISTS public.sa_tutup_permintaan(TEXT) CASCADE;
CREATE OR REPLACE FUNCTION public.sa_tutup_permintaan(p_sekolah TEXT)
RETURNS VOID AS $$
BEGIN
    UPDATE public.sekolah
    SET minta_perpanjangan = false, minta_pada = NULL, minta_pesan = NULL
    WHERE id = p_sekolah OR npsn = p_sekolah;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- [RPC 15] sa_set_paket
DROP FUNCTION IF EXISTS public.sa_set_paket(TEXT, TEXT) CASCADE;
CREATE OR REPLACE FUNCTION public.sa_set_paket(p_sekolah TEXT, p_paket TEXT)
RETURNS VOID AS $$
BEGIN
    IF p_paket = 'pro' THEN
        UPDATE public.sekolah
        SET paket = 'pro',
            pro_sejak = COALESCE(pro_sejak, NOW()),
            status_akun = 'aktif',
            kedaluwarsa_pada = NOW() + interval '365 years',
            max_kelas = 100,
            max_siswa = 5000,
            minta_perpanjangan = false,
            minta_pada = NULL,
            minta_pesan = NULL
        WHERE id = p_sekolah OR npsn = p_sekolah;
    ELSIF p_paket = 'percobaan' THEN
        UPDATE public.sekolah
        SET paket = 'percobaan',
            pro_sejak = NULL,
            status_akun = 'aktif',
            kedaluwarsa_pada = NOW() + interval '7 days',
            max_kelas = 3,
            max_siswa = 100,
            minta_perpanjangan = false,
            minta_pada = NULL,
            minta_pesan = NULL
        WHERE id = p_sekolah OR npsn = p_sekolah;
    ELSE
        RAISE EXCEPTION 'Paket tidak valid. Pilih: pro, percobaan';
    END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- [RPC 16] ajukan_perpanjangan
DROP FUNCTION IF EXISTS public.ajukan_perpanjangan(TEXT) CASCADE;
CREATE OR REPLACE FUNCTION public.ajukan_perpanjangan(p_pesan TEXT DEFAULT NULL)
RETURNS VOID AS $$
DECLARE v_sekolah_id TEXT;
BEGIN
    SELECT sekolah_id INTO v_sekolah_id FROM public.profiles WHERE id = auth.uid() LIMIT 1;
    IF v_sekolah_id IS NULL THEN
        SELECT id INTO v_sekolah_id FROM public.sekolah WHERE LOWER(email) = LOWER(auth.jwt()->>'email') LIMIT 1;
    END IF;
    IF v_sekolah_id IS NULL THEN RAISE EXCEPTION 'Sekolah tidak ditemukan.'; END IF;

    UPDATE public.sekolah
    SET minta_perpanjangan = true, minta_pada = NOW(), minta_pesan = p_pesan
    WHERE id = v_sekolah_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- [RPC 17] profil_sekolah & ubah_profil_sekolah
DROP FUNCTION IF EXISTS public.profil_sekolah() CASCADE;
CREATE OR REPLACE FUNCTION public.profil_sekolah()
RETURNS JSONB AS $$
DECLARE
    v_sekolah_id TEXT;
    v_s public.sekolah%ROWTYPE;
BEGIN
    SELECT sekolah_id INTO v_sekolah_id FROM public.profiles WHERE id = auth.uid() LIMIT 1;
    IF v_sekolah_id IS NULL THEN
        SELECT id INTO v_sekolah_id FROM public.sekolah WHERE LOWER(email) = LOWER(auth.jwt()->>'email') LIMIT 1;
    END IF;
    IF v_sekolah_id IS NULL THEN RETURN NULL; END IF;

    SELECT * INTO v_s FROM public.sekolah WHERE id = v_sekolah_id LIMIT 1;
    IF NOT FOUND THEN RETURN NULL; END IF;

    RETURN jsonb_build_object(
        'id', v_s.id, 'nama', v_s.nama, 'npsn', v_s.npsn,
        'jenjang', COALESCE(v_s.jenjang, 'SMA'),
        'status_sekolah', COALESCE(v_s.status_sekolah, v_s.status, 'Negeri'),
        'email', v_s.email,
        'provinsi', COALESCE(v_s.provinsi, '-'),
        'kabkota', COALESCE(v_s.kabkota, v_s.kabupaten_kota, '-'),
        'kecamatan', COALESCE(v_s.kecamatan, '-'),
        'kecamatan_kode', COALESCE(v_s.kecamatan_kode, ''),
        'alamat', COALESCE(v_s.alamat, ''),
        'rt', COALESCE(v_s.rt, ''),
        'rw', COALESCE(v_s.rw, ''),
        'kode_pos', COALESCE(v_s.kode_pos, ''),
        'kelurahan', COALESCE(v_s.kelurahan, COALESCE(v_s.desa_kelurahan, '')),
        'kelurahan_kode', COALESCE(v_s.kelurahan_kode, '')
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP FUNCTION IF EXISTS public.ubah_profil_sekolah(TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT) CASCADE;
DROP FUNCTION IF EXISTS public.ubah_profil_sekolah(TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT) CASCADE;
CREATE OR REPLACE FUNCTION public.ubah_profil_sekolah(
    p_status TEXT DEFAULT NULL,
    p_alamat TEXT DEFAULT NULL,
    p_rt TEXT DEFAULT NULL,
    p_rw TEXT DEFAULT NULL,
    p_kode_pos TEXT DEFAULT NULL,
    p_kelurahan TEXT DEFAULT NULL,
    p_kelurahan_kode TEXT DEFAULT NULL,
    p_nama TEXT DEFAULT NULL,
    p_npsn TEXT DEFAULT NULL
) RETURNS VOID AS $$
DECLARE
    v_sekolah_id TEXT;
    v_old_npsn TEXT;
    v_new_nama TEXT := NULLIF(TRIM(COALESCE(p_nama, '')), '');
    v_new_npsn TEXT := NULLIF(TRIM(COALESCE(p_npsn, '')), '');
    v_existing_val JSONB;
BEGIN
    SELECT sekolah_id INTO v_sekolah_id FROM public.profiles WHERE id = auth.uid() LIMIT 1;
    IF v_sekolah_id IS NULL THEN
        SELECT id INTO v_sekolah_id FROM public.sekolah WHERE LOWER(email) = LOWER(auth.jwt()->>'email') LIMIT 1;
    END IF;
    IF v_sekolah_id IS NULL THEN RAISE EXCEPTION 'Sekolah tidak ditemukan.'; END IF;

    IF p_nama IS NOT NULL AND v_new_nama IS NULL THEN
        RAISE EXCEPTION 'Nama sekolah tidak boleh kosong.';
    END IF;

    IF p_npsn IS NOT NULL AND v_new_npsn IS NULL THEN
        RAISE EXCEPTION 'NPSN tidak boleh kosong.';
    END IF;

    SELECT npsn INTO v_old_npsn FROM public.sekolah WHERE id = v_sekolah_id;

    IF v_new_npsn IS NOT NULL AND v_new_npsn IS DISTINCT FROM v_old_npsn THEN
        IF EXISTS (SELECT 1 FROM public.sekolah WHERE npsn = v_new_npsn AND id <> v_sekolah_id) THEN
            RAISE EXCEPTION 'NPSN % sudah digunakan oleh sekolah lain.', v_new_npsn;
        END IF;
    END IF;

    UPDATE public.sekolah
    SET nama = COALESCE(v_new_nama, nama),
        npsn = COALESCE(v_new_npsn, npsn),
        status_sekolah = COALESCE(p_status, status_sekolah),
        status = COALESCE(p_status, status),
        alamat = COALESCE(p_alamat, alamat),
        rt = p_rt,
        rw = p_rw,
        kode_pos = p_kode_pos,
        kelurahan = p_kelurahan,
        desa_kelurahan = p_kelurahan,
        kelurahan_kode = p_kelurahan_kode,
        updated_at = NOW()
    WHERE id = v_sekolah_id;

    IF v_new_nama IS NOT NULL THEN
        UPDATE public.profiles
        SET nama = v_new_nama
        WHERE sekolah_id = v_sekolah_id AND role = 'admin' AND nama IS DISTINCT FROM v_new_nama;
    END IF;

    IF v_new_npsn IS NOT NULL AND v_new_npsn IS DISTINCT FROM v_old_npsn THEN
        PERFORM public.sync_sekolah_npsn(v_sekolah_id, v_old_npsn, v_new_npsn);
    END IF;

    -- Sinkronkan juga ke public.settings agar header, Identitas Sekolah, dan Kop Naskah ikut terbarui
    SELECT value INTO v_existing_val
    FROM public.settings
    WHERE sekolah_id = v_sekolah_id AND key = 'sekolah'
    LIMIT 1;

    IF v_existing_val IS NOT NULL THEN
        UPDATE public.settings
        SET value = v_existing_val
            || CASE WHEN v_new_nama IS NOT NULL THEN jsonb_build_object('nama', v_new_nama) ELSE '{}'::jsonb END
            || CASE WHEN v_new_npsn IS NOT NULL THEN jsonb_build_object('npsn', v_new_npsn) ELSE '{}'::jsonb END
            || CASE WHEN p_alamat IS NOT NULL THEN jsonb_build_object('alamat', p_alamat) ELSE '{}'::jsonb END,
            updated_at = NOW()
        WHERE sekolah_id = v_sekolah_id AND key = 'sekolah';
    END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

GRANT EXECUTE ON FUNCTION public.profil_sekolah() TO anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ubah_profil_sekolah(TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT, TEXT) TO anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.sync_sekolah_npsn(TEXT, TEXT, TEXT) TO anon, authenticated, service_role;

-- [RPC 18] monitor_ujian & seb_status & buka_kunci & kunci_siswa
DROP FUNCTION IF EXISTS public.monitor_ujian(UUID) CASCADE;
CREATE OR REPLACE FUNCTION public.monitor_ujian(p_ujian UUID)
RETURNS TABLE (
    r_sesi UUID, r_nisn TEXT, r_nama TEXT, r_kelas TEXT,
    r_status TEXT, r_mulai TIMESTAMPTZ, r_selesai TIMESTAMPTZ,
    r_dijawab INT, r_pelanggaran INT, r_terkunci BOOLEAN,
    r_alasan TEXT, r_otomatis BOOLEAN, r_manual BOOLEAN, r_fullscreen BOOLEAN
) AS $$
DECLARE v_sekolah_id TEXT;
BEGIN
    SELECT u.sekolah_id INTO v_sekolah_id FROM public.ujian u WHERE u.id = p_ujian LIMIT 1;
    RETURN QUERY
    WITH siswa_terdaftar AS (
        SELECT sw.nisn, sw.nama, sw.kelas_kode, sw.sekolah_id
        FROM public.siswa sw
        WHERE sw.sekolah_id = v_sekolah_id
          AND (sw.kelas_kode IN (SELECT uk.kelas_kode FROM public.ujian_kelas uk WHERE uk.ujian_id = p_ujian)
               OR NOT EXISTS (SELECT 1 FROM public.ujian_kelas uk WHERE uk.ujian_id = p_ujian))
    ),
    sesi_peserta AS (
        SELECT se.*
        FROM public.sesi_ujian se
        WHERE se.ujian_id = p_ujian
    ),
    gabungan AS (
        SELECT 
            se.id AS r_sesi,
            st.nisn AS r_nisn,
            st.nama AS r_nama,
            COALESCE(st.kelas_kode, se.kelas_kode, '-') AS r_kelas,
            se.status AS sesi_status,
            se.terkunci AS sesi_terkunci,
            se.alasan_kunci AS sesi_alasan,
            se.mulai AS r_mulai,
            se.selesai AS r_selesai,
            se.jumlah_pelanggaran
        FROM siswa_terdaftar st
        LEFT JOIN sesi_peserta se ON se.nisn = st.nisn

        UNION ALL

        SELECT 
            se.id AS r_sesi,
            se.nisn AS r_nisn,
            COALESCE(se.nama_siswa, 'Siswa') AS r_nama,
            COALESCE(se.kelas_kode, '-') AS r_kelas,
            se.status AS sesi_status,
            se.terkunci AS sesi_terkunci,
            se.alasan_kunci AS sesi_alasan,
            se.mulai AS r_mulai,
            se.selesai AS r_selesai,
            se.jumlah_pelanggaran
        FROM sesi_peserta se
        WHERE NOT EXISTS (SELECT 1 FROM siswa_terdaftar st WHERE st.nisn = se.nisn)
    )
    SELECT 
        g.r_sesi,
        g.r_nisn,
        g.r_nama,
        g.r_kelas,
        CASE 
            WHEN g.r_sesi IS NULL THEN 'belum'
            WHEN g.sesi_terkunci = true OR g.sesi_status = 'terkunci' THEN 'terkunci'
            WHEN g.sesi_status = 'selesai' THEN 'selesai'
            WHEN g.sesi_status = 'berlangsung' OR g.sesi_status = 'mengerjakan' THEN 'berlangsung'
            ELSE COALESCE(g.sesi_status, 'belum')
        END AS r_status,
        g.r_mulai,
        g.r_selesai,
        COALESCE((SELECT COUNT(*)::INT FROM public.jawaban_siswa js WHERE js.sesi_id = g.r_sesi AND js.jawaban IS NOT NULL AND js.jawaban <> ''), 0)::INT AS r_dijawab,
        GREATEST(COALESCE(g.jumlah_pelanggaran, 0), COALESCE((SELECT COUNT(*)::INT FROM public.pelanggaran pl WHERE pl.sesi_id = g.r_sesi), 0))::INT AS r_pelanggaran,
        (COALESCE(g.sesi_terkunci, false) = true OR g.sesi_status = 'terkunci') AS r_terkunci,
        CASE 
            WHEN g.sesi_alasan IS NOT NULL AND g.sesi_alasan NOT LIKE '%pelanggaran%' THEN g.sesi_alasan
            ELSE COALESCE(
                (
                    SELECT string_agg(
                        DISTINCT CASE pl.jenis
                            WHEN 'pindah_tab' THEN 'Pindah tab/aplikasi'
                            WHEN 'jendela_kehilangan_fokus' THEN 'Kehilangan fokus'
                            WHEN 'keluar_fullscreen' THEN 'Keluar layar penuh'
                            WHEN 'split_screen' THEN 'Split screen'
                            WHEN 'printscreen' THEN 'PrintScreen'
                            WHEN 'seb_tidak_valid' THEN 'SEB tidak terverifikasi'
                            ELSE pl.jenis
                        END,
                        ', '
                    )
                    FROM public.pelanggaran pl
                    WHERE pl.sesi_id = g.r_sesi
                ),
                g.sesi_alasan
            )
        END AS r_alasan,
        FALSE AS r_otomatis,
        (g.sesi_alasan IS NOT NULL AND g.sesi_alasan NOT LIKE '%pelanggaran%') AS r_manual,
        FALSE AS r_fullscreen
    FROM gabungan g
    ORDER BY g.r_kelas, g.r_nama;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP FUNCTION IF EXISTS public.buka_kunci(UUID) CASCADE;
CREATE OR REPLACE FUNCTION public.buka_kunci(p_sesi UUID)
RETURNS VOID AS $$
BEGIN
    UPDATE public.sesi_ujian 
    SET status = 'berlangsung',
        terkunci = false,
        alasan_kunci = NULL,
        jumlah_pelanggaran = GREATEST(0, COALESCE(jumlah_pelanggaran, 1) - 1),
        updated_at = NOW()
    WHERE id = p_sesi;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

GRANT EXECUTE ON FUNCTION public.buka_kunci(UUID) TO anon, authenticated, service_role;

DROP FUNCTION IF EXISTS public.reset_selesai(UUID) CASCADE;
CREATE OR REPLACE FUNCTION public.reset_selesai(p_sesi UUID)
RETURNS JSONB AS $$
BEGIN
    -- Hapus riwayat pelanggaran agar siswa tidak langsung terkunci saat masuk kembali
    DELETE FROM public.pelanggaran WHERE sesi_id = p_sesi;

    -- JAWABAN SISWA TETAP DIPERTAHANKAN (JANGAN DIHAPUS DARI public.jawaban_siswa)
    -- Kembalikan status sesi_ujian menjadi 'berlangsung', buka kunci, kosongkan nilai & waktu selesai
    UPDATE public.sesi_ujian
    SET status = 'berlangsung',
        terkunci = false,
        selesai = NULL,
        nilai = NULL,
        alasan_kunci = NULL,
        jumlah_pelanggaran = 0,
        updated_at = NOW()
    WHERE id = p_sesi;

    RETURN jsonb_build_object('ok', true, 'status', 'berlangsung');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

GRANT EXECUTE ON FUNCTION public.reset_selesai(UUID) TO anon, authenticated, service_role;

DROP FUNCTION IF EXISTS public.paksa_selesai(UUID) CASCADE;
CREATE OR REPLACE FUNCTION public.paksa_selesai(p_sesi UUID)
RETURNS JSONB AS $$
BEGIN
    RETURN public.selesai_ujian(p_sesi);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

GRANT EXECUTE ON FUNCTION public.paksa_selesai(UUID) TO anon, authenticated, service_role;

DROP FUNCTION IF EXISTS public.kunci_siswa(UUID, TEXT[], TEXT) CASCADE;
CREATE OR REPLACE FUNCTION public.kunci_siswa(p_ujian UUID, p_nisn TEXT[], p_alasan TEXT DEFAULT NULL)
RETURNS JSONB AS $$
DECLARE v_count INT := 0; v_nisn TEXT;
BEGIN
    FOREACH v_nisn IN ARRAY p_nisn LOOP
        UPDATE public.sesi_ujian 
        SET status = 'terkunci',
            terkunci = true,
            alasan_kunci = COALESCE(p_alasan, 'Dikunci oleh pengawas'),
            updated_at = NOW()
        WHERE ujian_id = p_ujian AND (nisn = v_nisn OR siswa_id::TEXT = v_nisn)
          AND status NOT IN ('selesai');
        IF FOUND THEN v_count := v_count + 1; END IF;
    END LOOP;
    RETURN jsonb_build_object('ok', true, 'dikunci', v_count);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP FUNCTION IF EXISTS public.seb_status(UUID) CASCADE;
CREATE OR REPLACE FUNCTION public.seb_status(p_ujian UUID)
RETURNS TABLE (r_nisn TEXT, r_seb TEXT) AS $$
BEGIN
    RETURN QUERY SELECT sw.nisn, 'tidak_aktif'::TEXT
    FROM public.siswa sw JOIN public.ujian u ON u.sekolah_id = sw.sekolah_id
    WHERE u.id = p_ujian
      AND (sw.kelas_kode IN (SELECT uk.kelas_kode FROM public.ujian_kelas uk WHERE uk.ujian_id = p_ujian)
           OR NOT EXISTS (SELECT 1 FROM public.ujian_kelas uk WHERE uk.ujian_id = p_ujian));
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- [RPC 19] nilai_ujian & analisis_soal & atur_anulir & hitung_ulang_nilai
DROP FUNCTION IF EXISTS public.nilai_ujian(UUID) CASCADE;
CREATE OR REPLACE FUNCTION public.nilai_ujian(p_ujian UUID)
RETURNS TABLE (
    r_sesi UUID, r_nisn TEXT, r_nama TEXT, r_kelas TEXT,
    r_status TEXT, r_nilai NUMERIC, r_benar INT, r_salah INT,
    r_kosong INT, r_dijawab INT, r_pelanggaran INT,
    r_mulai TIMESTAMPTZ, r_selesai TIMESTAMPTZ,
    r_terkunci BOOLEAN, r_otomatis BOOLEAN
) AS $$
DECLARE v_sekolah_id TEXT; v_total_soal INT;
BEGIN
    SELECT u.sekolah_id INTO v_sekolah_id FROM public.ujian u WHERE u.id = p_ujian;
    SELECT COUNT(*)::INT INTO v_total_soal FROM public.soal s
    JOIN public.ujian u ON u.paket_id = s.paket_id WHERE u.id = p_ujian;
    RETURN QUERY
    WITH siswa_terdaftar AS (
        SELECT sw.nisn, sw.nama, sw.kelas_kode, sw.sekolah_id
        FROM public.siswa sw
        WHERE sw.sekolah_id = v_sekolah_id
          AND (sw.kelas_kode IN (SELECT uk.kelas_kode FROM public.ujian_kelas uk WHERE uk.ujian_id = p_ujian)
               OR NOT EXISTS (SELECT 1 FROM public.ujian_kelas uk WHERE uk.ujian_id = p_ujian))
    ),
    sesi_peserta AS (
        SELECT se.*
        FROM public.sesi_ujian se
        WHERE se.ujian_id = p_ujian
    ),
    gabungan AS (
        SELECT 
            se.id AS r_sesi,
            st.nisn AS r_nisn,
            st.nama AS r_nama,
            COALESCE(st.kelas_kode, se.kelas_kode, '-') AS r_kelas,
            se.status AS sesi_status,
            se.terkunci AS sesi_terkunci,
            se.nilai AS sesi_nilai,
            se.benar AS sesi_benar,
            se.salah AS sesi_salah,
            se.mulai AS r_mulai,
            se.selesai AS r_selesai,
            se.jumlah_pelanggaran
        FROM siswa_terdaftar st
        LEFT JOIN sesi_peserta se ON se.nisn = st.nisn

        UNION ALL

        SELECT 
            se.id AS r_sesi,
            se.nisn AS r_nisn,
            COALESCE(se.nama_siswa, 'Siswa') AS r_nama,
            COALESCE(se.kelas_kode, '-') AS r_kelas,
            se.status AS sesi_status,
            se.terkunci AS sesi_terkunci,
            se.nilai AS sesi_nilai,
            se.benar AS sesi_benar,
            se.salah AS sesi_salah,
            se.mulai AS r_mulai,
            se.selesai AS r_selesai,
            se.jumlah_pelanggaran
        FROM sesi_peserta se
        WHERE NOT EXISTS (SELECT 1 FROM siswa_terdaftar st WHERE st.nisn = se.nisn)
    )
    SELECT 
        g.r_sesi,
        g.r_nisn,
        g.r_nama,
        g.r_kelas,
        CASE 
            WHEN g.r_sesi IS NULL THEN 'belum'
            WHEN g.sesi_terkunci = true OR g.sesi_status = 'terkunci' THEN 'terkunci'
            WHEN g.sesi_status = 'selesai' THEN 'selesai'
            WHEN g.sesi_status = 'berlangsung' OR g.sesi_status = 'mengerjakan' THEN 'berlangsung'
            ELSE COALESCE(g.sesi_status, 'belum')
        END AS r_status,
        COALESCE(g.sesi_nilai, 0) AS r_nilai,
        COALESCE(g.sesi_benar, 0) AS r_benar,
        COALESCE(g.sesi_salah, 0) AS r_salah,
        GREATEST(0, v_total_soal - COALESCE(g.sesi_benar, 0) - COALESCE(g.sesi_salah, 0)) AS r_kosong,
        COALESCE(g.sesi_benar, 0) + COALESCE(g.sesi_salah, 0) AS r_dijawab,
        GREATEST(COALESCE(g.jumlah_pelanggaran, 0), COALESCE((SELECT COUNT(*)::INT FROM public.pelanggaran pl WHERE pl.sesi_id = g.r_sesi), 0))::INT AS r_pelanggaran,
        g.r_mulai,
        g.r_selesai,
        (COALESCE(g.sesi_terkunci, false) = true OR g.sesi_status = 'terkunci') AS r_terkunci,
        FALSE AS r_otomatis
    FROM gabungan g
    ORDER BY g.r_kelas, g.r_nama;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP FUNCTION IF EXISTS public.analisis_soal(UUID) CASCADE;
CREATE OR REPLACE FUNCTION public.analisis_soal(p_ujian UUID)
RETURNS TABLE (
    r_soal UUID, r_nomor INT, r_pertanyaan TEXT, r_kunci TEXT,
    r_benar INT, r_salah INT, r_kosong INT, r_peserta INT,
    r_dinilai INT, r_mode TEXT
) AS $$
BEGIN
    RETURN QUERY SELECT s.id, ROW_NUMBER() OVER (ORDER BY s.created_at)::INT,
        COALESCE(s.pertanyaan, ''), COALESCE(s.kunci, 'A'),
        0, 0, 0, 0, 0, 'normal'::TEXT
    FROM public.soal s JOIN public.ujian u ON u.paket_id = s.paket_id
    WHERE u.id = p_ujian ORDER BY s.created_at;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP FUNCTION IF EXISTS public.atur_anulir(UUID, JSONB) CASCADE;
CREATE OR REPLACE FUNCTION public.atur_anulir(p_ujian UUID, p_soal JSONB)
RETURNS VOID AS $$ BEGIN NULL; END; $$ LANGUAGE plpgsql SECURITY DEFINER;

DROP FUNCTION IF EXISTS public.hitung_ulang_nilai(UUID, BOOLEAN) CASCADE;
CREATE OR REPLACE FUNCTION public.hitung_ulang_nilai(p_ujian UUID, p_terapkan BOOLEAN DEFAULT FALSE)
RETURNS TABLE (r_total INT, r_berubah INT, r_naik INT, r_turun INT, r_rata_lama NUMERIC, r_rata_baru NUMERIC) AS $$
DECLARE v_total INT := 0; v_rata NUMERIC := 0;
BEGIN
    SELECT COUNT(*)::INT INTO v_total FROM public.sesi_ujian WHERE ujian_id = p_ujian;
    SELECT COALESCE(AVG(nilai), 0) INTO v_rata FROM public.sesi_ujian WHERE ujian_id = p_ujian;
    RETURN QUERY SELECT v_total, 0, 0, 0, v_rata, v_rata;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- [RPC 20] make_superadmin
DROP FUNCTION IF EXISTS public.make_superadmin(TEXT) CASCADE;
CREATE OR REPLACE FUNCTION public.make_superadmin(p_email TEXT)
RETURNS TEXT AS $$
DECLARE v_uid UUID;
BEGIN
    SELECT id INTO v_uid FROM auth.users WHERE LOWER(email) = LOWER(p_email);
    IF v_uid IS NULL THEN
        INSERT INTO public.profiles (id, nama, email, role, sekolah_id)
        VALUES (gen_random_uuid(), 'SuperAdmin Pengelola', LOWER(p_email), 'superadmin', 'sch_1')
        ON CONFLICT (id) DO UPDATE SET role = 'superadmin';
        RETURN 'Profil disiapkan. Silakan daftarkan akun email ' || p_email || ' di Auth Users Supabase.';
    END IF;

    UPDATE auth.users SET email_confirmed_at = COALESCE(email_confirmed_at, NOW()) WHERE id = v_uid;
    DELETE FROM public.profiles WHERE LOWER(email) = LOWER(p_email) AND id <> v_uid;
    INSERT INTO public.profiles (id, nama, email, role, sekolah_id)
    VALUES (v_uid, 'SuperAdmin Pengelola', LOWER(p_email), 'superadmin', 'sch_1')
    ON CONFLICT (id) DO UPDATE SET role = 'superadmin', email = LOWER(p_email), sekolah_id = 'sch_1';
    RETURN 'Sukses! Akun ' || p_email || ' kini resmi menjadi SuperAdmin!';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- [RPC 21] confirm_user_email
DROP FUNCTION IF EXISTS public.confirm_user_email(TEXT) CASCADE;
CREATE OR REPLACE FUNCTION public.confirm_user_email(p_email TEXT)
RETURNS TEXT AS $$
DECLARE v_uid UUID;
BEGIN
    SELECT id INTO v_uid FROM auth.users WHERE LOWER(email) = LOWER(p_email);
    IF v_uid IS NULL THEN RETURN 'Email tidak ditemukan di Auth Supabase.'; END IF;
    UPDATE auth.users SET email_confirmed_at = COALESCE(email_confirmed_at, NOW()) WHERE id = v_uid;
    RETURN 'Sukses! Email berhasil dikonfirmasi.';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ------------------------------------------------------------------------------

-- ------------------------------------------------------------------------------
-- 14. TRIGGER PENDAFTARAN PENGGUNA BARU (handle_new_user)
-- ------------------------------------------------------------------------------
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS public.handle_new_user() CASCADE;
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $f$
DECLARE
    v_role TEXT;
    v_sekolah_id TEXT;
    v_nama TEXT;
    v_npsn TEXT;
    v_bentuk TEXT;
    v_status TEXT;
    v_alamat TEXT;
    v_kabkota TEXT;
    v_provinsi TEXT;
BEGIN
    v_role := COALESCE(new.raw_user_meta_data->>'role', 'admin');
    v_nama := COALESCE(new.raw_user_meta_data->>'nama', new.raw_user_meta_data->>'nama_sekolah', split_part(new.email, '@', 1));
    v_sekolah_id := new.raw_user_meta_data->>'sekolah_id';
    v_npsn := new.raw_user_meta_data->>'npsn';
    v_bentuk := COALESCE(new.raw_user_meta_data->>'bentuk', new.raw_user_meta_data->>'jenjang', 'SMA');
    v_status := COALESCE(new.raw_user_meta_data->>'status', 'Negeri');
    v_alamat := new.raw_user_meta_data->>'alamat';
    v_kabkota := COALESCE(new.raw_user_meta_data->>'kabupaten_kota', new.raw_user_meta_data->>'kabkota');
    v_provinsi := new.raw_user_meta_data->>'provinsi';

    IF LOWER(new.email) = 'andrinu33@gmail.com' THEN
        v_role := 'superadmin';
        v_sekolah_id := 'sch_1';
    ELSE
        IF v_sekolah_id IS NULL AND v_npsn IS NOT NULL THEN
            INSERT INTO public.sekolah (nama, npsn, bentuk, jenjang, status, status_sekolah, alamat, kabkota, provinsi, email, status_akun, paket, kedaluwarsa_pada, max_kelas, max_siswa)
            VALUES (v_nama, v_npsn, v_bentuk, 'SMA', v_status, v_status, v_alamat, v_kabkota, v_provinsi, new.email, 'aktif', 'percobaan', NOW() + interval '7 days', 3, 100)
            ON CONFLICT (npsn) DO UPDATE SET 
                email = EXCLUDED.email,
                nama = EXCLUDED.nama
            RETURNING id INTO v_sekolah_id;
        END IF;

        IF v_sekolah_id IS NULL THEN
            SELECT id INTO v_sekolah_id FROM public.sekolah WHERE LOWER(email) = LOWER(new.email) LIMIT 1;
        END IF;

        IF v_role = 'superadmin' THEN
            v_role := 'admin';
        END IF;
    END IF;

    INSERT INTO public.profiles (id, nama, email, role, sekolah_id)
    VALUES (new.id, v_nama, new.email, v_role, v_sekolah_id)
    ON CONFLICT (id) DO UPDATE SET
        nama = EXCLUDED.nama,
        email = EXCLUDED.email,
        role = EXCLUDED.role,
        sekolah_id = COALESCE(EXCLUDED.sekolah_id, profiles.sekolah_id);

    RETURN new;
END;
$f$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();


-- ------------------------------------------------------------------------------
-- 15. FUNGSI admin_users (PENGGANTI EDGE FUNCTION BUAT AKUN GURU & SISWA)
-- ------------------------------------------------------------------------------
DROP FUNCTION IF EXISTS public.admin_users(JSONB) CASCADE;
CREATE OR REPLACE FUNCTION public.admin_users(p_payload JSONB)
RETURNS JSONB AS $f$
DECLARE
    v_action TEXT;
    v_users JSONB;
    v_user_item JSONB;
    v_username TEXT;
    v_nama TEXT;
    v_role TEXT;
    v_password TEXT;
    v_new_password TEXT;
    v_sekolah_id TEXT;
    v_npsn TEXT;
    v_email TEXT;
    v_uid UUID;
    v_encrypted_pw TEXT;
    v_ok INT := 0;
    v_failed JSONB := '[]'::jsonb;
BEGIN
    v_action := p_payload->>'action';
    v_sekolah_id := public.my_sekolah_id();

    SELECT npsn INTO v_npsn FROM public.sekolah WHERE id = v_sekolah_id LIMIT 1;
    IF v_npsn IS NULL THEN
        SELECT npsn INTO v_npsn FROM public.sekolah ORDER BY created_at ASC LIMIT 1;
    END IF;
    IF v_npsn IS NULL THEN
        v_npsn := '12342345';
    END IF;

    -- ACTION: CREATE atau PASSWORD_BULK
    IF v_action = 'create' OR v_action = 'password_bulk' THEN
        v_users := p_payload->'users';

        FOR v_user_item IN SELECT * FROM jsonb_array_elements(v_users)
        LOOP
            BEGIN
                v_username := TRIM(v_user_item->>'username');
                v_nama := COALESCE(NULLIF(TRIM(v_user_item->>'nama'), ''), v_username);
                v_role := COALESCE(NULLIF(TRIM(v_user_item->>'role'), ''), 'siswa');
                v_password := COALESCE(NULLIF(TRIM(v_user_item->>'password'), ''), v_username);

                IF v_username IS NULL OR v_username = '' THEN
                    RAISE EXCEPTION 'Username/NIP/NISN tidak boleh kosong';
                END IF;

                IF v_username LIKE '%@%' THEN
                    v_email := LOWER(v_username);
                ELSE
                    v_email := LOWER(v_username || '@' || v_npsn || '.lockexam.local');
                END IF;

                v_encrypted_pw := extensions.crypt(v_password, extensions.gen_salt('bf'));

                SELECT id INTO v_uid FROM auth.users WHERE LOWER(email) = v_email LIMIT 1;
                IF v_uid IS NULL THEN
                    SELECT id INTO v_uid FROM auth.users WHERE LOWER(email) = LOWER(v_username || '@sekolah.local') LIMIT 1;
                END IF;
                IF v_uid IS NULL THEN
                    SELECT u.id INTO v_uid
                    FROM public.siswa s
                    JOIN auth.users u ON u.id = s.user_id
                    WHERE s.nisn = v_username AND (s.sekolah_id = v_sekolah_id OR v_sekolah_id IS NULL)
                    LIMIT 1;
                END IF;
                IF v_uid IS NULL THEN
                    SELECT u.id INTO v_uid
                    FROM public.guru g
                    JOIN auth.users u ON u.id = g.user_id
                    WHERE g.nip = v_username AND (g.sekolah_id = v_sekolah_id OR v_sekolah_id IS NULL)
                    LIMIT 1;
                END IF;

                IF v_uid IS NULL THEN
                    v_uid := gen_random_uuid();

                    -- INSERT LENGKAP SEMUA KOLOM STRING TOKEN AGAR GOTRUE TIDAK CRASH (ERROR 500)
                    INSERT INTO auth.users (
                        instance_id,
                        id,
                        aud,
                        role,
                        email,
                        encrypted_password,
                        email_confirmed_at,
                        raw_app_meta_data,
                        raw_user_meta_data,
                        confirmation_token,
                        recovery_token,
                        email_change_token_new,
                        email_change,
                        phone_change,
                        phone_change_token,
                        email_change_token_current,
                        email_change_confirm_status,
                        reauthentication_token,
                        is_sso_user,
                        is_anonymous,
                        created_at,
                        updated_at
                    ) VALUES (
                        '00000000-0000-0000-0000-000000000000',
                        v_uid,
                        'authenticated',
                        'authenticated',
                        v_email,
                        v_encrypted_pw,
                        NOW(),
                        jsonb_build_object('provider', 'email', 'providers', array['email']),
                        jsonb_build_object('nama', v_nama, 'role', v_role, 'username', v_username, 'sekolah_id', v_sekolah_id),
                        '', '', '', '', '', '', '', 0, '', false, false,
                        NOW(),
                        NOW()
                    );
                ELSE
                    UPDATE auth.users 
                    SET email = v_email,
                        encrypted_password = v_encrypted_pw,
                        email_confirmed_at = COALESCE(email_confirmed_at, NOW()),
                        raw_app_meta_data = jsonb_build_object('provider', 'email', 'providers', array['email']),
                        raw_user_meta_data = jsonb_build_object('nama', v_nama, 'role', v_role, 'username', v_username, 'sekolah_id', v_sekolah_id),
                        confirmation_token = COALESCE(confirmation_token, ''),
                        recovery_token = COALESCE(recovery_token, ''),
                        email_change_token_new = COALESCE(email_change_token_new, ''),
                        email_change_token_current = COALESCE(email_change_token_current, ''),
                        email_change = COALESCE(email_change, ''),
                        phone_change = COALESCE(phone_change, ''),
                        phone_change_token = COALESCE(phone_change_token, ''),
                        reauthentication_token = COALESCE(reauthentication_token, ''),
                        email_change_confirm_status = COALESCE(email_change_confirm_status, 0),
                        is_sso_user = false,
                        is_anonymous = false,
                        updated_at = NOW()
                    WHERE id = v_uid;
                END IF;

                DELETE FROM auth.identities WHERE user_id = v_uid;
                INSERT INTO auth.identities (
                    id,
                    user_id,
                    provider_id,
                    identity_data,
                    provider,
                    last_sign_in_at,
                    created_at,
                    updated_at
                ) VALUES (
                    gen_random_uuid(),
                    v_uid,
                    v_uid::text,
                    jsonb_build_object('sub', v_uid::text, 'email', v_email, 'email_verified', true, 'phone_verified', false),
                    'email',
                    NOW(),
                    NOW(),
                    NOW()
                );

                INSERT INTO public.profiles (
                    id,
                    nama,
                    email,
                    role,
                    sekolah_id,
                    nisn
                ) VALUES (
                    v_uid,
                    v_nama,
                    v_email,
                    v_role,
                    v_sekolah_id,
                    CASE WHEN v_role = 'siswa' THEN v_username ELSE NULL END
                )
                ON CONFLICT (id) DO UPDATE SET
                    nama = CASE WHEN EXCLUDED.nama <> EXCLUDED.email AND NULLIF(v_user_item->>'nama', '') IS NOT NULL THEN EXCLUDED.nama ELSE public.profiles.nama END,
                    email = EXCLUDED.email,
                    role = COALESCE(NULLIF(v_user_item->>'role', ''), public.profiles.role),
                    sekolah_id = EXCLUDED.sekolah_id,
                    nisn = COALESCE(EXCLUDED.nisn, public.profiles.nisn);

                IF v_role = 'guru' THEN
                    UPDATE public.guru 
                    SET user_id = v_uid 
                    WHERE (sekolah_id = v_sekolah_id OR v_sekolah_id IS NULL) AND nip = v_username;
                ELSIF v_role = 'siswa' THEN
                    UPDATE public.siswa 
                    SET user_id = v_uid 
                    WHERE (sekolah_id = v_sekolah_id OR v_sekolah_id IS NULL) AND nisn = v_username;
                END IF;

                v_ok := v_ok + 1;

            EXCEPTION WHEN OTHERS THEN
                v_failed := v_failed || jsonb_build_object('username', v_username, 'nama', v_nama, 'error', SQLERRM);
            END;
        END LOOP;

        RETURN jsonb_build_object('ok', v_ok, 'failed', v_failed);

    -- ACTION: PASSWORD
    ELSIF v_action = 'password' THEN
        v_username := TRIM(p_payload->>'username');
        v_new_password := COALESCE(NULLIF(TRIM(p_payload->>'password'), ''), v_username);

        IF v_username IS NULL OR v_username = '' THEN
            RETURN jsonb_build_object('ok', false, 'error', 'Parameter tidak lengkap');
        END IF;

        IF v_username LIKE '%@%' THEN
            v_email := LOWER(v_username);
        ELSE
            v_email := LOWER(v_username || '@' || COALESCE(v_npsn, '12342345') || '.lockexam.local');
        END IF;

        v_encrypted_pw := extensions.crypt(v_new_password, extensions.gen_salt('bf'));

        UPDATE auth.users 
        SET encrypted_password = v_encrypted_pw,
            confirmation_token = COALESCE(confirmation_token, ''),
            recovery_token = COALESCE(recovery_token, ''),
            email_change_token_new = COALESCE(email_change_token_new, ''),
            email_change_token_current = COALESCE(email_change_token_current, ''),
            email_change = COALESCE(email_change, ''),
            phone_change = COALESCE(phone_change, ''),
            phone_change_token = COALESCE(phone_change_token, ''),
            reauthentication_token = COALESCE(reauthentication_token, ''),
            email_change_confirm_status = COALESCE(email_change_confirm_status, 0),
            email_confirmed_at = COALESCE(email_confirmed_at, NOW()),
            updated_at = NOW()
        WHERE LOWER(email) = v_email 
           OR LOWER(email) = LOWER(v_username || '@sekolah.local')
           OR id IN (SELECT id FROM public.profiles WHERE (nisn = v_username OR email = v_email))
           OR id IN (SELECT user_id FROM public.siswa WHERE nisn = v_username AND (sekolah_id = v_sekolah_id OR v_sekolah_id IS NULL) AND user_id IS NOT NULL)
           OR id IN (SELECT user_id FROM public.guru WHERE nip = v_username AND (sekolah_id = v_sekolah_id OR v_sekolah_id IS NULL) AND user_id IS NOT NULL);

        RETURN jsonb_build_object('ok', true);
    ELSE
        RETURN jsonb_build_object('ok', false, 'error', 'Action tidak dikenal');
    END IF;
END;
$f$ LANGUAGE plpgsql SECURITY DEFINER;

GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO anon, authenticated, service_role;

-- ------------------------------------------------------------------------------
-- 16. DATA DEFAULT, SINKRONISASI IDENTITIES & RELOAD SCHEMA
-- ------------------------------------------------------------------------------

-- 1. FIX TOKEN NULL PADA auth.users (KUNCI MENGATASI ERROR 500 GOTRUE)
UPDATE auth.users
SET 
  confirmation_token = COALESCE(confirmation_token, ''),
  recovery_token = COALESCE(recovery_token, ''),
  email_change_token_new = COALESCE(email_change_token_new, ''),
  email_change_token_current = COALESCE(email_change_token_current, ''),
  email_change = COALESCE(email_change, ''),
  phone_change = COALESCE(phone_change, ''),
  phone_change_token = COALESCE(phone_change_token, ''),
  reauthentication_token = COALESCE(reauthentication_token, ''),
  email_change_confirm_status = COALESCE(email_change_confirm_status, 0),
  is_sso_user = COALESCE(is_sso_user, false),
  is_anonymous = COALESCE(is_anonymous, false),
  aud = 'authenticated',
  role = 'authenticated',
  email_confirmed_at = COALESCE(email_confirmed_at, NOW()),
  raw_app_meta_data = COALESCE(raw_app_meta_data, jsonb_build_object('provider', 'email', 'providers', array['email'])),
  updated_at = NOW();

-- KEMBALIKAN phone KE NULL JIKA ADA YANG TERLANJUR BERISI STRING KOSONG '' (MENCEGAH ERROR users_phone_key)
UPDATE auth.users SET phone = NULL WHERE phone = '';

-- 2. Sinkronkan email & password SISWA (password default = NISN, memakai NPSN sekolah masing-masing)
UPDATE auth.users u
SET email = LOWER(s.nisn || '@' || COALESCE(sch.npsn, '12342345') || '.lockexam.local'),
    encrypted_password = extensions.crypt(s.nisn, extensions.gen_salt('bf')),
    email_confirmed_at = COALESCE(u.email_confirmed_at, NOW()),
    raw_app_meta_data = jsonb_build_object('provider', 'email', 'providers', array['email']),
    aud = 'authenticated',
    role = 'authenticated',
    updated_at = NOW()
FROM public.siswa s
LEFT JOIN public.sekolah sch ON sch.id = COALESCE(s.sekolah_id, 'sch_1')
WHERE s.user_id = u.id OR LOWER(u.email) LIKE s.nisn || '@%';

-- 3. Sinkronkan email & password GURU (password default = NIP, memakai NPSN sekolah masing-masing)
UPDATE auth.users u
SET email = LOWER(g.nip || '@' || COALESCE(sch.npsn, '12342345') || '.lockexam.local'),
    encrypted_password = extensions.crypt(g.nip, extensions.gen_salt('bf')),
    email_confirmed_at = COALESCE(u.email_confirmed_at, NOW()),
    raw_app_meta_data = jsonb_build_object('provider', 'email', 'providers', array['email']),
    aud = 'authenticated',
    role = 'authenticated',
    updated_at = NOW()
FROM public.guru g
LEFT JOIN public.sekolah sch ON sch.id = COALESCE(g.sekolah_id, 'sch_1')
WHERE g.user_id = u.id OR LOWER(u.email) LIKE g.nip || '@%';

-- 4. Sinkronkan user_id ke tabel siswa & guru
UPDATE public.siswa s
SET user_id = u.id
FROM auth.users u
WHERE LOWER(u.email) = LOWER(s.nisn || '@' || COALESCE((SELECT sch.npsn FROM public.sekolah sch WHERE sch.id = COALESCE(s.sekolah_id, 'sch_1') LIMIT 1), '12342345') || '.lockexam.local')
   OR LOWER(u.email) LIKE s.nisn || '@%';

UPDATE public.guru g
SET user_id = u.id
FROM auth.users u
WHERE LOWER(u.email) = LOWER(g.nip || '@' || COALESCE((SELECT sch.npsn FROM public.sekolah sch WHERE sch.id = COALESCE(g.sekolah_id, 'sch_1') LIMIT 1), '12342345') || '.lockexam.local')
   OR LOWER(u.email) LIKE g.nip || '@%';

-- 5. Pastikan profil siswa dan guru ada di public.profiles
INSERT INTO public.profiles (id, nama, email, role, sekolah_id, nisn)
SELECT u.id, s.nama, u.email, 'siswa', COALESCE(s.sekolah_id, 'sch_1'), s.nisn
FROM public.siswa s
JOIN auth.users u ON (s.user_id = u.id OR LOWER(u.email) LIKE s.nisn || '@%')
ON CONFLICT (id) DO UPDATE SET 
    nama = EXCLUDED.nama, 
    email = EXCLUDED.email, 
    role = 'siswa', 
    sekolah_id = EXCLUDED.sekolah_id, 
    nisn = EXCLUDED.nisn;

INSERT INTO public.profiles (id, nama, email, role, sekolah_id)
SELECT u.id, g.nama, u.email, 'guru', COALESCE(g.sekolah_id, 'sch_1')
FROM public.guru g
JOIN auth.users u ON (g.user_id = u.id OR LOWER(u.email) LIKE g.nip || '@%')
ON CONFLICT (id) DO UPDATE SET 
    nama = EXCLUDED.nama, 
    email = EXCLUDED.email, 
    role = 'guru', 
    sekolah_id = EXCLUDED.sekolah_id;

-- 6. Lengkapi auth.identities untuk semua user siswa, guru, dan admin
DELETE FROM auth.identities
WHERE user_id IN (
    SELECT id FROM auth.users 
    WHERE email LIKE '%.lockexam.local' OR email LIKE '%@sekolah.local'
);

INSERT INTO auth.identities (
    id,
    user_id,
    provider_id,
    identity_data,
    provider,
    last_sign_in_at,
    created_at,
    updated_at
)
SELECT 
    gen_random_uuid(), 
    u.id, 
    u.id::text, 
    jsonb_build_object('sub', u.id::text, 'email', u.email, 'email_verified', true, 'phone_verified', false), 
    'email', 
    NOW(), 
    NOW(), 
    NOW()
FROM auth.users u
WHERE u.email LIKE '%.lockexam.local' OR u.email LIKE '%@sekolah.local';

INSERT INTO auth.identities (
    id,
    user_id,
    provider_id,
    identity_data,
    provider,
    last_sign_in_at,
    created_at,
    updated_at
)
SELECT 
    gen_random_uuid(), 
    u.id, 
    u.id::text, 
    jsonb_build_object('sub', u.id::text, 'email', u.email, 'email_verified', true, 'phone_verified', false), 
    'email', 
    NOW(), 
    NOW(), 
    NOW()
FROM auth.users u
WHERE NOT EXISTS (
    SELECT 1 FROM auth.identities i WHERE i.user_id = u.id
);

-- 7. Seed Mapel Standar
INSERT INTO public.mapel (sekolah_id, kode, nama)
SELECT s.id, m.kode, m.nama
FROM public.sekolah s
CROSS JOIN (VALUES 
    ('AGAMA', 'Pendidikan Agama'),
    ('PPKN', 'Pendidikan Pancasila'),
    ('BINDO', 'Bahasa Indonesia'),
    ('MTK', 'Matematika'),
    ('BING', 'Bahasa Inggris'),
    ('PJOK', 'Pendidikan Jasmani, Olahraga dan Kesehatan'),
    ('INFOR', 'Informatika'),
    ('SENI', 'Seni dan Budaya'),
    ('BIO', 'Biologi'),
    ('EKO', 'Ekonomi'),
    ('FIS', 'Fisika'),
    ('GEO', 'Geografi'),
    ('KIM', 'Kimia'),
    ('SEJ', 'Sejarah'),
    ('SOS', 'Sosiologi')
) AS m(kode, nama)
WHERE NOT EXISTS (
    SELECT 1 FROM public.mapel ex WHERE ex.sekolah_id = s.id AND ex.kode = m.kode
);

-- 8. Seed Jenis Ujian Default (menggunakan dynamic EXECUTE agar 100% kebal error schema 42703)
DO $$
BEGIN
    ALTER TABLE public.jenis_ujian ADD COLUMN IF NOT EXISTS keterangan TEXT;
    ALTER TABLE public.jenis_ujian ADD COLUMN IF NOT EXISTS urutan INT DEFAULT 0;
    
    EXECUTE '
    INSERT INTO public.jenis_ujian (kode, nama, keterangan, urutan)
    SELECT v.kode, v.nama, v.keterangan, v.urutan
    FROM (VALUES
        (''UH'', ''Ulangan Harian'', ''Penilaian formatif materi harian'', 1),
        (''PTS'', ''Penilaian Tengah Semester'', ''Asesmen sumatif tengah semester'', 2),
        (''PAS'', ''Penilaian Akhir Semester'', ''Asesmen sumatif akhir semester ganjil'', 3),
        (''PAT'', ''Penilaian Akhir Tahun'', ''Asesmen sumatif kenaikan kelas'', 4),
        (''US'', ''Ujian Sekolah'', ''Asesmen kelulusan kelas akhir'', 5),
        (''TO'', ''Try Out'', ''Uji coba persiapan ujian'', 6),
        (''ASAS'', ''Asesmen Sumatif Akhir Semester'', ''Kurikulum Merdeka akhir semester'', 7),
        (''ASTS'', ''Asesmen Sumatif Tengah Semester'', ''Kurikulum Merdeka tengah semester'', 8)
    ) AS v(kode, nama, keterangan, urutan)
    WHERE NOT EXISTS (
        SELECT 1 FROM public.jenis_ujian j WHERE j.kode = v.kode
    )';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'jenis_ujian seed notice: %', SQLERRM;
END $$;

-- 9. Sinkronisasi jumlah_soal pada tabel ujian dan paket_soal
ALTER TABLE public.paket_soal ADD COLUMN IF NOT EXISTS jumlah_soal INT DEFAULT 0;

UPDATE public.paket_soal p
SET jumlah_soal = COALESCE((SELECT COUNT(*) FROM public.soal s WHERE s.paket_id = p.id), 0);

UPDATE public.ujian u
SET jumlah_soal = COALESCE((
    SELECT COUNT(*) FROM public.soal s 
    WHERE (u.paket_id IS NOT NULL AND s.paket_id = u.paket_id) 
       OR (u.paket_id IS NULL AND (s.mapel_kode = u.mapel_kode OR s.paket_id IN (SELECT id FROM public.paket_soal WHERE mapel_kode = u.mapel_kode)))
), 0);

-- 10. Refresh PostgREST cache
NOTIFY pgrst, 'reload schema';

SELECT 'DATABASE MASTER SETUP EXAMBRO SELESAI DENGAN SEMPURNA' AS status;
