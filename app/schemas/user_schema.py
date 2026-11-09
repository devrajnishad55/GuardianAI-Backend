from pydantic import BaseModel, EmailStr, Field


# =========================
# Register
# =========================

class RegisterRequest(BaseModel):
    full_name: str = Field(
        min_length=3,
        max_length=150
    )

    email: EmailStr

    password: str = Field(
        min_length=6
    )


class RegisterResponse(BaseModel):
    id: int
    full_name: str
    email: EmailStr
    face_registered: bool

    class Config:
        from_attributes = True


# =========================
# Login
# =========================

class LoginRequest(BaseModel):
    email: EmailStr
    password: str


class TokenResponse(BaseModel):
    access_token: str
    token_type: str


# =========================
# Forgot Password
# =========================

class ForgotPasswordRequest(BaseModel):
    email: EmailStr


class ForgotPasswordResponse(BaseModel):
    message: str


# =========================
# Reset Password
# =========================

class ResetPasswordRequest(BaseModel):
    token: str

    new_password: str = Field(
        min_length=6,
        max_length=100
    )


class ResetPasswordResponse(BaseModel):
    message: str