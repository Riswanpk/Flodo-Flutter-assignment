from sqlalchemy import Column, Integer, String, DateTime, ForeignKey, Enum as SQLEnum
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import relationship
from datetime import datetime
import enum

Base = declarative_base()


class StatusEnum(str, enum.Enum):
    TO_DO = "To-Do"
    IN_PROGRESS = "In Progress"
    DONE = "Done"


class RecurrenceEnum(str, enum.Enum):
    NONE = "None"
    DAILY = "Daily"
    WEEKLY = "Weekly"


class Task(Base):
    __tablename__ = "tasks"

    id = Column(Integer, primary_key=True, index=True)
    title = Column(String(255), nullable=False, index=True)
    description = Column(String(2000), default="")
    due_date = Column(DateTime, nullable=False)
    status = Column(SQLEnum(StatusEnum), default=StatusEnum.TO_DO)
    blocked_by_id = Column(Integer, ForeignKey("tasks.id"), nullable=True)
    recurrence = Column(SQLEnum(RecurrenceEnum), default=RecurrenceEnum.NONE)
    order = Column(Integer, default=0)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    # Self-referential relationship for blocked_by
    blocked_by = relationship("Task", remote_side=[id], foreign_keys=[blocked_by_id])

    def to_dict(self):
        return {
            "id": self.id,
            "title": self.title,
            "description": self.description,
            "due_date": self.due_date.isoformat(),
            "status": self.status.value,
            "blocked_by_id": self.blocked_by_id,
            "recurrence": self.recurrence.value,
            "order": self.order,
            "created_at": self.created_at.isoformat(),
            "updated_at": self.updated_at.isoformat(),
        }
