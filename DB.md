### Penjelasan ERD Temuin

1. **`users` dengan `user_profiles` adalah One-to-One ($1:1$)**, artinya satu akun pengguna hanya memiliki satu profil detail identitas fisik, dan satu profil detail hanya bisa dimiliki oleh satu akun pengguna. _Foreign Key_ ($FK$)-nya adalah kolom `user_id` pada tabel `user_profiles` yang merujuk ke kolom `id` pada tabel `users`.
2. **`categories` dengan `found_items` adalah One-to-Many ($1:N$)**, artinya satu kategori barang (misal: Elektronik) dapat menampung banyak daftar barang temuan yang sejenis. _Foreign Key_ ($FK$)-nya adalah kolom `category_id` pada tabel `found_items` yang merujuk ke kolom `id` pada tabel `categories`.
3. **`security_posts` dengan `found_items` adalah One-to-Many ($1:N$)**, artinya satu lokasi pos satpam dapat mengamankan dan mendata banyak barang temuan yang berbeda dari lapangan. _Foreign Key_ ($FK$)-nya adalah kolom `security_post_id` pada tabel `found_items` yang merujuk ke kolom `id` pada tabel `security_posts`.
4. **`users` dengan `found_items` adalah One-to-Many ($1:N$)**, artinya satu orang petugas/satpam dapat menginput dan mendaftarkan banyak barang temuan ke dalam sistem. _Foreign Key_ ($FK$)-nya adalah kolom `created_by` pada tabel `found_items` yang merujuk ke kolom `id` pada tabel `users`.
5. **`found_items` dengan `item_logs` adalah One-to-Many ($1:N$)**, artinya satu barang temuan dapat memiliki banyak catatan riwayat aktivitas (_log history_) perubahan status seiring berjalannya waktu. _Foreign Key_ ($FK$)-nya adalah kolom `found_item_id` pada tabel `item_logs` yang merujuk ke kolom `id` pada tabel `found_items`.
6. **`found_items` dengan `item_receipts` adalah One-to-Many ($1:N$)**, artinya satu data barang temuan yang berhasil diserahkan dapat diterbitkan ke dalam rekam kuitansi digital. _Foreign Key_ ($FK$)-nya adalah kolom `found_item_id` pada tabel `item_receipts` yang merujuk ke kolom `id` pada tabel `found_items`.

### Index

- **`idx_found_items_status`** -> Fitur untuk mempercepat proses filter pencarian data barang berdasarkan status penemuannya (Tersedia/Diproses/Sudah Diambil) pada dashboard.
- **`idx_barang_nama_kategori`** -> Fitur _Composite Index_ (gabungan nama barang dan ID kategori) untuk mengoptimalkan performa kolom _search_ pencarian barang oleh mahasiswa.

### View

- **`v_detail_barang_dan_pos`** -> Penggabungan tabel `found_items`, `categories`, dan `security_posts` untuk menampilkan data barang lengkap dengan nama kategori dan pos penjaganya. Use case: Petugas admin memantau lokasi fisik penyimpanan barang temuan secara berkala.
- **`v_kuitansi_serah_terima`** -> Menampilkan rekaman data serah terima barang yang telah sukses dikembalikan kepada pemilik sahnya. Use case: Bagian manajemen keamanan mengunduh bukti pencetakan kuitansi serah terima digital.
- **`v_summary_barang_per_kategori`** -> Mengelompokkan dan menghitung total akumulasi jumlah barang temuan berdasarkan masing-masing kategori. Use case: Kepala keamanan melihat statistik visual grafik barang temuan paling sering hilang di dashboard.

### Stored Procedure

- **`sp_tambah_barang`** -> Digunakan untuk mempercepat proses input data barang temuan baru oleh satpam, di mana status barang akan otomatis ter-set awal menjadi `'Tersedia'`.
- **`sp_HapusBarangTua`** -> Digunakan sebagai fungsi pemeliharaan (_maintenance_) database untuk menghapus otomatis seluruh data barang lama yang sudah sukses diambil berdasarkan batas tanggal tertentu agar memori database tidak penuh.
- **`sp_GantiLokasiBarang`** -> Digunakan untuk memfasilitasi perbaikan data internal apabila petugas salah menginput lokasi pos satpam pengaman barang di lapangan.

### Triggers

- **`tr_log_barang_baru`** -> Setiap kali ada petugas menginput data barang temuan baru ke tabel `found_items`, trigger otomatis membuat record riwayat baru ke tabel `item_logs` dengan pesan pesan audit _“BARANG MASUK”_.
- **`tr_update_kategori_timestamp`** -> Setiap ada penambahan barang baru, trigger otomatis memperbarui kolom `updated_at` pada tabel `categories` sebagai penanda aktivitas waktu keaktifan kategori tersebut.

### User Privileges

- **`admin_temuin`** -> Memiliki hak akses penuh (`ALL PRIVILEGES`) pada seluruh tabel dan fungsi database `temuin` untuk kebutuhan pengembangan sistem dan pengelolaan data master.
- **`satpam_temuin`** -> Memiliki akses `SELECT`, `INSERT`, dan `UPDATE` pada tabel operasional (`found_items` dan `item_logs`) serta akses `SELECT` pada tabel pendukung. Satpam bertugas mengelola operasional barang di lapangan namun **tidak memiliki hak akses hapus (`DELETE`)** demi mencegah manipulasi.
- **`mahasiswa_temuin`** -> Memiliki akses `SELECT` pada tabel informasi publik seperti `found_items` dan `categories` untuk melihat daftar katalog barang hilang.
