# Product Requirements Document (PRD) — Temuin

> **Status:** v1.1 — Siap Implementasi (RBAC Fase Lanjutan masih tentatif)  
> **Konteks:** Tugas Akhir Mata Kuliah Pemrograman Berbasis Objek (PBO) — Java Desktop  
> **Acuan Database:** `temuindb.sql`, `DB.md`, `ERD.mmd` (PostgreSQL)

---

## 1. Ringkasan Produk

**Temuin** adalah aplikasi desktop berbasis Java untuk pelaporan, penelusuran, dan serah terima barang hilang maupun barang temuan di lingkungan kampus. Aplikasi ini membantu mahasiswa dan petugas kampus (satpam/karyawan) mencatat barang yang ditemukan beserta fotonya, melaporkan barang yang hilang, mencari data barang, serta mendokumentasikan serah terima barang dalam satu sistem terpusat.

### Tujuan Proyek
1. Mempermudah pelaporan, pencarian, dan serah terima barang temuan maupun barang hilang di area kampus.
2. Menyediakan dashboard ringkas untuk memantau barang temuan dan laporan kehilangan terbaru.
3. Menerapkan prinsip Pemrograman Berbasis Objek (Encapsulation, Inheritance, Polymorphism, Abstraction) dan pola DAO pada aplikasi desktop Java Swing yang terhubung ke PostgreSQL.

---

## 2. Target Pengguna & Hak Akses

### Target Pengguna
1. **Mahasiswa:** Pengguna di area kampus yang kehilangan barang atau menemukan barang milik orang lain.
2. **Karyawan Kampus:** Staf/karyawan kampus yang melaporkan kehilangan atau temuan barang di area kerja/kampus.
3. **Satpam / Petugas Keamanan:** Petugas lapangan yang menerima, mencatat, mengamankan barang di pos, dan memproses serah terima.
4. **Admin (Tentatif):** Pengelola sistem/master data pada pengembangan lanjutan.

### Model Autentikasi, Registrasi, & Hak Akses
- **Login & Register:** User dapat masuk menggunakan akun yang sudah ada maupun mendaftar akun baru melalui tombol **"Register / Daftar Akun"** di halaman Login. Selain registrasi mandiri, database menyediakan **seed akun awal** untuk peran **Mahasiswa**, **Karyawan**, dan **Satpam**.
- **Hak Akses Fase MVP:** Semua pengguna yang berhasil login memiliki **hak akses yang sama** (dapat melihat Dashboard, Halaman Kehilangan, Halaman Temuan, Detail Barang, membuat laporan temuan/kehilangan, serta memproses konfirmasi klaim/serah terima).
- **Rencana Tentatif (Fase Lanjutan):** Pemisahan hak akses berbasis peran (*Role-Based Access Control* / RBAC), misalnya membedakan kewenangan Admin, Satpam/Petugas, Karyawan, dan Mahasiswa untuk kelola pos satpam, hapus data, atau verifikasi serah terima.

---

## 3. Tech Stack & Arsitektur Teknis

| Komponen | Teknologi |
| :--- | :--- |
| Bahasa Pemrograman | Java (JDK 17+ direkomendasikan) |
| GUI Framework | Java Swing (mendukung NetBeans GUI Builder / hand-coded Swing) |
| Build Tool & Dependency | Apache Maven (`pom.xml`) |
| Database | PostgreSQL (mengacu pada `temuindb.sql`) |
| Konektivitas DB | JDBC (`org.postgresql:postgresql`) |
| Penyimpanan Foto | File gambar dipilih via `JFileChooser`, byte gambar disimpan langsung di PostgreSQL (`BYTEA` / BLOB); tangkapan webcam opsional di tahap lanjut |

