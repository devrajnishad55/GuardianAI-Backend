from datetime import datetime

from sqlalchemy import (
    Column,
    DateTime,
    Float,
    ForeignKey,
    Integer,
    String,
)

from app.database.base import Base


class Intruder(Base):

    __tablename__ = "intruders"

    # =========================================================
    # PRIMARY KEY
    # =========================================================

    id = Column(
        Integer,
        primary_key=True,
        index=True,
    )

    # =========================================================
    # USER
    # =========================================================

    user_id = Column(
        Integer,
        ForeignKey(
            "users.id",
            ondelete="CASCADE",
        ),
        nullable=False,
        index=True,
    )

    # =========================================================
    # IMAGE
    # =========================================================

    filename = Column(
        String(255),
        nullable=False,
    )

    image_path = Column(
        String(500),
        nullable=False,
    )

    # =========================================================
    # LOCATION
    # =========================================================

    latitude = Column(
        Float,
        nullable=True,
    )

    longitude = Column(
        Float,
        nullable=True,
    )

    maps_url = Column(
        String(1000),
        nullable=True,
    )

    # =========================================================
    # DETECTION INFORMATION
    # =========================================================

    message = Column(
        String(255),
        nullable=False,
        default="Unknown Person",
    )

    detected_at = Column(
        DateTime,
        nullable=False,
        default=datetime.utcnow,
        index=True,
    )