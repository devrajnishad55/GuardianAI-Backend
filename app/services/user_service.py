from sqlalchemy.orm import Session

from app.models.user import User


def get_current_user(db: Session, user_id: int):

    user = db.query(User).filter(
        User.id == user_id
    ).first()

    if not user:
        return None

    return {
        "id": user.id,
        "full_name": user.full_name,
        "email": user.email,
        "face_registered": user.face_registered,
    }