import os
import uuid
import shutil

from fastapi import (
    APIRouter,
    Depends,
    File,
    HTTPException,
    UploadFile,
)

from sqlalchemy.orm import Session

from app.dependencies.database import get_db
from app.schemas.face_schema import FaceRegisterResponse
from app.services.face_service import save_face_image
from app.ai.trainer import FaceTrainer
from app.ai.recognizer import FaceRecognizer

from app.models.user import User


router = APIRouter(
    prefix="/face",
    tags=["Face Registration"],
)


# =========================================================
# FACE IMAGE REGISTRATION
# =========================================================

@router.post(
    "/register/{user_id}",
    response_model=FaceRegisterResponse,
)
async def register_face(
    user_id: int,
    image: UploadFile = File(...),
    db: Session = Depends(get_db),
):

    try:

        # -------------------------------------------------
        # Check user exists
        # -------------------------------------------------

        user = (
            db.query(User)
            .filter(
                User.id == user_id
            )
            .first()
        )

        if not user:

            raise HTTPException(
                status_code=404,
                detail=(
                    f"User {user_id} not found"
                ),
            )

        print("========================================")
        print("FACE REGISTRATION REQUEST")
        print("User ID      :", user_id)
        print("Image Name   :", image.filename)
        print("Content Type :", image.content_type)
        print("========================================")

        # -------------------------------------------------
        # Save face image
        # -------------------------------------------------

        result = await save_face_image(
            user_id,
            image,
        )

        print("========================================")
        print("FACE IMAGE SAVED")
        print("Result       :", result)
        print("========================================")

        return {

            "message":
                "Face Uploaded Successfully",

            "image_count":
                result["image_count"],

            "completed":
                result["completed"],
        }

    except HTTPException:

        raise

    except Exception as e:

        print("========================================")
        print("FACE REGISTER ERROR")
        print("Error Type :", type(e).__name__)
        print("Error      :", str(e))
        print("========================================")

        raise HTTPException(
            status_code=400,
            detail=str(e),
        )


# =========================================================
# TRAIN FACE EMBEDDING
# =========================================================

@router.post(
    "/train/{user_id}",
)
def train_face(
    user_id: int,
    db: Session = Depends(get_db),
):

    try:

        # -------------------------------------------------
        # Check user exists
        # -------------------------------------------------

        user = (
            db.query(User)
            .filter(
                User.id == user_id
            )
            .first()
        )

        if not user:

            raise HTTPException(
                status_code=404,
                detail=(
                    f"User {user_id} not found"
                ),
            )

        print("========================================")
        print("FACE TRAINING REQUEST")
        print("User ID :", user_id)
        print("========================================")

        # -------------------------------------------------
        # Train owner embedding
        # -------------------------------------------------

        embedding_path = (
            FaceTrainer.train(
                user_id
            )
        )

        print("========================================")
        print("FACE TRAINING COMPLETED")
        print("User ID        :", user_id)
        print("Embedding Path :", embedding_path)
        print("========================================")

        # -------------------------------------------------
        # Mark face as registered
        # -------------------------------------------------

        user.face_registered = True

        db.commit()
        db.refresh(user)

        return {

            "message":
                "Face Training Completed Successfully",

            "user_id":
                user_id,

            "face_registered":
                user.face_registered,

            "embedding_path":
                embedding_path,
        }

    except HTTPException:

        raise

    except Exception as e:

        db.rollback()

        print("========================================")
        print("FACE TRAINING ERROR")
        print("Error Type :", type(e).__name__)
        print("Error      :", str(e))
        print("========================================")

        raise HTTPException(
            status_code=400,
            detail=str(e),
        )


# =========================================================
# FACE RECOGNITION
# =========================================================

