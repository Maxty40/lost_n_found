package id.temuin.ui;

import id.temuin.dao.DashboardDao;
import id.temuin.dao.UserDao;
import id.temuin.model.FoundSummary;
import id.temuin.model.LostSummary;
import id.temuin.model.User;
import id.temuin.model.UserProfile;
import id.temuin.util.Session;

import javax.swing.*;
import javax.swing.table.DefaultTableModel;
import java.awt.*;
import java.util.List;

public class MainFrame extends JFrame {
    private final Color primary = new Color(4, 50, 34); // #043222
    private final Color secondary = new Color(239, 224, 205); // #EFE0CD

    public MainFrame() {
        setTitle("Temuin - Dashboard");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setSize(1100, 720);
        setLocationRelativeTo(null);
        setMinimumSize(new Dimension(1024, 680));

        setLayout(new BorderLayout());
        add(buildTopBar(), BorderLayout.NORTH);
        add(buildDashboardPanel(), BorderLayout.CENTER);
    }

    private JPanel buildTopBar() {
        JPanel top = new JPanel(new BorderLayout());
        top.setBackground(primary);
        top.setBorder(BorderFactory.createEmptyBorder(10, 16, 10, 16));

        JLabel appName = new JLabel("Temuin");
        appName.setFont(new Font("SansSerif", Font.BOLD, 20));
        appName.setForeground(Color.WHITE);
        top.add(appName, BorderLayout.WEST);

        JPanel centerNav = new JPanel(new FlowLayout(FlowLayout.CENTER, 16, 0));
        centerNav.setOpaque(false);
        JButton btnLaporTemuan = new JButton("Lapor Temuan");
        JButton btnLaporKehilangan = new JButton("Lapor Kehilangan");
        btnLaporTemuan.setEnabled(false);
        btnLaporKehilangan.setEnabled(false);
        styleNavButton(btnLaporTemuan);
        styleNavButton(btnLaporKehilangan);
        centerNav.add(btnLaporTemuan);
        centerNav.add(btnLaporKehilangan);
        top.add(centerNav, BorderLayout.CENTER);

        User u = Session.getCurrentUser();
        String label = u != null ? u.getUsername() : "User";
        UserDao ud = new UserDao();
        if (u != null) {
            UserProfile p = ud.findProfileByUserId(u.getId());
            if (p != null && p.getNamaLengkap() != null && !p.getNamaLengkap().isBlank()) {
                label = p.getNamaLengkap();
            }
        }
        JButton profileBtn = new JButton(label + " ▾");
        profileBtn.setFocusPainted(false);
        profileBtn.setBackground(secondary);
        profileBtn.setForeground(primary);
        JPopupMenu menu = new JPopupMenu();
        JMenuItem info = new JMenuItem("Akun: " + (u != null ? u.getUsername() : "-"));
        JMenuItem role = new JMenuItem("Role: " + (u != null ? u.getRole() : "-"));
        JMenuItem logout = new JMenuItem("Logout");
        info.setEnabled(false);
        role.setEnabled(false);
        logout.addActionListener(e -> {
            Session.clear();
            SwingUtilities.invokeLater(() -> {
                new LoginFrame().setVisible(true);
                this.dispose();
            });
        });
        menu.add(info);
        menu.add(role);
        menu.addSeparator();
        menu.add(logout);
        profileBtn.addActionListener(e -> menu.show(profileBtn, 0, profileBtn.getHeight()));

        JPanel right = new JPanel(new FlowLayout(FlowLayout.RIGHT, 8, 0));
        right.setOpaque(false);
        right.add(profileBtn);
        top.add(right, BorderLayout.EAST);

        return top;
    }

    private void styleNavButton(JButton b) {
        b.setBackground(secondary);
        b.setForeground(primary);
        b.setFocusPainted(false);
    }

    private JPanel buildDashboardPanel() {
        JPanel panel = new JPanel(new BorderLayout(12, 12));
        panel.setBackground(Color.WHITE);
        panel.setBorder(BorderFactory.createEmptyBorder(16, 16, 16, 16));

        JLabel heading = new JLabel("Dashboard");
        heading.setFont(new Font("SansSerif", Font.BOLD, 22));
        heading.setForeground(primary);
        panel.add(heading, BorderLayout.NORTH);

        DashboardDao dao = new DashboardDao();
        int foundAvail = dao.countFoundAvailable();
        int lostSearch = dao.countLostSearching();

        JPanel cards = new JPanel(new GridLayout(1, 2, 12, 12));
        cards.setOpaque(false);
        cards.add(makeCard("Barang Temuan Tersedia", String.valueOf(foundAvail)));
        cards.add(makeCard("Laporan Kehilangan Dicari", String.valueOf(lostSearch)));

        List<FoundSummary> founds = dao.latestFound(5);
        List<LostSummary> losts = dao.latestLost(5);

        JPanel tables = new JPanel(new GridLayout(1, 2, 12, 12));
        tables.setOpaque(false);
        tables.add(makeTablePanel("Temuan Terbaru (5)", new String[]{"Nama", "Kategori", "Tanggal", "Status"}, founds));
        tables.add(makeTablePanel("Kehilangan Terbaru (5)", new String[]{"Nama", "Kategori", "Tanggal", "Status"}, losts));

        JPanel center = new JPanel();
        center.setOpaque(false);
        center.setLayout(new BoxLayout(center, BoxLayout.Y_AXIS));
        cards.setMaximumSize(new Dimension(Integer.MAX_VALUE, 140));
        center.add(cards);
        center.add(Box.createVerticalStrut(16));
        center.add(tables);

        panel.add(center, BorderLayout.CENTER);
        return panel;
    }

    private JPanel makeCard(String title, String value) {
        JPanel c = new JPanel();
        c.setLayout(new BoxLayout(c, BoxLayout.Y_AXIS));
        c.setBackground(secondary);
        c.setBorder(BorderFactory.createCompoundBorder(
                BorderFactory.createLineBorder(primary, 1),
                BorderFactory.createEmptyBorder(14, 14, 14, 14)
        ));
        JLabel t = new JLabel(title);
        t.setFont(new Font("SansSerif", Font.PLAIN, 12));
        t.setForeground(primary);
        JLabel v = new JLabel(value);
        v.setFont(new Font("SansSerif", Font.BOLD, 28));
        v.setForeground(primary);
        c.add(t);
        c.add(Box.createVerticalStrut(8));
        c.add(v);
        return c;
    }

    private JPanel makeTablePanel(String title, String[] cols, List<?> rows) {
        JPanel p = new JPanel(new BorderLayout(6, 6));
        p.setOpaque(false);
        JLabel l = new JLabel(title);
        l.setFont(new Font("SansSerif", Font.BOLD, 14));
        l.setForeground(primary);
        p.add(l, BorderLayout.NORTH);

        DefaultTableModel model = new DefaultTableModel(cols, 0) {
            @Override public boolean isCellEditable(int r, int c) { return false; }
        };
        for (Object o : rows) {
            if (o instanceof FoundSummary f) {
                model.addRow(new Object[]{f.getNamaBarang(), f.getKategori(), f.getTanggalDitemukan(), f.getStatus()});
            } else if (o instanceof LostSummary ls) {
                model.addRow(new Object[]{ls.getNamaBarang(), ls.getKategori(), ls.getTanggalHilang(), ls.getStatus()});
            }
        }
        JTable table = new JTable(model);
        table.setRowHeight(24);
        JScrollPane sp = new JScrollPane(table);
        p.add(sp, BorderLayout.CENTER);
        return p;
    }
}