package com.example.mywebapp.dao;

import com.example.mywebapp.model.Task;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class TaskDAO {
    // Load SQLite JDBC driver at class initialization
    static {
        try {
            Class.forName("org.sqlite.JDBC");
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError("SQLite JDBC driver not found: " + e.getMessage());
        }
    }

    private final String jdbcUrl;

    public TaskDAO(String jdbcUrl) throws SQLException {
        this.jdbcUrl = jdbcUrl;
        createTableIfNotExists();
    }

    private Connection getConnection() throws SQLException {
        return DriverManager.getConnection(jdbcUrl);
    }

    private void createTableIfNotExists() throws SQLException {
        String sql = "CREATE TABLE IF NOT EXISTS tasks (" +
                "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
                "title TEXT NOT NULL, " +
                "completed INTEGER NOT NULL" +
                ")";
        try (Connection c = getConnection(); Statement s = c.createStatement()) {
            s.execute(sql);
        }
    }

    public List<Task> findAll() throws SQLException {
        List<Task> list = new ArrayList<>();
        String sql = "SELECT id, title, completed FROM tasks ORDER BY id";
        try (Connection c = getConnection(); PreparedStatement ps = c.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Task t = new Task(rs.getInt("id"), rs.getString("title"), rs.getInt("completed") != 0);
                list.add(t);
            }
        }
        return list;
    }

    public Optional<Task> findById(int id) throws SQLException {
        String sql = "SELECT id, title, completed FROM tasks WHERE id = ?";
        try (Connection c = getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return Optional.of(new Task(rs.getInt("id"), rs.getString("title"), rs.getInt("completed") != 0));
                }
            }
        }
        return Optional.empty();
    }

    public Task create(Task task) throws SQLException {
        String sql = "INSERT INTO tasks(title, completed) VALUES(?, ?)";
        try (Connection c = getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, task.getTitle());
            ps.setInt(2, task.isCompleted() ? 1 : 0);
            ps.executeUpdate();
            try (Statement s = c.createStatement(); ResultSet rs = s.executeQuery("SELECT last_insert_rowid()")) {
                if (rs.next()) {
                    int id = rs.getInt(1);
                    task.setId(id);
                    return task;
                } else {
                    throw new SQLException("Failed to retrieve inserted id");
                }
            }
        }
    }

    public boolean update(Task task) throws SQLException {
        String sql = "UPDATE tasks SET title = ?, completed = ? WHERE id = ?";
        try (Connection c = getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, task.getTitle());
            ps.setInt(2, task.isCompleted() ? 1 : 0);
            ps.setInt(3, task.getId());
            int updated = ps.executeUpdate();
            return updated > 0;
        }
    }

    public boolean delete(int id) throws SQLException {
        String sql = "DELETE FROM tasks WHERE id = ?";
        try (Connection c = getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, id);
            int updated = ps.executeUpdate();
            return updated > 0;
        }
    }
}