### Rancangan Struktur OOP (PBO)
- **`model`**:
  - `User`, `UserProfile`, `Category`, `SecurityPost`, `Dimensi` (`panjangCm`, `lebarCm`, `tinggiCm`), `ItemReceipt`
  - Abstract class `ItemReport` (atribut bersama: `id`, `namaBarang`, `categoryId`, `dimensi`, `warna`, `deskripsi`, `foto` (`byte[]`), `status`, `createdBy`, `createdAt`)
  - Subclass `FoundItem extends ItemReport` (atribut khusus: `lokasiDitemukan`, `securityPostId` *(opsional)*, `tanggalDitemukan`)
  - Subclass `LostItem extends ItemReport` (atribut khusus: `lokasiTerakhir`, `tanggalHilang`)
- **`dao`**: Kelas/interface akses PostgreSQL via JDBC (`UserDao`, `FoundItemDao`, `LostItemDao`, `CategoryDao`, `SecurityPostDao`, `ItemReceiptDao`).
- **`ui`**: Halaman Swing berbasis `JFrame` / `JPanel` (`LoginFrame`, `RegisterDialog`/`RegisterPanel`, `MainFrame` dengan navigasi ke `DashboardPanel`, `LostItemsPanel`, `FoundItemsPanel`, `LostReportFormPanel`, `FoundReportFormPanel`, `ItemDetailDialog`, `ClaimHandoverDialog`).
- **`util`**: Koneksi JDBC (`DbConnection`), helper upload/preview gambar (`ImageHelper`), validasi & dialog konfirmasi/notifikasi (`DialogHelper`).

---

## 4. Alur Pengguna (User Flows)

### 4.1 Login & Register Akun
1. User membuka aplikasi Desktop Temuin dan melihat halaman **Login**.
2. Jika sudah memiliki akun (termasuk akun seed Mahasiswa, Karyawan, atau Satpam), user memasukkan username/email dan password lalu klik **Login**.
3. Jika belum memiliki akun, user menekan tombol **"Register / Daftar Akun"**, mengisi data akun (`username`, `email`, `password`, `nama lengkap`, `NIM/NIP`, `no_telepon`, dan peran/status pengguna), lalu menyimpan. Sistem memvalidasi keunikan username/email dan menyimpan ke `users` & `user_profiles`.
4. Setelah login berhasil, sistem menyimpan sesi user aktif dan mengarahkan user ke **Halaman Dashboard**.

### 4.2 Kasus #1 — Melaporkan Barang Temuan (Lapor Temuan)
1. User menemukan barang hilang di area kampus dan membuka aplikasi Desktop Temuin.
2. User membuka halaman **Temuan**, lalu menekan tombol **"Lapor Temuan"**.
3. User mengisi form temuan:
   - Nama Barang *(wajib)*
   - Kategori *(wajib, dropdown dari `categories`)*
   - Dimensi *(wajib, dipecah menjadi input **Panjang**, **Lebar**, dan **Tinggi** dalam cm)*
   - Warna *(wajib)*
   - Lokasi Ditemukan *(wajib, misal "Kantin" atau "Gedung B Lt. 2")*
   - Lokasi Pos / Titik Penyerahan (`security_posts`) *(opsional, diisi jika barang sudah dititipkan ke pos satpam)*
   - Tanggal Ditemukan *(wajib, default hari ini)*
   - Deskripsi / Ciri Khusus *(wajib)*
4. User memilih/memotret foto barang temuan *(wajib)* melalui `JFileChooser` dengan pratinjau gambar di form (dukungan webcam dicatat sebagai opsi tahap lanjut).
5. User menekan tombol **Simpan / Laporkan**. Sistem memvalidasi seluruh kolom wajib.
6. Sistem menampilkan **dialog konfirmasi** (Ya / Tidak): *"Apakah data barang temuan sudah benar dan siap disimpan?"*
   - **Jika Tidak:** Dialog tertutup dan user tetap berada di halaman form tanpa kehilangan isian.
   - **Jika Ya:** Sistem menyimpan data ke `found_items` (trigger `tr_log_barang_baru` otomatis mencatat `'BARANG MASUK'` di `item_logs`), menampilkan **notifikasi berhasil**, lalu mengarahkan user ke **Halaman Temuan** dan barang baru tampil di daftar.