@router.post(
    "/recognize/{user_id}",
)
async def recognize_face(
    user_id: int,
    image: UploadFile = File(...),
    db: Session = Depends(get_db),
):

    image_path = None

    try:

        # -------------------------------------------------
        # Check user exists
        # -------------------------------------------------

        user = (
            db.query(User)
            .filter(
                User.id == user_id
            )
            .first()
        )

        if not user:

            raise HTTPException(
                status_code=404,
                detail=(
                    f"User {user_id} not found"
                ),
            )

        print("========================================")
        print("FACE RECOGNITION REQUEST")
        print("User ID      :", user_id)
        print("Image Name   :", image.filename)
        print("Content Type :", image.content_type)
        print("========================================")

        # -------------------------------------------------
        # Temporary folder
        # -------------------------------------------------

        temp_folder = os.path.join(
            "app",
            "uploads",
            "temp",
        )

        os.makedirs(
            temp_folder,
            exist_ok=True,
        )

        # -------------------------------------------------
        # Temporary image path
        # -------------------------------------------------

        image_path = os.path.join(
            temp_folder,
            f"{uuid.uuid4()}.jpg",
        )

        # -------------------------------------------------
        # Read uploaded image
        # -------------------------------------------------

        contents = await image.read()

        if not contents:

            raise HTTPException(
                status_code=400,
                detail=(
                    "Uploaded image is empty"
                ),
            )

        # -------------------------------------------------
        # Save temporary image
        # -------------------------------------------------

        with open(
            image_path,
            "wb",
        ) as file:

            file.write(contents)

        print("========================================")
        print("TEMPORARY IMAGE SAVED")
        print("Path :", image_path)
        print("========================================")

        # -------------------------------------------------
        # Face recognition
        # -------------------------------------------------

        recognized, message = (
            FaceRecognizer.recognize(
                user_id,
                image_path,
            )
        )

        print("========================================")
        print("FACE RECOGNITION RESULT")
        print("Recognized :", recognized)
        print("Message    :", message)
        print("========================================")

        # =================================================
        # DEFAULT
        # =================================================

        intruder_saved = False
        intruder_path = None

        # =================================================
        # OWNER DETECTED
        # =================================================

        if recognized:

            print("========================================")
            print("OWNER VERIFIED")
            print("Intruder image will NOT be saved.")
            print("========================================")

        # =================================================
        # FACE NOT DETECTED
        # =================================================

        elif message.lower().strip() == (
            "face not detected"
        ).lower():

            print("========================================")
            print("NO FACE DETECTED")
            print("This is NOT an intruder.")
            print("Intruder image will NOT be saved.")
            print("========================================")

        # =================================================
        # UNKNOWN PERSON
        # =================================================

        elif message.lower().strip() == (
            "unknown person"
        ).lower():

            print("========================================")
            print("UNKNOWN PERSON DETECTED")
            print("Saving intruder image...")
            print("========================================")

            # -------------------------------------------------
            # User-specific intruder folder
            # -------------------------------------------------

            intruder_folder = os.path.join(
                "app",
                "uploads",
                "intruders",
                str(user_id),
            )

            os.makedirs(
                intruder_folder,
                exist_ok=True,
            )

            # -------------------------------------------------
            # Unique filename
            # -------------------------------------------------

            intruder_filename = (
                f"{uuid.uuid4()}.jpg"
            )

            intruder_path = os.path.join(
                intruder_folder,
                intruder_filename,
            )

            # -------------------------------------------------
            # Copy temporary image
            # -------------------------------------------------

            shutil.copy2(
                image_path,
                intruder_path,
            )

            intruder_saved = True

            print("========================================")
            print("INTRUDER IMAGE SAVED")
            print("User ID :", user_id)
            print("Path    :", intruder_path)
            print("========================================")

        # =================================================
        # OTHER RECOGNITION RESPONSE
        # =================================================

        else:

            print("========================================")
            print("UNHANDLED RECOGNITION RESPONSE")
            print("Recognized :", recognized)
            print("Message    :", message)
            print("No intruder action taken.")
            print("========================================")

        # -------------------------------------------------
        # Return response
        # -------------------------------------------------

        return {

            "user_id":
                user_id,

            "recognized":
                recognized,

            "message":
                message,

            "intruder_saved":
                intruder_saved,

            "intruder_path":
                intruder_path,
        }

    except HTTPException:

        raise

    except Exception as e:

        print("========================================")
        print("FACE RECOGNITION ERROR")
        print("Error Type :", type(e).__name__)
        print("Error      :", str(e))
        print("========================================")

        raise HTTPException(
            status_code=400,
            detail=str(e),
        )

    finally:

        # -------------------------------------------------
        # Delete temporary image
        # -------------------------------------------------

        if (
            image_path
            and os.path.exists(
                image_path
            )
        ):

            try:

                os.remove(
                    image_path
                )

                print(
                    "Temporary recognition image deleted."
                )

            except Exception as e:

                print(
                    "Could not delete temporary image:",
                    e,
                )