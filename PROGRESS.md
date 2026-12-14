# Progress Temuin

Catatan progres pengembangan aplikasi Temuin (Java Swing + Maven + PostgreSQL).

## Status Umum
- **Fase saat ini**: Slice 1 (Login + Dashboard skeleton)
- **Terakhir diperbarui**: 2026-12-14

## Sudah Selesai
### Infrastruktur & Project Setup
- [x] Inisialisasi project Maven di root repo (`pom.xml`, Java 17)
- [x] Struktur paket `id.temuin` (`model`, `dao`, `ui`, `util`)
- [x] Konfigurasi koneksi DB via `src/main/resources/application.properties`

### Util & Model (dasar)
- [x] `DbConnection` (load properties, koneksi JDBC)
- [x] `HashUtil` (SHA-256 hex)
- [x] `Session` (sesi user aktif di memori)
- [x] `DialogHelper` (pesan error/info sederhana)
- [x] Model awal: `User`, `UserProfile`, `FoundSummary`, `LostSummary`

### DAO (DAO-only, tanpa SP dari Java)
- [x] `UserDao.login(username, passwordPlain)` menggunakan `PreparedStatement` + SHA-256
- [x] `UserDao.findProfileByUserId(userId)`
- [x] `DashboardDao.countFoundAvailable()`, `countLostSearching()`
- [x] `DashboardDao.latestFound(5)`, `latestLost(5)`

### UI
- [x] `App` entrypoint (tampilkan LoginFrame)
- [x] `LoginFrame`:
  - Judul “Temuin” + tagline
  - Input Username + Password
  - Tombol Login (aktif)
  - Tombol “Register / Daftar Akun” (ditampilkan, non-aktif/dummy)
  - Pesan error login: “Username atau Password Salah!”
  - Tema warna: `#043222` (primer) + `#EFE0CD` (sekunder)
- [x] `MainFrame` (Dashboard):
  - Top bar sederhana + navigasi “Lapor Temuan/Kehilangan” (non-aktif/dummy)
  - Dropdown profil (klik) menampilkan akun/role + Logout
  - Kartu ringkasan: Barang Temuan Tersedia & Laporan Kehilangan Dicari
  - Tabel 5 Temuan Terbaru & 5 Kehilangan Terbaru

### Build
- [x] `mvn -q -DskipTests compile` berhasil

## Sedang / Berikutnya (disarankan)
- [ ] Verifikasi runtime end-to-end (login seed + tampilan dashboard dengan data DB)
- [ ] Register akun (UI + DAO + validasi unik)
- [ ] Halaman/List Kehilangan + form laporan kehilangan
- [ ] Halaman/List Temuan + form laporan temuan
- [ ] Detail barang + filter/pencarian list
- [ ] Klaim/Serah Terima (form + simpan `item_receipts` + update status + log “BARANG DIAMBIL”)
- [ ] Penataan UI/UX lanjutan (responsif, validasi form, dialog konfirmasi sesuai PRD)

## Catatan
- Hash password mengikuti demo seed (`SHA-256`) sesuai keputusan proyek saat ini.
- Akses DB saat ini memakai kredensial konfigurasi lokal (`application.properties`) untuk development.

## Riwayat Perubahan Singkat
- **2026-12-14**: Slice 1 selesai (scaffold Maven, util/dao/model dasar, LoginFrame, MainFrame Dashboard, build compile sukses).
