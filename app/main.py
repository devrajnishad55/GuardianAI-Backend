from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles

from app.database.connection import engine
from app.database.base import Base

from app.models import user
from app.models import *

from app.routers.auth import router as auth_router
from app.routers.face import router as face_router
from app.routers.user import router as user_router
from app.routers.intruder import router as intruder_router


# =========================================================
# CREATE DATABASE TABLES
# =========================================================

Base.metadata.create_all(
    bind=engine
)


# =========================================================
# FASTAPI APP
# =========================================================

app = FastAPI(
    title="Guardian AI API",
    version="1.0.0",
)


# =========================================================
# CORS
# =========================================================

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# =========================================================
# STATIC FILES
# =========================================================

app.mount(
    "/uploads",
    StaticFiles(
        directory="app/uploads"
    ),
    name="uploads",
)


# =========================================================
# INCLUDE ROUTERS
# =========================================================

app.include_router(
    auth_router
)

app.include_router(
    face_router
)

app.include_router(
    user_router
)

app.include_router(
    intruder_router
)


# =========================================================
# HOME
# =========================================================

@app.get("/")
def home():

    return {
        "message":
            "Guardian AI Backend Running"
    }