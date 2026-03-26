import asyncio
import time
from fastapi import FastAPI, Depends, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session
from typing import List
from datetime import datetime
from database import get_db, init_db
from models import Task, StatusEnum, RecurrenceEnum
from schemas import TaskSchema, TaskResponseSchema

app = FastAPI(title="Task Manager API", version="1.0.0")

# Enable CORS for Flutter app
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.on_event("startup")
async def startup_event():
    init_db()


@app.get("/", tags=["Health"])
async def root():
    return {"message": "Task Manager API is running"}


# ============== Task CRUD Endpoints ==============

@app.post("/api/tasks", response_model=TaskResponseSchema, tags=["Tasks"])
async def create_task(task: TaskSchema, db: Session = Depends(get_db)):
    """Create a new task with 2-second simulated delay"""
    # Simulate 2-second processing delay
    await asyncio.sleep(2)

    # Validate blocked_by_id if provided
    if task.blocked_by_id:
        blocked_task = db.query(Task).filter(Task.id == task.blocked_by_id).first()
        if not blocked_task:
            raise HTTPException(status_code=404, detail="Blocking task not found")

    db_task = Task(
        title=task.title,
        description=task.description,
        due_date=task.due_date,
        status=StatusEnum(task.status),
        blocked_by_id=task.blocked_by_id,
        recurrence=RecurrenceEnum(task.recurrence),
        order=task.order,
    )
    db.add(db_task)
    db.commit()
    db.refresh(db_task)
    return db_task


@app.get("/api/tasks", response_model=List[TaskResponseSchema], tags=["Tasks"])
async def list_tasks(
    search: str = Query(None, min_length=1),
    status: str = Query(None),
    db: Session = Depends(get_db),
):
    """Get all tasks with optional search and status filter"""
    query = db.query(Task)

    if search:
        query = query.filter(Task.title.ilike(f"%{search}%"))

    if status:
        query = query.filter(Task.status == StatusEnum(status))

    tasks = query.order_by(Task.order.asc()).all()
    return tasks


@app.get("/api/tasks/{task_id}", response_model=TaskResponseSchema, tags=["Tasks"])
async def get_task(task_id: int, db: Session = Depends(get_db)):
    """Get a single task by ID"""
    task = db.query(Task).filter(Task.id == task_id).first()
    if not task:
        raise HTTPException(status_code=404, detail="Task not found")
    return task


@app.put("/api/tasks/{task_id}", response_model=TaskResponseSchema, tags=["Tasks"])
async def update_task(
    task_id: int, task_update: TaskSchema, db: Session = Depends(get_db)
):
    """Update a task with 2-second simulated delay"""
    # Simulate 2-second processing delay
    await asyncio.sleep(2)

    db_task = db.query(Task).filter(Task.id == task_id).first()
    if not db_task:
        raise HTTPException(status_code=404, detail="Task not found")

    # Validate blocked_by_id if provided
    if task_update.blocked_by_id:
        blocked_task = db.query(Task).filter(Task.id == task_update.blocked_by_id).first()
        if not blocked_task:
            raise HTTPException(status_code=404, detail="Blocking task not found")

    db_task.title = task_update.title
    db_task.description = task_update.description
    db_task.due_date = task_update.due_date
    db_task.status = StatusEnum(task_update.status)
    db_task.blocked_by_id = task_update.blocked_by_id
    db_task.recurrence = RecurrenceEnum(task_update.recurrence)
    db_task.order = task_update.order
    db_task.updated_at = datetime.utcnow()

    db.commit()
    db.refresh(db_task)
    return db_task


@app.delete("/api/tasks/{task_id}", tags=["Tasks"])
async def delete_task(task_id: int, db: Session = Depends(get_db)):
    """Delete a task"""
    db_task = db.query(Task).filter(Task.id == task_id).first()
    if not db_task:
        raise HTTPException(status_code=404, detail="Task not found")

    db.delete(db_task)
    db.commit()
    return {"message": "Task deleted successfully"}


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
