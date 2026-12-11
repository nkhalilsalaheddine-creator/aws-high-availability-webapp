import { useEffect, useState } from "react";
import "./App.css";

const API_URL = import.meta.env.VITE_API_URL;

function App() {
  const [tasks, setTasks] = useState([]);
  const [title, setTitle] = useState("");
  const [error, setError] = useState("");
  const [editingTask, setEditingTask] = useState(null);
  const [editTitle, setEditTitle] = useState("");


  async function fetchTasks() {
    try {
      setError("");

      const response = await fetch(`${API_URL}/tasks`);

      if (!response.ok) {
        throw new Error("Failed to load tasks");
      }

      const data = await response.json();
      setTasks(data);
    } catch (err) {
      setError(err.message);
    }
  }

  async function createTask(e) {
    e.preventDefault();

    if (!title.trim()) return;

    try {
      setError("");

      const response = await fetch(`${API_URL}/tasks`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ title }),
      });

      if (!response.ok) {
        throw new Error("Failed to create task");
      }

      setTitle("");
      await fetchTasks();
    } catch (err) {
      setError(err.message);
    }
  }

  async function completeTask(taskId) {
    try {
      setError("");

      const response = await fetch(
        `${API_URL}/tasks/${taskId}/complete`,
        { method: "PATCH" }
      );

      if (!response.ok) {
        throw new Error("Failed to complete task");
      }

      await fetchTasks();
    } catch (err) {
      setError(err.message);
    }
  }

  async function deleteTask(taskId) {
    try {
      setError("");

      const response = await fetch(`${API_URL}/tasks/${taskId}`, {
        method: "DELETE",
      });

      if (!response.ok) {
        throw new Error("Failed to delete task");
      }

      await fetchTasks();
    } catch (err) {
      setError(err.message);
    }
  }
  async function updateTask(taskId) {
    try {
      setError("");

      const response = await fetch(`${API_URL}/tasks/${taskId}`, {
        method: "PUT",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ title: editTitle }),
      });

      if (!response.ok) {
        throw new Error("Failed to update task");
      }

      setEditingTask(null);
      setEditTitle("");
      await fetchTasks();
    } catch (err) {
      setError(err.message);
    }
  }

  useEffect(() => {
    let ignore = false;

    async function loadTasks() {
      try {
        const response = await fetch(`${API_URL}/tasks`);

        if (!response.ok) {
          throw new Error("Failed to load tasks");
        }

        const data = await response.json();

        if (!ignore) {
          setTasks(data);
        }
      } catch (err) {
        if (!ignore) {
          setError(err.message);
        }
      }
    }

    loadTasks();

    return () => {
      ignore = true;
    };
  }, []);

  return (
    <main>
      <h1>HA Web Application</h1>
      
      {error && <p style={{ color: "red" }}>{error}</p>}
      
      <form onSubmit={createTask}>
        <input
          value={title}
          onChange={(e) => setTitle(e.target.value)}
          placeholder="Enter a task"
        />
        <button type="submit">Add Task</button>
      </form>

      <ul>
        {tasks.map((task) => (
          <li key={task.id}>
            {editingTask === task.id ? (
              <form
                onSubmit={(e) => {
                  e.preventDefault();
                  updateTask(task.id);
                }}
              >
                <input
                  value={editTitle}
                  onChange={(e) => setEditTitle(e.target.value)}
                />
                <button type="submit">Save</button>
                <button type="button" onClick={() => setEditingTask(null)}>
                  Cancel
                </button>
              </form>
            ) : (
              <>
                <span
                  style={{
                    textDecoration: task.completed ? "line-through" : "none",
                  }}
                >
                  {task.title}
                </span>

                <button
                  onClick={() => {
                    setEditingTask(task.id);
                    setEditTitle(task.title);
                  }}
                >
                  Edit
                </button>

                {!task.completed && (
                  <button onClick={() => completeTask(task.id)}>Complete</button>
                )}

                <button onClick={() => deleteTask(task.id)}>Delete</button>
              </>
            )}
          </li>
        ))}
      </ul>
    </main>
  );
}

export default App;