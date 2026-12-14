# Dokumentasi Database Temuin (PostgreSQL)

Dokumen ini merangkum struktur database sesuai `temuindb.sql` (acuan: PRD.md, DB.md, ERD.mmd).

## Ringkas
- Database: `temuin`
- Fokus data: akun pengguna + profil, kategori, pos keamanan, barang temuan (`found_items`), laporan kehilangan (`lost_items`), log aktivitas, dan kuitansi serah terima.

## Relasi Utama (ERD)
1. **`users` 1:1 `user_profiles`**  
   `user_profiles.user_id` adalah PK sekaligus FK ke `users.id` (ON DELETE CASCADE). `users.role` dibatasi `CHECK (role IN ('mahasiswa','karyawan','satpam','admin'))`.

2. **`categories` 1:N `found_items`**  
   `found_items.category_id` FK ke `categories.id` (ON DELETE RESTRICT).

3. **`security_posts` 0..1:N `found_items`**  
   `found_items.security_post_id` opsional (NULL) FK ke `security_posts.id` (ON DELETE SET NULL). Lokasi penemuan dicatat di `found_items.lokasi_ditemukan`.

4. **`users` 1:N `found_items`**  
   `found_items.created_by` FK ke `users.id` (ON DELETE RESTRICT).

5. **`categories` 1:N `lost_items`**  
   `lost_items.category_id` FK ke `categories.id` (ON DELETE RESTRICT).

6. **`users` 1:N `lost_items`**  
   `lost_items.created_by` FK ke `users.id` (ON DELETE RESTRICT).

7. **`found_items` 1:N `item_logs`**  
   `item_logs.found_item_id` FK ke `found_items.id` (ON DELETE CASCADE).

8. **`found_items` 1:N `item_receipts`**  
   `item_receipts.found_item_id` FK ke `found_items.id` (ON DELETE CASCADE). Menyimpan `tanggal_serah_terima` (TIMESTAMPTZ) dan `bukti_foto` (BYTEA NOT NULL).

## Tabel Penting (kolom kunci)
### `users`
- `id BIGINT IDENTITY PK`, `username` UNIQUE, `email` UNIQUE, `password_hash TEXT`, `role CHECK`, `created_at TIMESTAMPTZ`.

### `user_profiles`
- `user_id BIGINT PK/FK -> users.id`, `nama_lengkap`, `nim_atau_nip`, `no_telepon`, `alamat`.

### `categories`
- `id BIGINT IDENTITY PK`, `nama_kategori` UNIQUE, `updated_at TIMESTAMPTZ`.

### `security_posts`
- `id BIGINT IDENTITY PK`, `nama_pos` UNIQUE, `lokasi`.

### `found_items`
- FK: `category_id`, `security_post_id` (nullable), `created_by`.
- Data utama: `nama_barang`, `panjang_cm/lebar_cm/tinggi_cm NUMERIC(8,2) CHECK > 0`, `warna`, `lokasi_ditemukan NOT NULL`, `deskripsi TEXT NOT NULL`, `foto BYTEA NOT NULL`.
- Status: `CHECK IN ('Tersedia','Diproses','Sudah Diambil')`, default `'Tersedia'`.
- Waktu: `tanggal_ditemukan DATE DEFAULT CURRENT_DATE`, `created_at TIMESTAMPTZ DEFAULT NOW()`.

### `lost_items`
- FK: `category_id`, `created_by`.
- Data utama: `nama_barang`, dimensi `CHECK > 0`, `warna`, `lokasi_terakhir NOT NULL`, `deskripsi TEXT NOT NULL`, `foto BYTEA` (nullable).
- Status: `CHECK IN ('Dicari','Ditemukan','Ditutup')`, default `'Dicari'`.
- Waktu: `tanggal_hilang DATE DEFAULT CURRENT_DATE`, `created_at TIMESTAMPTZ DEFAULT NOW()`.

### `item_logs`
- `found_item_id FK -> found_items.id`, `aktivitas VARCHAR(100)`, `catatan TEXT`, `created_at TIMESTAMPTZ`.

### `item_receipts`
- `found_item_id FK -> found_items.id`, `nama_penerima`, `nim_penerima`, `tanggal_serah_terima TIMESTAMPTZ DEFAULT NOW()`, `bukti_foto BYTEA NOT NULL`, `keterangan TEXT`.

