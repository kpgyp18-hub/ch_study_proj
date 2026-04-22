from sqlalchemy import Column, DateTime, ForeignKey, Integer, String, func

from app.db.database import Base


class Progress(Base):
    __tablename__ = 'progress'

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(String, ForeignKey('users.id'), index=True, nullable=False)
    lesson_id = Column(String, index=True, nullable=False)
    score = Column(Integer, nullable=False)
    updated_at = Column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())
