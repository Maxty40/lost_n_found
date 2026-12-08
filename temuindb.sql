-- ============================================================================
-- Database Schema: Temuin (PostgreSQL)
-- Acuan: DB.md & ERD.mmd
-- Catatan: Kolom bertanda (asumsi/tambahan) ditambahkan agar skrip valid dan
--          dapat dijalankan di PostgreSQL.
-- ============================================================================

-- 1. Pembuatan Database
CREATE DATABASE temuin;

-- Pindah koneksi ke database temuin (khusus jika dijalankan melalui psql)
\c temuin

-- ============================================================================
-- 2. Pembuatan Tabel
-- ============================================================================

-- Tabel users
CREATE TABLE users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    username VARCHAR(100) NOT NULL UNIQUE,         -- (asumsi/tambahan)
    email VARCHAR(150) NOT NULL UNIQUE,            -- (asumsi/tambahan)
    password_hash TEXT NOT NULL,                   -- (asumsi/tambahan)
    role VARCHAR(20) NOT NULL DEFAULT 'mahasiswa', -- (asumsi/tambahan)
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()  -- (asumsi/tambahan)
);

-- Tabel user_profiles (Relasi 1:1 dengan users melalui user_id sebagai PK & FK)
CREATE TABLE user_profiles (
    user_id BIGINT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    nama_lengkap VARCHAR(150) NOT NULL,            -- (asumsi/tambahan)
    nim_atau_nip VARCHAR(50),                      -- (asumsi/tambahan)
    no_telepon VARCHAR(20),                        -- (asumsi/tambahan)
    alamat TEXT                                    -- (asumsi/tambahan)
);

-- Tabel categories
CREATE TABLE categories (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nama_kategori VARCHAR(100) NOT NULL UNIQUE,    -- (asumsi/tambahan untuk View)
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Tabel security_posts
CREATE TABLE security_posts (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nama_pos VARCHAR(100) NOT NULL,                -- (asumsi/tambahan untuk View/SP)
    lokasi VARCHAR(255)                            -- (asumsi/tambahan)
);

-- Tabel found_items
CREATE TABLE found_items (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_id BIGINT NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
    security_post_id BIGINT NOT NULL REFERENCES security_posts(id) ON DELETE RESTRICT,
    created_by BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    nama_barang VARCHAR(150) NOT NULL,             -- (untuk idx_barang_nama_kategori)
    deskripsi TEXT,                                -- (asumsi/tambahan)
    status VARCHAR(20) NOT NULL DEFAULT 'Tersedia'
        CHECK (status IN ('Tersedia', 'Diproses', 'Sudah Diambil')),
    tanggal_ditemukan DATE NOT NULL DEFAULT CURRENT_DATE, -- (untuk sp_HapusBarangTua)
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()  -- (asumsi/tambahan)
);

-- Tabel item_logs (Relasi 1:N dengan found_items)
CREATE TABLE item_logs (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, -- (asumsi/tambahan)
    found_item_id BIGINT NOT NULL REFERENCES found_items(id) ON DELETE CASCADE,
    aktivitas VARCHAR(100) NOT NULL,               -- (untuk tr_log_barang_baru: 'BARANG MASUK')
    catatan TEXT,                                  -- (asumsi/tambahan)
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()  -- (asumsi/tambahan)
);

-- Tabel item_receipts (Relasi 1:N dengan found_items)
CREATE TABLE item_receipts (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, -- (asumsi/tambahan)
    found_item_id BIGINT NOT NULL REFERENCES found_items(id) ON DELETE CASCADE,
    nama_penerima VARCHAR(150) NOT NULL,           -- (asumsi/tambahan untuk v_kuitansi_serah_terima)
    nim_penerima VARCHAR(50),                      -- (asumsi/tambahan)
    tanggal_serah_terima TIMESTAMPTZ NOT NULL DEFAULT NOW(), -- (asumsi/tambahan)
    keterangan TEXT                                -- (asumsi/tambahan)
);

-- ============================================================================
-- 3. Index
-- ============================================================================

CREATE INDEX idx_found_items_status ON found_items (status);
CREATE INDEX idx_barang_nama_kategori ON found_items (nama_barang, category_id);

-- ============================================================================
-- 4. View
-- ============================================================================

CREATE OR REPLACE VIEW v_detail_barang_dan_pos AS
SELECT
    fi.id,
    fi.nama_barang,
    fi.status,
    fi.tanggal_ditemukan,
    c.nama_kategori,
    sp.nama_pos,
    sp.lokasi
FROM found_items fi
JOIN categories c ON c.id = fi.category_id
JOIN security_posts sp ON sp.id = fi.security_post_id;

CREATE OR REPLACE VIEW v_kuitansi_serah_terima AS
SELECT
    ir.id AS receipt_id,
    fi.id AS found_item_id,
    fi.nama_barang,
    ir.nama_penerima,
    ir.nim_penerima,
    ir.tanggal_serah_terima,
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
    p_security_post_id BIGINT,
    p_created_by BIGINT,
    p_nama_barang VARCHAR,
    p_deskripsi TEXT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO found_items (category_id, security_post_id, created_by, nama_barang, deskripsi, status)
    VALUES (p_category_id, p_security_post_id, p_created_by, p_nama_barang, p_deskripsi, 'Tersedia');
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

-- ============================================================================
-- 7. User Privileges (Roles)
-- ============================================================================

CREATE ROLE admin_temuin WITH LOGIN PASSWORD 'ganti_password_admin';
CREATE ROLE satpam_temuin WITH LOGIN PASSWORD 'ganti_password_satpam';
CREATE ROLE mahasiswa_temuin WITH LOGIN PASSWORD 'ganti_password_mahasiswa';

GRANT ALL PRIVILEGES ON DATABASE temuin TO admin_temuin;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO admin_temuin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO admin_temuin;
GRANT ALL PRIVILEGES ON ALL PROCEDURES IN SCHEMA public TO admin_temuin;

GRANT SELECT, INSERT, UPDATE ON found_items, item_logs TO satpam_temuin;
GRANT SELECT ON users, user_profiles, categories, security_posts, item_receipts TO satpam_temuin;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO satpam_temuin;

GRANT SELECT ON found_items, categories TO mahasiswa_temuin;