## Index
- `idx_found_items_status` pada `found_items(status)`
- `idx_barang_nama_kategori` pada `found_items(nama_barang, category_id)`
- `idx_lost_items_status` pada `lost_items(status)`
- `idx_lost_barang_nama_kategori` pada `lost_items(nama_barang, category_id)`

## View
- `v_detail_barang_dan_pos`: gabungan `found_items` + `categories` + `security_posts` (`LEFT JOIN` karena `security_post_id` opsional), memuat dimensi/warna/lokasi/deskripsi/status/tanggal.
- `v_kuitansi_serah_terima`: data serah terima dari `item_receipts` join `found_items`, termasuk `bukti_foto`.
- `v_summary_barang_per_kategori`: ringkasan jumlah `found_items` per kategori (`COUNT`).

## Stored Procedure
- `sp_tambah_barang(...)`: insert `found_items` (status awal `'Tersedia'`), menerima dimensi, warna, lokasi ditemukan, deskripsi, foto (BYTEA), `security_post_id` opsional (default NULL), tanggal ditemukan default hari ini.
- `sp_HapusBarangTua(p_batas_tanggal DATE)`: hapus `found_items` berstatus `'Sudah Diambil'` dan `tanggal_ditemukan < p_batas_tanggal` (pemeliharaan; umumnya untuk peran admin).
- `sp_GantiLokasiBarang(p_found_item_id BIGINT, p_security_post_id_baru BIGINT)`: update `security_post_id` pada `found_items`.

## Trigger
- `fn_log_barang_baru()` + `tr_log_barang_baru` (`AFTER INSERT` pada `found_items`): insert ke `item_logs` dengan aktivitas `'BARANG MASUK'` (`SECURITY DEFINER`, `search_path=public`).
- `fn_update_kategori_timestamp()` + `tr_update_kategori_timestamp` (`AFTER INSERT` pada `found_items`): set `categories.updated_at = NOW()` untuk kategori terkait.
- `tr_update_kategori_lost_timestamp` (`AFTER INSERT` pada `lost_items`): memanggil fungsi yang sama untuk update `categories.updated_at`.

## Seed Data (ringkas)
- `categories`: Elektronik, Dokumen & Kartu, Tas & Dompet, Kunci & Aksesoris, Pakaian & Perlengkapan, Lainnya.
- `security_posts`: Pos Gerbang Utama, Pos Gedung Kuliah, Pos Parkiran.
- Akun demo (password demo: hash SHA-256 dari string `temuin123`):
  - `mhs_demo` (mahasiswa@kampus.ac.id, role `mahasiswa`)
  - `karyawan_demo` (karyawan@kampus.ac.id, role `karyawan`)
  - `satpam_demo` (satpam@kampus.ac.id, role `satpam`)
  Masing-masing memiliki baris di `user_profiles`.

## Roles/Privileges (dari SQL)
- Role DB: `admin_temuin`, `satpam_temuin`, `karyawan_temuin`, `mahasiswa_temuin` (password di SQL perlu diganti di lingkungan nyata).
- `admin_temuin`: hak penuh pada database/schema terkait (termasuk eksekusi procedure pemeliharaan).
- `satpam_temuin`, `karyawan_temuin`, `mahasiswa_temuin` (MVP): `SELECT/INSERT/UPDATE` pada tabel operasional utama (`users`, `user_profiles`, `found_items`, `lost_items`, `item_logs`, `item_receipts`), `SELECT` pada `categories`, `security_posts`, dan views, serta `EXECUTE` pada `sp_tambah_barang` dan `sp_GantiLokasiBarang`. Tidak diberi `DELETE` pada tabel operasional di skema tersebut.

## Catatan Implementasi Aplikasi (Temuin)
- Aplikasi saat ini (Slice 1) menggunakan koneksi JDBC via `application.properties` dan login memverifikasi `username` + SHA-256(`password`) terhadap `users.password_hash`.
- Untuk fitur lanjutan, ikuti aturan PRD: validasi di UI, gunakan `PreparedStatement`, dan simpan gambar sebagai `BYTEA`.