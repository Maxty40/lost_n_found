package id.temuin.model;

public class UserProfile {
    private long userId;
    private String namaLengkap;
    private String nimAtauNip;
    private String noTelepon;
    private String alamat;

    public UserProfile() {}

    public long getUserId() { return userId; }
    public void setUserId(long userId) { this.userId = userId; }
    public String getNamaLengkap() { return namaLengkap; }
    public void setNamaLengkap(String namaLengkap) { this.namaLengkap = namaLengkap; }
    public String getNimAtauNip() { return nimAtauNip; }
    public void setNimAtauNip(String nimAtauNip) { this.nimAtauNip = nimAtauNip; }
    public String getNoTelepon() { return noTelepon; }
    public void setNoTelepon(String noTelepon) { this.noTelepon = noTelepon; }
    public String getAlamat() { return alamat; }
    public void setAlamat(String alamat) { this.alamat = alamat; }
}