### 4.3 Kasus #2 — Melaporkan Kehilangan Barang (Lapor Kehilangan)
1. User kehilangan barang di area kampus dan membuka aplikasi Desktop Temuin.
2. User membuka halaman **Kehilangan**, lalu menekan tombol **"Lapor Kehilangan"**.
3. User mengisi form kehilangan:
   - Nama Barang *(wajib)*
   - Kategori *(wajib, dropdown dari `categories`)*
   - Dimensi *(wajib, dipecah menjadi input **Panjang**, **Lebar**, dan **Tinggi** dalam cm)*
   - Warna *(wajib)*
   - Lokasi Terakhir Terlihat *(wajib)*
   - Tanggal Hilang *(wajib, default hari ini)*
   - Deskripsi / Ciri Khusus *(wajib)*
4. User menambahkan foto barang **apabila ada** *(opsional)* melalui `JFileChooser` dengan pratinjau gambar.
5. User menekan tombol **Simpan / Laporkan**. Sistem memvalidasi seluruh kolom wajib.
6. Sistem menampilkan **dialog konfirmasi** (Ya / Tidak): *"Apakah data laporan kehilangan sudah benar dan siap disimpan?"*
   - **Jika Tidak:** Dialog tertutup dan user tetap berada di halaman form tanpa kehilangan isian.
   - **Jika Ya:** Sistem menyimpan data ke `lost_items`, menampilkan **notifikasi berhasil**, lalu mengarahkan user ke **Halaman Kehilangan** dan laporan baru tampil di daftar.

### 4.4 Detail Barang & Klaim / Serah Terima
1. Dari **Dashboard**, **Halaman Temuan**, atau **Halaman Kehilangan**, user memilih salah satu item untuk membuka **Detail Barang** (menampilkan seluruh informasi, dimensi terperinci, deskripsi lengkap, dan pratinjau foto ukuran besar).
2. Pada barang temuan yang berstatus `'Tersedia'` atau `'Diproses'`, user dapat menekan tombol **"Klaim / Serah Terima"** untuk membuka **Form Konfirmasi Serah Terima**.
3. User mengisi form konfirmasi serah terima:
   - **Nama** penerima / pengklaim *(wajib)*
   - **Jam** serah terima *(wajib, misal input jam/waktu `HH:mm` dengan default waktu saat ini yang digabung dengan tanggal serah terima)*
   - **Bukti Foto** serah terima *(wajib, dipilih via `JFileChooser` dengan pratinjau)*
   - Kolom pendukung dari `item_receipts` bila diperlukan: `NIM/NIP Penerima` & `Keterangan` *(opsional)*
4. Sistem memvalidasi kelengkapan form dan menampilkan dialog konfirmasi Ya/Tidak.
   - **Jika Tidak:** Tetap di form konfirmasi serah terima.
   - **Jika Ya:** Sistem menyimpan bukti serah terima ke `item_receipts`, memperbarui status barang di `found_items` menjadi `'Sudah Diambil'`, mencatat aktivitas serah terima di `item_logs`, dan menampilkan notifikasi berhasil.

---

## 5. Kebutuhan Fungsional & Halaman Aplikasi

### Prioritas MVP (Wajib Diimplementasikan)

