<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>To Do List Application</title>
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        body {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 40px 20px;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        .container-main {
            max-width: 600px;
            margin: 0 auto;
        }

        .card {
            border: none;
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.3);
        }

        .card-header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-radius: 15px 15px 0 0;
            padding: 25px;
        }

        .card-header h1 {
            margin: 0;
            font-size: 28px;
            font-weight: 600;
        }

        .card-body {
            padding: 25px;
        }

        .input-group {
            margin-bottom: 25px;
            gap: 10px;
        }

        .input-group input {
            border-radius: 10px;
            border: 2px solid #e0e0e0;
            padding: 12px 15px;
            font-size: 16px;
            transition: border-color 0.3s;
        }

        .input-group input:focus {
            border-color: #667eea;
            box-shadow: 0 0 0 0.2rem rgba(102, 126, 234, 0.25);
        }

        .btn-add {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border: none;
            border-radius: 10px;
            padding: 12px 25px;
            font-weight: 600;
            transition: transform 0.2s;
        }

        .btn-add:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(102, 126, 234, 0.4);
        }

        .task-list {
            list-style: none;
            padding: 0;
            margin: 0;
        }

        .task-item {
            background: #f8f9fa;
            border-radius: 10px;
            padding: 15px;
            margin-bottom: 12px;
            display: flex;
            align-items: center;
            gap: 12px;
            transition: all 0.3s;
            border-left: 4px solid #667eea;
        }

        .task-item:hover {
            background: #e8eaf6;
            box-shadow: 0 3px 10px rgba(102, 126, 234, 0.2);
        }

        .task-item.completed {
            opacity: 0.7;
        }

        .task-item.completed .task-text {
            text-decoration: line-through;
            color: #999;
        }

        .task-checkbox {
            width: 22px;
            height: 22px;
            cursor: pointer;
            border-radius: 5px;
            accent-color: #667eea;
        }

        .task-text {
            flex: 1;
            font-size: 16px;
            color: #333;
            word-break: break-word;
            margin: 0;
            cursor: pointer;
            padding: 5px;
            border-radius: 5px;
        }

        .task-text:hover {
            background: rgba(102, 126, 234, 0.1);
        }

        .task-text.editing {
            background: white;
            border: 2px solid #667eea;
            padding: 8px;
        }

        .task-input {
            flex: 1;
            border: 2px solid #667eea;
            border-radius: 5px;
            padding: 8px;
            font-size: 16px;
        }

        .task-actions {
            display: flex;
            gap: 8px;
        }

        .btn-icon {
            border: none;
            background: none;
            color: #667eea;
            font-size: 18px;
            cursor: pointer;
            padding: 5px;
            border-radius: 5px;
            transition: all 0.3s;
        }

        .btn-icon:hover {
            background: rgba(102, 126, 234, 0.1);
            transform: scale(1.2);
        }

        .btn-icon.delete:hover {
            color: #dc3545;
        }

        .btn-icon.save:hover {
            color: #28a745;
        }

        .empty-state {
            text-align: center;
            padding: 40px 20px;
            color: #999;
        }

        .empty-state i {
            font-size: 48px;
            margin-bottom: 15px;
            display: block;
        }

        .loading {
            text-align: center;
            padding: 20px;
        }

        .spinner-border {
            color: #667eea;
        }

        .alert {
            border-radius: 10px;
            border: none;
            margin-bottom: 20px;
        }
    </style>
