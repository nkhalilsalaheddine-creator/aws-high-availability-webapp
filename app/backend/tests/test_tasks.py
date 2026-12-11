
import sys
from pathlib import Path

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import main
from database import Base


@pytest.fixture
def client():
    engine = create_engine(
        "sqlite://",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )

    Base.metadata.create_all(bind=engine)

    TestingSessionLocal = sessionmaker(
        autocommit=False,
        autoflush=False,
        bind=engine,
    )

    def override_get_db():
        db = TestingSessionLocal()
        try:
            yield db
        finally:
            db.close()

    main.app.dependency_overrides[main.get_db] = override_get_db

    with TestClient(main.app) as test_client:
        yield test_client

    main.app.dependency_overrides.clear()
    Base.metadata.drop_all(bind=engine)
    engine.dispose()


def test_health(client):
    response = client.get("/health")
    assert response.status_code == 200


def test_create_and_list_tasks(client):
    response = client.post("/api/tasks", json={"title": "Test task"})
    assert response.status_code == 200
    assert response.json()["title"] == "Test task"

    response = client.get("/api/tasks")
    assert len(response.json()) == 1


def test_empty_title_rejected(client):
    response = client.post("/api/tasks", json={"title": "   "})
    assert response.status_code == 422


def test_update_task(client):
    task = client.post("/api/tasks", json={"title": "Old title"}).json()

    response = client.put(
        f"/api/tasks/{task['id']}",
        json={"title": "New title"},
    )

    assert response.status_code == 200
    assert response.json()["title"] == "New title"


def test_complete_task(client):
    task = client.post("/api/tasks", json={"title": "Test task"}).json()

    response = client.patch(f"/api/tasks/{task['id']}/complete")

    assert response.status_code == 200
    assert response.json()["completed"] is True


def test_delete_task(client):
    task = client.post("/api/tasks", json={"title": "Test task"}).json()

    response = client.delete(f"/api/tasks/{task['id']}")

    assert response.status_code == 200
    assert client.get("/api/tasks").json() == []


def test_nonexistent_task(client):
    response = client.delete("/api/tasks/999")

    assert response.status_code == 404
