from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.dependencies.database import get_db

from app.schemas.user_schema import (
    RegisterRequest,
    RegisterResponse,
    LoginRequest,
    TokenResponse,
)

from app.services.auth_service import (
    register_user,
    login_user,
    forgot_password,
    reset_password,
)

from pydantic import BaseModel, EmailStr, Field


router = APIRouter(
    prefix="/auth",
    tags=["Authentication"],
)


# =========================
# Forgot Password Schemas
# =========================

class ForgotPasswordRequest(BaseModel):
    email: EmailStr


class ForgotPasswordResponse(BaseModel):
    message: str


class ResetPasswordRequest(BaseModel):
    token: str
    new_password: str = Field(
        min_length=6,
        max_length=100,
    )


class ResetPasswordResponse(BaseModel):
    message: str


# =========================
# Register
# =========================

@router.post(
    "/register",
    response_model=RegisterResponse,
)
def register(
    request: RegisterRequest,
    db: Session = Depends(get_db),
):

    try:

        return register_user(
            db,
            request,
        )

    except Exception as e:

        raise HTTPException(
            status_code=400,
            detail=str(e),
        )


# =========================
# Login
# =========================

@router.post(
    "/login",
    response_model=TokenResponse,
)
def login(
    request: LoginRequest,
    db: Session = Depends(get_db),
):

    try:

        return login_user(
            db,
            request,
        )

    except Exception as e:

        raise HTTPException(
            status_code=400,
            detail=str(e),
        )


# =========================
# Forgot Password
# =========================

@router.post(
    "/forgot-password",
    response_model=ForgotPasswordResponse,
)
def forgot_password_route(
    request: ForgotPasswordRequest,
    db: Session = Depends(get_db),
):

    try:

        return forgot_password(
            db,
            request.email,
        )

    except Exception as e:

        raise HTTPException(
            status_code=400,
            detail=str(e),
        )


# =========================
# Reset Password
# =========================

@router.post(
    "/reset-password",
    response_model=ResetPasswordResponse,
)
def reset_password_route(
    request: ResetPasswordRequest,
    db: Session = Depends(get_db),
):

    try:

        return reset_password(
            db,
            request.token,
            request.new_password,
        )

    except Exception as e:

        raise HTTPException(
            status_code=400,
            detail=str(e),
        )