| ID | Fitur / Halaman | Deskripsi Kebutuhan |
| :--- | :--- | :--- |
| **F-01** | **Login & Register Akun** | Autentikasi menggunakan `users` dan pendaftaran akun baru (`users` + `user_profiles`) lewat tombol **Register / Daftar Akun**, ditambah seed akun Mahasiswa, Karyawan, dan Satpam. |
| **F-02** | **Halaman Dashboard** | Menampilkan ringkasan statistik singkat serta daftar terbaru sebagian barang temuan dan laporan kehilangan, dengan akses cepat ke halaman detail maupun halaman daftar. |
| **F-03** | **Halaman Kehilangan** | Menampilkan daftar laporan kehilangan (nama, kategori, dimensi P×L×T, warna, lokasi terakhir, tanggal hilang, status, foto bila ada) + tombol **"Lapor Kehilangan"**. |
| **F-04** | **Form Lapor Kehilangan** | Form dengan input dimensi terpisah (Panjang, Lebar, Tinggi), deskripsi wajib, foto opsional (`JFileChooser`), validasi, dialog konfirmasi Ya/Tidak, notifikasi sukses, dan redirect ke Halaman Kehilangan. |
| **F-05** | **Halaman Temuan** | Menampilkan daftar barang temuan (nama, kategori, dimensi P×L×T, warna, pos penyimpanan, tanggal ditemukan, status, foto barang) + tombol **"Lapor Temuan"**. |
| **F-06** | **Form Lapor Temuan** | Form dengan input dimensi terpisah (Panjang, Lebar, Tinggi), deskripsi wajib, foto wajib (`JFileChooser`), validasi, dialog konfirmasi Ya/Tidak, notifikasi sukses, dan redirect ke Halaman Temuan. |
| **F-07** | **Pencarian & Filter Daftar** | Filter dan pencarian pada Halaman Temuan & Halaman Kehilangan berdasarkan kata kunci nama barang, kategori (`idx_barang_nama_kategori`), dan status (`idx_found_items_status`). |
| **F-08** | **Detail Barang** | Halaman/dialog detail untuk melihat foto ukuran penuh dan seluruh atribut barang (termasuk panjang, lebar, tinggi, deskripsi, lokasi/pos, pelapor, dan status). |
| **F-09** | **Klaim / Serah Terima** | Form konfirmasi berisi **nama**, **jam**, dan **bukti foto** (serta opsional NIM/keterangan) yang menyimpan ke `item_receipts`, mengubah status `found_items` ke `'Sudah Diambil'`, dan mencatat `item_logs`. |

### Prioritas Lanjutan / Tentatif (Phase 2)

| ID | Fitur | Catatan |
| :--- | :--- | :--- |
| **F-10** | **RBAC Admin vs Petugas vs Mahasiswa** | Pembatasan hak akses spesifik per peran (kelola `security_posts`, `categories`, `sp_HapusBarangTua`, atau verifikasi klaim khusus Satpam/Admin). |
| **F-11** | **Tangkapan Kamera (Webcam)** | Pengambilan foto langsung dari webcam pada form Lapor Temuan dan Form Serah Terima sebagai pelengkap `JFileChooser`. |

---

## 6. Penyesuaian Skema Database (`temuindb.sql`)

Skema PostgreSQL di `temuindb.sql` menjadi acuan utama dan perlu disesuaikan pada tahap implementasi agar mendukung seluruh fitur MVP:

1. **Penyesuaian Tabel `found_items`:**
   - Kolom `deskripsi` ditetapkan `TEXT NOT NULL` (wajib).
   - Kolom dimensi terpisah: `panjang_cm NUMERIC(8,2) NOT NULL`, `lebar_cm NUMERIC(8,2) NOT NULL`, `tinggi_cm NUMERIC(8,2) NOT NULL` (`CHECK > 0`).
   - Kolom `warna VARCHAR(50) NOT NULL`, `lokasi_ditemukan VARCHAR(255) NOT NULL`, dan `foto BYTEA NOT NULL`.
   - `security_post_id` dibuat opsional (`NULL` jika belum dititipkan ke pos satpam), dan `v_detail_barang_dan_pos` menggunakan `LEFT JOIN security_posts`.
   - `sp_tambah_barang` diperbarui menerima seluruh parameter wajib baru serta `p_security_post_id DEFAULT NULL`.
