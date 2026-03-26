from pydantic import BaseModel
from datetime import datetime
from typing import Optional


class TaskSchema(BaseModel):
    title: str
    description: str = ""
    due_date: datetime
    status: str = "To-Do"
    blocked_by_id: Optional[int] = None
    recurrence: str = "None"
    order: int = 0

    class Config:
        from_attributes = True


class TaskResponseSchema(TaskSchema):
    id: int
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True
