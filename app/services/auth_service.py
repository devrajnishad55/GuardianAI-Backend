from datetime import datetime, timedelta, UTC

from sqlalchemy.orm import Session

from app.models.user import User

from app.schemas.user_schema import RegisterRequest

from app.core.security import (
    hash_password,
    verify_password,
)

from app.core.jwt import (
    create_access_token,
    create_password_reset_token,
    verify_password_reset_token,
)

from app.services.email_service import (
    send_password_reset_email,
)


# =========================
# Register User
# =========================

def register_user(
    db: Session,
    data: RegisterRequest,
):

    user = db.query(User).filter(
        User.email == data.email
    ).first()

    if user:
        raise Exception("Email already exists")

    new_user = User(
        full_name=data.full_name,
        email=data.email,
        password_hash=hash_password(data.password),
    )

    db.add(new_user)
    db.commit()
    db.refresh(new_user)

    return new_user


# =========================
# Login User
# =========================

def login_user(
    db: Session,
    data,
):

    user = db.query(User).filter(
        User.email == data.email
    ).first()

    if not user:
        raise Exception(
            "Invalid email or password"
        )

    if not verify_password(
        data.password,
        user.password_hash,
    ):
        raise Exception(
            "Invalid email or password"
        )

    token = create_access_token(
        {
            "user_id": user.id,
            "email": user.email,
        }
    )

    return {
        "access_token": token,
        "token_type": "bearer",
    }


# =========================
# Forgot Password
# =========================

def forgot_password(
    db: Session,
    email: str,
):

    user = db.query(User).filter(
        User.email == email
    ).first()

    # Don't reveal whether email exists
    if not user:
        return {
            "message": (
                "If this email is registered, "
                "a password reset link has been sent."
            )
        }

    # Create reset token
    reset_token = create_password_reset_token(
        user.id
    )

    # Save token in database
    user.reset_token = reset_token

    user.reset_token_expires = (
        datetime.now(UTC)
        + timedelta(minutes=15)
    )

    db.commit()

    # Send email
    send_password_reset_email(
        user.email,
        reset_token,
    )

    return {
        "message": (
            "If this email is registered, "
            "a password reset link has been sent."
        )
    }


# =========================
# Reset Password
# =========================

def reset_password(
    db: Session,
    token: str,
    new_password: str,
):

    # Verify JWT reset token
    payload = verify_password_reset_token(
        token
    )

    if not payload:
        raise Exception(
            "Invalid or expired reset token"
        )

    user_id = payload.get("user_id")

    if not user_id:
        raise Exception(
            "Invalid reset token"
        )

    # Find user
    user = db.query(User).filter(
        User.id == user_id
    ).first()

    if not user:
        raise Exception(
            "User not found"
        )

    # Check database token
    if user.reset_token != token:
        raise Exception(
            "Invalid or expired reset token"
        )

    # Check expiration
    if not user.reset_token_expires:
        raise Exception(
            "Invalid or expired reset token"
        )

    expires = user.reset_token_expires

    # Handle timezone
    if expires.tzinfo is None:
        expires = expires.replace(
            tzinfo=UTC
        )

    if datetime.now(UTC) > expires:
        raise Exception(
            "Reset token has expired"
        )

    # Update password
    user.password_hash = hash_password(
        new_password
    )

    # Invalidate reset token
    user.reset_token = None
    user.reset_token_expires = None

    db.commit()

    return {
        "message": "Password reset successfully"
    }