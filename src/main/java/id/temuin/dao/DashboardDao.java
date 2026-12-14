package id.temuin.dao;

import id.temuin.model.FoundSummary;
import id.temuin.model.LostSummary;
import id.temuin.util.DbConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public class DashboardDao {
    public int countFoundAvailable() {
        String sql = "SELECT COUNT(*) FROM found_items WHERE status = 'Tersedia'";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int countLostSearching() {
        String sql = "SELECT COUNT(*) FROM lost_items WHERE status = 'Dicari'";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public List<FoundSummary> latestFound(int limit) {
        List<FoundSummary> list = new ArrayList<>();
        String sql = "SELECT fi.id, fi.nama_barang, c.nama_kategori, fi.tanggal_ditemukan, fi.status " +
                "FROM found_items fi JOIN categories c ON c.id = fi.category_id " +
                "ORDER BY fi.created_at DESC LIMIT ?";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    FoundSummary s = new FoundSummary();
                    s.setId(rs.getLong("id"));
                    s.setNamaBarang(rs.getString("nama_barang"));
                    s.setKategori(rs.getString("nama_kategori"));
                    s.setTanggalDitemukan(rs.getObject("tanggal_ditemukan", LocalDate.class));
                    s.setStatus(rs.getString("status"));
                    list.add(s);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<LostSummary> latestLost(int limit) {
        List<LostSummary> list = new ArrayList<>();
        String sql = "SELECT li.id, li.nama_barang, c.nama_kategori, li.tanggal_hilang, li.status " +
                "FROM lost_items li JOIN categories c ON c.id = li.category_id " +
                "ORDER BY li.created_at DESC LIMIT ?";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    LostSummary s = new LostSummary();
                    s.setId(rs.getLong("id"));
                    s.setNamaBarang(rs.getString("nama_barang"));
                    s.setKategori(rs.getString("nama_kategori"));
                    s.setTanggalHilang(rs.getObject("tanggal_hilang", LocalDate.class));
                    s.setStatus(rs.getString("status"));
                    list.add(s);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}