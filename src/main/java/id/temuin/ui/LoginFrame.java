package id.temuin.ui;

import id.temuin.dao.UserDao;
import id.temuin.model.User;
import id.temuin.util.DialogHelper;
import id.temuin.util.Session;

import javax.swing.*;
import java.awt.*;

public class LoginFrame extends JFrame {
    private final Color primary = new Color(4, 50, 34); // #043222
    private final Color secondary = new Color(239, 224, 205); // #EFE0CD

    private final JTextField usernameField = new JTextField(20);
    private final JPasswordField passwordField = new JPasswordField(20);

    public LoginFrame() {
        setTitle("Temuin - Login");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setSize(460, 560);
        setLocationRelativeTo(null);
        setResizable(false);

        JPanel root = new JPanel(new GridBagLayout());
        root.setBackground(secondary);
        setContentPane(root);

        JPanel card = new JPanel();
        card.setLayout(new BoxLayout(card, BoxLayout.Y_AXIS));
        card.setBackground(Color.WHITE);
        card.setBorder(BorderFactory.createEmptyBorder(28, 32, 28, 32));

        JLabel title = new JLabel("Temuin");
        title.setFont(new Font("SansSerif", Font.BOLD, 32));
        title.setForeground(primary);
        title.setAlignmentX(Component.CENTER_ALIGNMENT);

        JLabel tagline = new JLabel("Temukan barang hilang/temuan di kampus");
        tagline.setFont(new Font("SansSerif", Font.PLAIN, 12));
        tagline.setForeground(Color.DARK_GRAY);
        tagline.setAlignmentX(Component.CENTER_ALIGNMENT);

        JLabel userLabel = new JLabel("Username");
        userLabel.setFont(new Font("SansSerif", Font.PLAIN, 12));
        userLabel.setAlignmentX(Component.LEFT_ALIGNMENT);

        usernameField.setMaximumSize(new Dimension(Integer.MAX_VALUE, 36));
        passwordField.setMaximumSize(new Dimension(Integer.MAX_VALUE, 36));

        JLabel passLabel = new JLabel("Password");
        passLabel.setFont(new Font("SansSerif", Font.PLAIN, 12));
        passLabel.setAlignmentX(Component.LEFT_ALIGNMENT);

        JButton loginBtn = new JButton("Login");
        loginBtn.setBackground(primary);
        loginBtn.setForeground(Color.WHITE);
        loginBtn.setFocusPainted(false);
        loginBtn.setAlignmentX(Component.CENTER_ALIGNMENT);
        loginBtn.setMaximumSize(new Dimension(Integer.MAX_VALUE, 40));
        loginBtn.addActionListener(e -> doLogin());

        JButton registerBtn = new JButton("Register / Daftar Akun");
        registerBtn.setEnabled(false);
        registerBtn.setAlignmentX(Component.CENTER_ALIGNMENT);

        card.add(title);
        card.add(Box.createVerticalStrut(6));
        card.add(tagline);
        card.add(Box.createVerticalStrut(24));
        card.add(userLabel);
        card.add(Box.createVerticalStrut(6));
        card.add(usernameField);
        card.add(Box.createVerticalStrut(14));
        card.add(passLabel);
        card.add(Box.createVerticalStrut(6));
        card.add(passwordField);
        card.add(Box.createVerticalStrut(20));
        card.add(loginBtn);
        card.add(Box.createVerticalStrut(10));
        card.add(registerBtn);

        root.add(card);
    }

    private void doLogin() {
        String username = usernameField.getText().trim();
        String password = new String(passwordField.getPassword());

        if (username.isEmpty() || password.isEmpty()) {
            DialogHelper.error(this, "Username dan Password wajib diisi.");
            return;
        }

        UserDao dao = new UserDao();
        User user = dao.login(username, password);
        if (user == null) {
            DialogHelper.error(this, "Username atau Password Salah!");
            return;
        }

        Session.setCurrentUser(user);
        SwingUtilities.invokeLater(() -> {
            MainFrame main = new MainFrame();
            main.setVisible(true);
            this.dispose();
        });
    }
}
