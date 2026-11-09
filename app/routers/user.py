from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.dependencies.database import get_db

from app.services.user_service import get_current_user

router = APIRouter(
    prefix="/users",
    tags=["Users"],
)


@router.get("/me/{user_id}")
def me(
    user_id: int,
    db: Session = Depends(get_db),
):

    user = get_current_user(
        db,
        user_id,
    )

    if not user:

        raise HTTPException(
            status_code=404,
            detail="User not found",
        )

    return user