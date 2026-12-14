package id.temuin.model;

import java.time.LocalDate;

public class LostSummary {
    private long id;
    private String namaBarang;
    private String kategori;
    private LocalDate tanggalHilang;
    private String status;

    public LostSummary() {}

    public LostSummary(long id, String namaBarang, String kategori, LocalDate tanggalHilang, String status) {
        this.id = id;
        this.namaBarang = namaBarang;
        this.kategori = kategori;
        this.tanggalHilang = tanggalHilang;
        this.status = status;
    }

    public long getId() { return id; }
    public void setId(long id) { this.id = id; }
    public String getNamaBarang() { return namaBarang; }
    public void setNamaBarang(String namaBarang) { this.namaBarang = namaBarang; }
    public String getKategori() { return kategori; }
    public void setKategori(String kategori) { this.kategori = kategori; }
    public LocalDate getTanggalHilang() { return tanggalHilang; }
    public void setTanggalHilang(LocalDate tanggalHilang) { this.tanggalHilang = tanggalHilang; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}
