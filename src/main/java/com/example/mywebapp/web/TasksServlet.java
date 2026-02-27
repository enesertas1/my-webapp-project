package com.example.mywebapp.web;

import com.example.mywebapp.dao.TaskDAO;
import com.example.mywebapp.model.Task;
import com.google.gson.Gson;
import com.google.gson.JsonSyntaxException;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;
import java.util.List;
import java.util.Optional;

public class TasksServlet extends HttpServlet {
    private TaskDAO dao;
    private Gson gson;

    @Override
    public void init() throws ServletException {
        super.init();
        String dbPath = getServletContext().getRealPath("/WEB-INF/todo.db");
        String jdbcUrl = "jdbc:sqlite:" + dbPath;
        try {
            dao = new TaskDAO(jdbcUrl);
        } catch (SQLException e) {
            throw new ServletException("Unable to initialize TaskDAO", e);
        }
        gson = new Gson();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.setContentType("application/json;charset=UTF-8");
        String path = req.getPathInfo();
        try (PrintWriter out = resp.getWriter()) {
            if (path == null || "/".equals(path)) {
                List<Task> tasks = dao.findAll();
                out.print(gson.toJson(tasks));
                return;
            }
            Integer id = parseId(path);
            if (id == null) {
                resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.print(errorJson("Invalid id"));
                return;
            }
            Optional<Task> t = dao.findById(id);
            if (t.isPresent()) {
                out.print(gson.toJson(t.get()));
            } else {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                out.print(errorJson("Not found"));
            }
        } catch (SQLException e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.getWriter().print(errorJson("Database error"));
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.setContentType("application/json;charset=UTF-8");
        String path = req.getPathInfo();
        Integer id = parseId(path);

        // If there's an ID in the path, it's an UPDATE; otherwise it's CREATE
        if (id != null && id > 0) {
            updateTask(id, req, resp);
        } else {
            createTask(req, resp);
        }
    }

    private void createTask(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        try (BufferedReader reader = req.getReader(); PrintWriter out = resp.getWriter()) {
            Task incoming = gson.fromJson(reader, Task.class);
            if (incoming == null || incoming.getTitle() == null || incoming.getTitle().trim().isEmpty()) {
                resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.print(errorJson("Title is required"));
                return;
            }
            try {
                Task created = dao.create(new Task(incoming.getTitle(), incoming.isCompleted()));
                resp.setStatus(HttpServletResponse.SC_CREATED);
                out.print(gson.toJson(created));
            } catch (SQLException e) {
                resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                out.print(errorJson("Database error"));
            }
        } catch (JsonSyntaxException e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().print(errorJson("Invalid JSON"));
        }
    }

    private void updateTask(Integer id, HttpServletRequest req, HttpServletResponse resp) throws IOException {
        try (BufferedReader reader = req.getReader(); PrintWriter out = resp.getWriter()) {
            Task incoming = gson.fromJson(reader, Task.class);
            if (incoming == null || incoming.getTitle() == null || incoming.getTitle().trim().isEmpty()) {
                resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.print(errorJson("Title is required"));
                return;
            }
            try {
                Optional<Task> existing = dao.findById(id);
                if (existing.isPresent()) {
                    Task updated = new Task(id, incoming.getTitle(), incoming.isCompleted());
                    boolean success = dao.update(updated);
                    if (success) {
                        resp.setStatus(HttpServletResponse.SC_OK);
                        out.print(gson.toJson(updated));
                    } else {
                        resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                        out.print(errorJson("Failed to update task"));
                    }
                } else {
                    resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                    out.print(errorJson("Task not found"));
                }
            } catch (SQLException e) {
                resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                out.print(errorJson("Database error"));
            }
        } catch (JsonSyntaxException e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().print(errorJson("Invalid JSON"));
        }
    }

    @Override
    protected void doDelete(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getPathInfo();
        Integer id = parseId(path);
        System.out.println("TasksServlet.doDelete called; pathInfo=" + path + ", parsed id=" + id);
        if (id == null) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().print(errorJson("Invalid id"));
            return;
        }
        try {
            boolean deleted = dao.delete(id.intValue());
            System.out.println("Task deletion result for id=" + id + " -> " + deleted);
            if (deleted) {
                // returning 204 No Content so client knows deletion succeeded
                resp.setStatus(HttpServletResponse.SC_NO_CONTENT);
            } else {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                resp.getWriter().print(errorJson("Not found"));
            }
        } catch (SQLException e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.getWriter().print(errorJson("Database error"));
        }
    }

    private Integer parseId(String path) {
        if (path == null) return null;
        String p = path.startsWith("/") ? path.substring(1) : path;
        if (p.isEmpty()) return null;
        try {
            return Integer.parseInt(p);
        } catch (NumberFormatException ex) {
            return null;
        }
    }

    private String errorJson(String message) {
        return "{\"error\":\"" + message + "\"}";
    }
}
