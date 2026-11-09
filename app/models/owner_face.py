from datetime import datetime

from sqlalchemy import Column, DateTime, ForeignKey, Integer, String
from sqlalchemy.orm import relationship

from app.database.base import Base


class OwnerFace(Base):
    __tablename__ = "owner_faces"

    id = Column(Integer, primary_key=True, index=True)

    user_id = Column(
        Integer,
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
    )

    image_path = Column(String, nullable=False)

    created_at = Column(
        DateTime,
        default=datetime.utcnow,
    )

    user = relationship("User")