2. **Penambahan Tabel Baru `lost_items`:**
   - Kolom: `id` (PK), `category_id` (FK -> `categories`), `created_by` (FK -> `users`), `nama_barang VARCHAR(150) NOT NULL`, `panjang_cm NUMERIC(8,2) NOT NULL`, `lebar_cm NUMERIC(8,2) NOT NULL`, `tinggi_cm NUMERIC(8,2) NOT NULL` (`CHECK > 0`), `warna VARCHAR(50) NOT NULL`, `lokasi_terakhir VARCHAR(255) NOT NULL`, `tanggal_hilang DATE NOT NULL`, `deskripsi TEXT NOT NULL`, `foto BYTEA` *(nullable)*, `status VARCHAR(20) NOT NULL DEFAULT 'Dicari'` (`'Dicari'`, `'Ditemukan'`, `'Ditutup'`), `created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()`.
   - Dilengkapi index `idx_lost_items_status` dan `idx_lost_barang_nama_kategori`.
3. **Penyesuaian Tabel `item_receipts` & View `v_kuitansi_serah_terima`:**
   - Kolom `bukti_foto BYTEA NOT NULL` ditambahkan pada `item_receipts` dan ditampilkan pada `v_kuitansi_serah_terima`.
   - `tanggal_serah_terima TIMESTAMPTZ` menyimpan gabungan tanggal dan jam dari form konfirmasi serah terima.
4. **Constraint Role & Seed Data Awal:**
   - `users.role` dilengkapi constraint `CHECK (role IN ('mahasiswa', 'karyawan', 'satpam', 'admin'))`.
   - Seed `users` & `user_profiles` tersedia untuk **Mahasiswa**, **Karyawan**, dan **Satpam** (password demo SHA-256 `temuin123`), bersama seed `categories` dan `security_posts`.
5. **Penyesuaian Hak Akses DB (`User Privileges`):**
   - Ditambahkan role `karyawan_temuin`, dan seluruh role operasional MVP (`satpam_temuin`, `karyawan_temuin`, `mahasiswa_temuin`) diberi hak `SELECT, INSERT, UPDATE` pada tabel operasional (tanpa `DELETE`) serta `EXECUTE` pada `sp_tambah_barang` dan `sp_GantiLokasiBarang`. Trigger function dibuat `SECURITY DEFINER` agar insert dari role non-admin tidak terblokir izin tabel `categories`/`item_logs`.

---

## 7. Kebutuhan Non-Fungsional

1. **Usability:** Navigasi antar halaman utama (Dashboard, Kehilangan, Temuan) selalu konsisten; dialog konfirmasi Ya/Tidak tidak menghapus isian form ketika user memilih "Tidak".
2. **Integritas Data:** Validasi kolom wajib (termasuk angka positif untuk panjang/lebar/tinggi dan format jam serah terima) dilakukan di sisi Swing UI sebelum dialog konfirmasi dan dijaga oleh constraint PostgreSQL.
3. **Keamanan Dasar:** Password pada `users` disimpan sebagai hash (misal BCrypt/SHA-256 + salt), dan seluruh query JDBC memakai `PreparedStatement` untuk mencegah SQL Injection.
4. **Kompatibilitas Layar:** Tampilan Swing tetap rapi pada resolusi minimal `1024x768`.

---

## 8. Catatan Pengembangan (Tentatif)

- **Pembagian Hak Akses (RBAC):** Saat ini seluruh user (Mahasiswa, Karyawan, Satpam) memiliki hak akses yang sama di level aplikasi. Jika di pertengahan pengembangan diputuskan bahwa **Admin** dan **Satpam** memiliki fitur eksklusif (misal hanya Satpam/Admin yang dapat memproses Klaim/Serah Terima atau mengelola master `security_posts`), arsitektur `User.role` di tabel `users` sudah siap dipakai untuk pembatasan akses tanpa mengubah struktur dasar aplikasi.
