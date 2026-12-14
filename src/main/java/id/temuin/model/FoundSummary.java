package id.temuin.model;

import java.time.LocalDate;

public class FoundSummary {
    private long id;
    private String namaBarang;
    private String kategori;
    private LocalDate tanggalDitemukan;
    private String status;

    public FoundSummary() {}

    public FoundSummary(long id, String namaBarang, String kategori, LocalDate tanggalDitemukan, String status) {
        this.id = id;
        this.namaBarang = namaBarang;
        this.kategori = kategori;
        this.tanggalDitemukan = tanggalDitemukan;
        this.status = status;
    }

    public long getId() { return id; }
    public void setId(long id) { this.id = id; }
    public String getNamaBarang() { return namaBarang; }
    public void setNamaBarang(String namaBarang) { this.namaBarang = namaBarang; }
    public String getKategori() { return kategori; }
    public void setKategori(String kategori) { this.kategori = kategori; }
    public LocalDate getTanggalDitemukan() { return tanggalDitemukan; }
    public void setTanggalDitemukan(LocalDate tanggalDitemukan) { this.tanggalDitemukan = tanggalDitemukan; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}
