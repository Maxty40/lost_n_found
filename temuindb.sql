-- ============================================================================
-- Database Schema: Temuin (PostgreSQL)
-- Acuan: PRD.md, DB.md & ERD.mmd
-- ============================================================================

-- 1. Pembuatan Database
CREATE DATABASE IF NOT EXISTS temuin;

-- Pindah koneksi ke database temuin (khusus jika dijalankan melalui psql)
\c temuin

-- ============================================================================
-- 2. Pembuatan Tabel
-- ============================================================================

-- Tabel users
CREATE TABLE users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    username VARCHAR(100) NOT NULL UNIQUE,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'mahasiswa'
        CHECK (role IN ('mahasiswa', 'karyawan', 'satpam', 'admin')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Tabel user_profiles (Relasi 1:1 dengan users melalui user_id sebagai PK & FK)
CREATE TABLE user_profiles (
    user_id BIGINT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    nama_lengkap VARCHAR(150) NOT NULL,
    nim_atau_nip VARCHAR(50),
    no_telepon VARCHAR(20),
    alamat TEXT
);

-- Tabel categories
CREATE TABLE categories (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nama_kategori VARCHAR(100) NOT NULL UNIQUE,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Tabel security_posts
CREATE TABLE security_posts (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nama_pos VARCHAR(100) NOT NULL UNIQUE,
    lokasi VARCHAR(255)
);

-- Tabel found_items (Laporan barang temuan)
CREATE TABLE found_items (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_id BIGINT NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
    security_post_id BIGINT REFERENCES security_posts(id) ON DELETE SET NULL,
    created_by BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    nama_barang VARCHAR(150) NOT NULL,
    panjang_cm NUMERIC(8,2) NOT NULL CHECK (panjang_cm > 0),
    lebar_cm NUMERIC(8,2) NOT NULL CHECK (lebar_cm > 0),
    tinggi_cm NUMERIC(8,2) NOT NULL CHECK (tinggi_cm > 0),
    warna VARCHAR(50) NOT NULL,
    lokasi_ditemukan VARCHAR(255) NOT NULL,
    deskripsi TEXT NOT NULL,
    foto BYTEA NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Tersedia'
        CHECK (status IN ('Tersedia', 'Diproses', 'Sudah Diambil')),
    tanggal_ditemukan DATE NOT NULL DEFAULT CURRENT_DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Tabel lost_items (Laporan kehilangan barang)
CREATE TABLE lost_items (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_id BIGINT NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
    created_by BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    nama_barang VARCHAR(150) NOT NULL,
    panjang_cm NUMERIC(8,2) NOT NULL CHECK (panjang_cm > 0),
    lebar_cm NUMERIC(8,2) NOT NULL CHECK (lebar_cm > 0),
    tinggi_cm NUMERIC(8,2) NOT NULL CHECK (tinggi_cm > 0),
    warna VARCHAR(50) NOT NULL,
    lokasi_terakhir VARCHAR(255) NOT NULL,
    deskripsi TEXT NOT NULL,
    foto BYTEA,
    status VARCHAR(20) NOT NULL DEFAULT 'Dicari'
        CHECK (status IN ('Dicari', 'Ditemukan', 'Ditutup')),
    tanggal_hilang DATE NOT NULL DEFAULT CURRENT_DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Tabel item_logs (Relasi 1:N dengan found_items)
CREATE TABLE item_logs (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    found_item_id BIGINT NOT NULL REFERENCES found_items(id) ON DELETE CASCADE,
    aktivitas VARCHAR(100) NOT NULL,
    catatan TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Tabel item_receipts (Relasi 1:N dengan found_items)
CREATE TABLE item_receipts (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    found_item_id BIGINT NOT NULL REFERENCES found_items(id) ON DELETE CASCADE,
    nama_penerima VARCHAR(150) NOT NULL,
    nim_penerima VARCHAR(50),
    tanggal_serah_terima TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    bukti_foto BYTEA NOT NULL,
    keterangan TEXT
);

-- ============================================================================
-- 3. Index
-- ============================================================================

CREATE INDEX idx_found_items_status ON found_items (status);
CREATE INDEX idx_barang_nama_kategori ON found_items (nama_barang, category_id);
CREATE INDEX idx_lost_items_status ON lost_items (status);
CREATE INDEX idx_lost_barang_nama_kategori ON lost_items (nama_barang, category_id);

-- ============================================================================
-- 4. View
-- ============================================================================

CREATE OR REPLACE VIEW v_detail_barang_dan_pos AS
SELECT
    fi.id,
    fi.nama_barang,
    fi.panjang_cm,
    fi.lebar_cm,
    fi.tinggi_cm,
    fi.warna,
    fi.lokasi_ditemukan,
    fi.deskripsi,
    fi.status,
    fi.tanggal_ditemukan,
    fi.created_at,
    c.id AS category_id,
    c.nama_kategori,
    sp.id AS security_post_id,
    sp.nama_pos,
    sp.lokasi AS lokasi_pos
FROM found_items fi
JOIN categories c ON c.id = fi.category_id
LEFT JOIN security_posts sp ON sp.id = fi.security_post_id;

CREATE OR REPLACE VIEW v_kuitansi_serah_terima AS
SELECT
    ir.id AS receipt_id,
    fi.id AS found_item_id,
    fi.nama_barang,
    ir.nama_penerima,
    ir.nim_penerima,
    ir.tanggal_serah_terima,
    ir.bukti_foto,
    ir.keterangan
FROM item_receipts ir
JOIN found_items fi ON fi.id = ir.found_item_id;

CREATE OR REPLACE VIEW v_summary_barang_per_kategori AS
SELECT
    c.id AS category_id,
    c.nama_kategori,
    COUNT(fi.id) AS total_barang
FROM categories c
LEFT JOIN found_items fi ON fi.category_id = c.id
GROUP BY c.id, c.nama_kategori;

-- ============================================================================
-- 5. Stored Procedure
-- ============================================================================

CREATE OR REPLACE PROCEDURE sp_tambah_barang(
    p_category_id BIGINT,
    p_created_by BIGINT,
    p_nama_barang VARCHAR,
    p_panjang_cm NUMERIC,
    p_lebar_cm NUMERIC,
    p_tinggi_cm NUMERIC,
    p_warna VARCHAR,
    p_lokasi_ditemukan VARCHAR,
    p_deskripsi TEXT,
    p_foto BYTEA,
    p_security_post_id BIGINT DEFAULT NULL,
    p_tanggal_ditemukan DATE DEFAULT CURRENT_DATE
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO found_items (
        category_id, security_post_id, created_by, nama_barang,
        panjang_cm, lebar_cm, tinggi_cm, warna,
        lokasi_ditemukan, deskripsi, foto, status, tanggal_ditemukan
    )
    VALUES (
        p_category_id, p_security_post_id, p_created_by, p_nama_barang,
        p_panjang_cm, p_lebar_cm, p_tinggi_cm, p_warna,
        p_lokasi_ditemukan, p_deskripsi, p_foto, 'Tersedia', p_tanggal_ditemukan
    );
END;
$$;

CREATE OR REPLACE PROCEDURE sp_HapusBarangTua(p_batas_tanggal DATE)
LANGUAGE plpgsql
AS $$
BEGIN
    DELETE FROM found_items
    WHERE status = 'Sudah Diambil'
      AND tanggal_ditemukan < p_batas_tanggal;
END;
$$;

CREATE OR REPLACE PROCEDURE sp_GantiLokasiBarang(
    p_found_item_id BIGINT,
    p_security_post_id_baru BIGINT
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE found_items
    SET security_post_id = p_security_post_id_baru
    WHERE id = p_found_item_id;
END;
$$;

-- ============================================================================
-- 6. Trigger & Trigger Function
-- ============================================================================

CREATE OR REPLACE FUNCTION fn_log_barang_baru()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    INSERT INTO item_logs (found_item_id, aktivitas)
    VALUES (NEW.id, 'BARANG MASUK');
    RETURN NEW;
END;
$$;

CREATE TRIGGER tr_log_barang_baru
AFTER INSERT ON found_items
FOR EACH ROW
EXECUTE FUNCTION fn_log_barang_baru();

CREATE OR REPLACE FUNCTION fn_update_kategori_timestamp()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    UPDATE categories
    SET updated_at = NOW()
    WHERE id = NEW.category_id;
    RETURN NEW;
END;
$$;

CREATE TRIGGER tr_update_kategori_timestamp
AFTER INSERT ON found_items
FOR EACH ROW
EXECUTE FUNCTION fn_update_kategori_timestamp();

CREATE TRIGGER tr_update_kategori_lost_timestamp
AFTER INSERT ON lost_items
FOR EACH ROW
EXECUTE FUNCTION fn_update_kategori_timestamp();

-- ============================================================================
-- 7. Seed Data Awal (Kategori, Pos Keamanan, dan Akun Demo)
-- ============================================================================

INSERT INTO categories (nama_kategori) VALUES
    ('Elektronik'),
    ('Dokumen & Kartu'),
    ('Tas & Dompet'),
    ('Kunci & Aksesoris'),
    ('Pakaian & Perlengkapan'),
    ('Lainnya');

INSERT INTO security_posts (nama_pos, lokasi) VALUES
    ('Pos Gerbang Utama', 'Area Depan Gerbang Kampus'),
    ('Pos Gedung Kuliah', 'Lobi Lantai 1 Gedung Kuliah Utama'),
    ('Pos Parkiran', 'Area Parkir Motor & Mobil Mahasiswa');

-- Password demo seluruh akun seed di bawah: temuin123 (SHA-256 hex)
INSERT INTO users (username, email, password_hash, role) VALUES
    ('mhs_demo', 'mahasiswa@kampus.ac.id', '8893a803d164f2bfb745d0a53118961ead40954b262c7cac8f4cffd6365ad4d5', 'mahasiswa'),
    ('karyawan_demo', 'karyawan@kampus.ac.id', '8893a803d164f2bfb745d0a53118961ead40954b262c7cac8f4cffd6365ad4d5', 'karyawan'),
    ('satpam_demo', 'satpam@kampus.ac.id', '8893a803d164f2bfb745d0a53118961ead40954b262c7cac8f4cffd6365ad4d5', 'satpam');

INSERT INTO user_profiles (user_id, nama_lengkap, nim_atau_nip, no_telepon, alamat)
SELECT id, 'Mahasiswa Demo', '230101001', '081234567890', 'Asrama Mahasiswa Kampus'
FROM users WHERE username = 'mhs_demo';

INSERT INTO user_profiles (user_id, nama_lengkap, nim_atau_nip, no_telepon, alamat)
SELECT id, 'Karyawan Demo', '19880512001', '081234567891', 'Gedung Administrasi Kampus'
FROM users WHERE username = 'karyawan_demo';

INSERT INTO user_profiles (user_id, nama_lengkap, nim_atau_nip, no_telepon, alamat)
SELECT id, 'Satpam Demo', 'SEC-001', '081234567892', 'Pos Gerbang Utama Kampus'
FROM users WHERE username = 'satpam_demo';

-- ============================================================================
-- 8. User Privileges (Roles)
-- ============================================================================

CREATE ROLE admin_temuin WITH LOGIN PASSWORD 'ganti_password_admin';
CREATE ROLE satpam_temuin WITH LOGIN PASSWORD 'ganti_password_satpam';
CREATE ROLE karyawan_temuin WITH LOGIN PASSWORD 'ganti_password_karyawan';
CREATE ROLE mahasiswa_temuin WITH LOGIN PASSWORD 'ganti_password_mahasiswa';

GRANT ALL PRIVILEGES ON DATABASE temuin TO admin_temuin;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO admin_temuin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO admin_temuin;
GRANT ALL PRIVILEGES ON ALL PROCEDURES IN SCHEMA public TO admin_temuin;

-- Hak akses operasional MVP (seluruh user login dapat melapor, mencari, dan memproses serah terima tanpa DELETE)
GRANT SELECT, INSERT, UPDATE ON users, user_profiles, found_items, lost_items, item_logs, item_receipts
    TO satpam_temuin, karyawan_temuin, mahasiswa_temuin;
GRANT SELECT ON categories, security_posts
    TO satpam_temuin, karyawan_temuin, mahasiswa_temuin;
GRANT SELECT ON v_detail_barang_dan_pos, v_kuitansi_serah_terima, v_summary_barang_per_kategori
    TO satpam_temuin, karyawan_temuin, mahasiswa_temuin;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public
    TO satpam_temuin, karyawan_temuin, mahasiswa_temuin;
GRANT EXECUTE ON PROCEDURE
    sp_tambah_barang(BIGINT, BIGINT, VARCHAR, NUMERIC, NUMERIC, NUMERIC, VARCHAR, VARCHAR, TEXT, BYTEA, BIGINT, DATE),
    sp_GantiLokasiBarang(BIGINT, BIGINT)
    TO satpam_temuin, karyawan_temuin, mahasiswa_temuin;
