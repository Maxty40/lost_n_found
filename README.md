# Temuin (Lost & Found Kampus)

Temuin adalah aplikasi desktop Java (Swing) untuk membantu civitas kampus (mahasiswa, karyawan, satpam) mencatat dan mencari barang temuan/kehilangan, serta mendokumentasikan serah terima barang di lingkungan kampus.

## Tujuan

- Mempermudah pelaporan, pencarian, dan serah terima barang temuan maupun kehilangan.
- Menyediakan dashboard ringkas untuk memantau data terbaru (temuan/kehilangan).
- Menjadi media pembelajaran penerapan OOP + JDBC/DAO pada aplikasi desktop terhubung PostgreSQL.

## Fitur (ringkas)

- **Saat ini (Slice 1)**: Login (username + password, hash SHA-256 demo) dan Dashboard (ringkasan + 5 Temuan Terbaru + 5 Kehilangan Terbaru).
- **Direncanakan (MVP sesuai PRD)**: Register akun, halaman Kehilangan/Temuan + form laporan, detail barang, filter/pencarian, klaim/serah terima (bukti foto), dan alur terkait lainnya.

## Tech Stack

- Java 17+ (disarankan)
- Java Swing
- Apache Maven
- PostgreSQL
- JDBC (`org.postgresql:postgresql`)
- Foto disimpan sebagai `BYTEA` di database (diunggah via `JFileChooser`)

## Struktur Project (saat ini)

```
.
├── pom.xml
├── src/main/java/id/temuin/
│   ├── App.java
│   ├── dao/
│   ├── model/
│   ├── ui/
│   └── util/
├── src/main/resources/application.properties
├── temuindb.sql
├── PRD.md
├── DB.md
├── ERD.mmd
└── PROGRESS.md
```

## Prasyarat

- JDK 17+ terpasang
- Maven terpasang
- PostgreSQL berjalan lokal

## Setup Database

1. Buat/import database menggunakan file `temuindb.sql` (membuat DB `temuin`, tabel, view, trigger, seed, dll).
2. Pastikan akun demo tersedia (seed di `temuindb.sql`), contoh:
   - `mhs_demo` / `temuin123`
   - `karyawan_demo` / `temuin123`
   - `satpam_demo` / `temuin123`
3. Jika DB belum ter-import, jalankan (sesuaikan user/host):
   ```bash
   psql -U postgres -h localhost -p 5432 -f temuindb.sql
   ```

## Konfigurasi Aplikasi

Edit file `src/main/resources/application.properties`:

```properties
db.url=jdbc:postgresql://localhost:5432/temuin
db.user=[USERNAME_DB_ANDA]
db.password=[PASSWORD_DB_ANDA]
```

> Catatan: nilai di atas adalah contoh untuk development lokal. Sesuaikan dengan environment kamu.

## Menjalankan Aplikasi

Dari root repo:

```bash
mvn -q -DskipTests compile
```

Jalankan class main:

- Via IDE: jalankan `id.temuin.App`
- Via Maven (jika ada plugin exec): tambahkan plugin lalu `mvn exec:java -Dexec.mainClass="id.temuin.App"`

Aplikasi akan membuka **Login** terlebih dahulu.

## Catatan Keamanan (penting)

- Password demo di seed memakai **SHA-256** (untuk keperluan tugas/demo). Untuk produksi sebaiknya migrasi ke hashing yang lebih aman (mis. BCrypt/salt) dan perbaiki manajemen kredensial (jangan hardcode password di repo).

## Dokumen Pendukung

- `PRD.md`: kebutuhan produk dan fitur
- `DB.md` / `temuindb.sql` / `ERD.mmd`: struktur database dan relasi
- `PROGRESS.md`: catatan progres pengembangan