</head>
<body>
<div class="container-main">
    <div class="card">
        <div class="card-header">
            <h1><i class="bi bi-check2-square"></i> To Do List</h1>
        </div>
        <div class="card-body">
            <!-- Alert Messages -->
            <div id="alertContainer"></div>

            <!-- Add Task Input -->
            <div class="input-group">
                <input type="text" id="taskInput" class="form-control" placeholder="Add a new task..."
                       autocomplete="off">
                <button class="btn btn-primary btn-add" onclick="addTask()">
                    <i class="bi bi-plus-lg"></i> Add
                </button>
            </div>

            <!-- Tasks List -->
            <div id="loadingContainer" class="loading" style="display:none;">
                <div class="spinner-border" role="status">
                    <span class="visually-hidden">Loading...</span>
                </div>
            </div>

            <ul id="taskList" class="task-list"></ul>

            <!-- Empty State -->
            <div id="emptyState" class="empty-state">
                <i class="bi bi-inbox"></i>
                <p>No tasks yet. Add one to get started!</p>
            </div>
        </div>
    </div>
</div>

<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

<script>
    // use dynamic context path so it works no matter what the war is named or where
    // the application is deployed
    const API_BASE = '<%= request.getContextPath() %>/api/tasks';
    let tasks = [];
    let editingId = null;

    // Initialize
    document.addEventListener('DOMContentLoaded', () => {
        loadTasks();
        document.getElementById('taskInput').addEventListener('keypress', (e) => {
            if (e.key === 'Enter') addTask();
        });
    });

    // Load tasks from backend
    async function loadTasks() {
        showLoading(true);
        try {
            const response = await fetch(API_BASE);
            if (response.ok) {
                tasks = await response.json();
                renderTasks();
            } else {
                showAlert('Failed to load tasks', 'danger');
            }
        } catch (error) {
            console.error('Error loading tasks:', error);
            showAlert('Error loading tasks', 'danger');
        } finally {
            showLoading(false);
        }
    }

    // Render tasks
    function renderTasks() {
        const taskList = document.getElementById('taskList');
        const emptyState = document.getElementById('emptyState');
        const taskInput = document.getElementById('taskInput');

        taskList.innerHTML = '';

        if (tasks.length === 0) {
            emptyState.style.display = 'block';
        } else {
            emptyState.style.display = 'none';
            tasks.forEach(task => {
                const li = document.createElement('li');
                li.className = 'task-item' + (task.completed ? ' completed' : '');
                li.id = 'task-' + task.id;

                const checkbox = document.createElement('input');
                checkbox.type = 'checkbox';
                checkbox.className = 'task-checkbox';
                checkbox.checked = task.completed;
                checkbox.onchange = () => toggleTask(task.id, checkbox.checked);

                const taskText = document.createElement('p');
                taskText.className = 'task-text';
                taskText.textContent = task.title;
                taskText.ondblclick = () => startEditing(task.id, task.title);

                const actionsDiv = document.createElement('div');
                actionsDiv.className = 'task-actions';

                const editBtn = document.createElement('button');
                editBtn.className = 'btn-icon edit';
                editBtn.innerHTML = '<i class="bi bi-pencil"></i>';
                editBtn.onclick = () => startEditing(task.id, task.title);
                editBtn.title = 'Edit task';

                const deleteBtn = document.createElement('button');
                deleteBtn.className = 'btn-icon delete';
                deleteBtn.innerHTML = '<i class="bi bi-trash"></i>';
                deleteBtn.onclick = () => deleteTask(task.id);
                deleteBtn.title = 'Delete task';

                actionsDiv.appendChild(editBtn);
                actionsDiv.appendChild(deleteBtn);

                li.appendChild(checkbox);
                li.appendChild(taskText);
                li.appendChild(actionsDiv);

                taskList.appendChild(li);
            });
        }

        taskInput.value = '';
    }

    // Add task
    async function addTask() {
        const input = document.getElementById('taskInput');
        const title = input.value.trim();

        if (!title) {
            showAlert('Task title cannot be empty', 'warning');
            return;
        }

        try {
            const response = await fetch(API_BASE, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ title, completed: false })
            });

            if (response.ok) {
                const newTask = await response.json();
                tasks.push(newTask);
                renderTasks();
                showAlert('Task added successfully!', 'success');
            } else {
                showAlert('Failed to add task', 'danger');
            }
        } catch (error) {
            console.error('Error adding task:', error);
            showAlert('Error adding task', 'danger');
        }
    }

    // Toggle task completion
    async function toggleTask(id, completed) {
        const task = tasks.find(t => t.id === id);
        if (!task) return;

        try {
            const response = await fetch(`${API_BASE}/${id}`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ title: task.title, completed })
            });

            if (response.ok) {
                task.completed = completed;
                renderTasks();
            } else {
                showAlert('Failed to update task', 'danger');
            }
        } catch (error) {
            console.error('Error updating task:', error);
            showAlert('Error updating task', 'danger');
        }
    }

    // Start editing
    function startEditing(id, currentTitle) {
        if (editingId === id) return;

        editingId = id;
        const li = document.getElementById('task-' + id);
        const taskText = li.querySelector('.task-text');

        taskText.classList.add('editing');
        const input = document.createElement('input');
        input.type = 'text';
        input.className = 'task-input';
        input.value = currentTitle;
        input.id = 'edit-input-' + id;

        li.replaceChild(input, taskText);
        input.focus();
        input.select();

        input.addEventListener('blur', () => saveEdit(id, input.value));
        input.addEventListener('keypress', (e) => {
            if (e.key === 'Enter') saveEdit(id, input.value);
            if (e.key === 'Escape') cancelEdit(id, currentTitle);
        });
    }

    // Save edit
    async function saveEdit(id, newTitle) {
        const task = tasks.find(t => t.id === id);
        if (!task) return;

        newTitle = newTitle.trim();
        if (!newTitle) {
            showAlert('Task title cannot be empty', 'warning');
            cancelEdit(id, task.title);
            return;
        }

        try {
            const response = await fetch(`${API_BASE}/${id}`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ title: newTitle, completed: task.completed })
            });

            if (response.ok) {
                task.title = newTitle;
                editingId = null;
                renderTasks();
                showAlert('Task updated!', 'success');
            } else {
                showAlert('Failed to update task', 'danger');
                cancelEdit(id, task.title);
            }
        } catch (error) {
            console.error('Error updating task:', error);
            showAlert('Error updating task', 'danger');
            cancelEdit(id, task.title);
        }
    }

    // Cancel edit
    function cancelEdit(id, originalTitle) {
        editingId = null;
        const li = document.getElementById('task-' + id);
        const input = li.querySelector('.task-input');

        const taskText = document.createElement('p');
        taskText.className = 'task-text';
        taskText.textContent = originalTitle;
        taskText.ondblclick = () => startEditing(id, originalTitle);

        li.replaceChild(taskText, input);
    }

    // Delete task
    async function deleteTask(id) {
        console.log('Attempting to delete task', id);
        if (!confirm('Are you sure you want to delete this task?')) return;

        try {
            const response = await fetch(`${API_BASE}/${id}`, {
                method: 'DELETE'
            });
            console.log('Delete response status', response.status, response.statusText);
            if (!response.ok) {
                const body = await response.text();
                console.log('Delete response body', body);
            }
            if (response.ok) {
                tasks = tasks.filter(t => t.id !== id);
                renderTasks();
                showAlert('Task deleted!', 'success');
            } else {
                showAlert('Failed to delete task', 'danger');
            }
        } catch (error) {
            console.error('Error deleting task:', error);
            showAlert('Error deleting task', 'danger');
        }
    }

    // Show alert
    function showAlert(message, type) {
        const alertContainer = document.getElementById('alertContainer');
        const alert = document.createElement('div');
        alert.className = `alert alert-${type} alert-dismissible fade show`;
        alert.role = 'alert';
        alert.innerHTML = `
            ${message}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        `;
        alertContainer.appendChild(alert);

        setTimeout(() => alert.remove(), 4000);
    }

    // Show loading
    function showLoading(show) {
        document.getElementById('loadingContainer').style.display = show ? 'block' : 'none';
    }
</script>

</body>
</html>
