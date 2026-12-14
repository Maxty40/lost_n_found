package id.temuin.dao;

import id.temuin.model.User;
import id.temuin.model.UserProfile;
import id.temuin.util.DbConnection;
import id.temuin.util.HashUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.OffsetDateTime;

public class UserDao {
    public User login(String username, String plainPassword) {
        String sql = "SELECT id, username, email, role, created_at FROM users WHERE username = ? AND password_hash = ?";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            ps.setString(2, HashUtil.sha256Hex(plainPassword));
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User u = new User();
                    u.setId(rs.getLong("id"));
                    u.setUsername(rs.getString("username"));
                    u.setEmail(rs.getString("email"));
                    u.setRole(rs.getString("role"));
                    u.setCreatedAt(rs.getObject("created_at", OffsetDateTime.class));
                    return u;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public UserProfile findProfileByUserId(long userId) {
        String sql = "SELECT user_id, nama_lengkap, nim_atau_nip, no_telepon, alamat FROM user_profiles WHERE user_id = ?";
        try (Connection conn = DbConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    UserProfile p = new UserProfile();
                    p.setUserId(rs.getLong("user_id"));
                    p.setNamaLengkap(rs.getString("nama_lengkap"));
                    p.setNimAtauNip(rs.getString("nim_atau_nip"));
                    p.setNoTelepon(rs.getString("no_telepon"));
                    p.setAlamat(rs.getString("alamat"));
                    return p;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }
}