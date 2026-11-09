import os
import uuid
from datetime import datetime

from fastapi import (
    APIRouter,
    Depends,
    File,
    HTTPException,
    UploadFile,
)

from sqlalchemy.orm import Session

from app.dependencies.database import get_db
from app.models.user import User
from app.models.intruder import Intruder
from app.services.email_service import EmailService


# =========================================================
# ROUTER
# =========================================================

router = APIRouter(
    prefix="/intruders",
    tags=["Intruders"],
)


# =========================================================
# INTRUDER FOLDER
# =========================================================

INTRUDER_FOLDER = "app/uploads/intruders"


# =========================================================
# SAVE INTRUDER IMAGE
# =========================================================

@router.post("/save/{user_id}")
async def save_intruder(
    user_id: int,
    image: UploadFile = File(...),
    db: Session = Depends(get_db),
):
    try:

        # -------------------------------------------------
        # Check user
        # -------------------------------------------------

        user = db.query(
            User
        ).filter(
            User.id == user_id
        ).first()

        if not user:

            raise HTTPException(
                status_code=404,
                detail=f"User {user_id} not found",
            )

        # -------------------------------------------------
        # Create user-specific folder
        # -------------------------------------------------

        user_folder = os.path.join(
            INTRUDER_FOLDER,
            str(user_id),
        )

        os.makedirs(
            user_folder,
            exist_ok=True,
        )

        # -------------------------------------------------
        # Read uploaded image
        # -------------------------------------------------

        contents = await image.read()

        if not contents:

            raise HTTPException(
                status_code=400,
                detail="Uploaded image is empty.",
            )

        # -------------------------------------------------
        # Generate unique filename
        # -------------------------------------------------

        filename = (
            f"{uuid.uuid4()}.jpg"
        )

        # -------------------------------------------------
        # Complete file path
        # -------------------------------------------------

        file_path = os.path.join(
            user_folder,
            filename,
        )

        # -------------------------------------------------
        # Save image
        # -------------------------------------------------

        with open(
            file_path,
            "wb",
        ) as file:

            file.write(contents)

        print("========================================")
        print("INTRUDER IMAGE SAVED")
        print("User ID :", user_id)
        print("Path    :", file_path)
        print("========================================")

        # -------------------------------------------------
        # Create initial DB record
        #
        # Location will be updated later when the
        # /alert/{user_id} endpoint receives the location.
        # -------------------------------------------------

        intruder = Intruder(

            user_id=user_id,

            filename=filename,

            image_path=file_path,

            latitude=None,

            longitude=None,

            maps_url=None,

            message="Unknown Person",

            detected_at=datetime.utcnow(),
        )

        db.add(
            intruder
        )

        db.commit()

        db.refresh(
            intruder
        )

        print("========================================")
        print("INTRUDER DATABASE RECORD CREATED")
        print("Intruder ID :", intruder.id)
        print("User ID     :", user_id)
        print("Filename    :", filename)
        print("Detected At :", intruder.detected_at)
        print("========================================")

        return {

            "message": (
                "Intruder image saved successfully"
            ),

            "user_id": user_id,

            "filename": filename,

            "file_path": file_path,

            "intruder_id": intruder.id,

            "detected_at": (
                intruder.detected_at.isoformat()
                if intruder.detected_at
                else None
            ),
        }

    except HTTPException:

        raise

    except Exception as e:

        db.rollback()

        print("========================================")
        print("INTRUDER SAVE ERROR")
        print("Error Type :", type(e).__name__)
        print("Error      :", str(e))
        print("========================================")

        raise HTTPException(
            status_code=400,
            detail=str(e),
        )


# =========================================================
# GET INTRUDER IMAGES
# =========================================================

@router.get("/{user_id}")
async def get_intruders(
    user_id: int,
    db: Session = Depends(get_db),
):
    try:

        # -------------------------------------------------
        # Check user
        # -------------------------------------------------

        user = db.query(
            User
        ).filter(
            User.id == user_id
        ).first()

        if not user:

            raise HTTPException(
                status_code=404,
                detail=f"User {user_id} not found",
            )

        # -------------------------------------------------
        # Get DB records
        # -------------------------------------------------

        intruders = db.query(
            Intruder
        ).filter(
            Intruder.user_id == user_id
        ).order_by(
            Intruder.detected_at.desc()
        ).all()

        # -------------------------------------------------
        # If database has records
        # -------------------------------------------------

        images = []

        for intruder in intruders:

            images.append(
                {
                    "id": intruder.id,

                    "filename": (
                        intruder.filename
                    ),

                    "url": (
                        f"/uploads/intruders/"
                        f"{user_id}/"
                        f"{intruder.filename}"
                    ),

                    "message": (
                        intruder.message
                        or "Unknown Person"
                    ),

                    "latitude": (
                        intruder.latitude
                    ),

                    "longitude": (
                        intruder.longitude
                    ),

                    "maps_url": (
                        intruder.maps_url
                    ),

                    "detected_at": (
                        intruder.detected_at.isoformat()
                        if intruder.detected_at
                        else None
                    ),
                }
            )

        # -------------------------------------------------
        # BACKWARD COMPATIBILITY
        #
        # If old images exist in folder but don't have
        # database records, include them as well.
        # This prevents old intruder images from
        # disappearing from the Gallery.
        # -------------------------------------------------

        user_folder = os.path.join(
            INTRUDER_FOLDER,
            str(user_id),
        )

        database_filenames = {
            intruder.filename
            for intruder in intruders
        }

        if os.path.exists(
            user_folder
        ):

            for filename in os.listdir(
                user_folder
            ):

                if not filename.lower().endswith(
                    (
                        ".jpg",
                        ".jpeg",
                        ".png",
                    )
                ):

                    continue

                if filename in database_filenames:

                    continue

                # -----------------------------------------
                # Old image without DB metadata
                # -----------------------------------------

                file_path = os.path.join(
                    user_folder,
                    filename,
                )

                try:

                    file_time = datetime.fromtimestamp(
                        os.path.getmtime(
                            file_path
                        )
                    )

                except Exception:

                    file_time = None

                images.append(
                    {
                        "id": None,

                        "filename": filename,

                        "url": (
                            f"/uploads/intruders/"
                            f"{user_id}/"
                            f"{filename}"
                        ),

                        "message": (
                            "Unknown Person"
                        ),

                        "latitude": None,

                        "longitude": None,

                        "maps_url": None,

                        "detected_at": (
                            file_time.isoformat()
                            if file_time
                            else None
                        ),
                    }
                )

        # -------------------------------------------------
        # Latest first
        # -------------------------------------------------

        images.sort(
            key=lambda x: (
                x["detected_at"]
                or ""
            ),
            reverse=True,
        )

        print("========================================")
        print("INTRUDER IMAGES REQUEST")
        print("User ID :", user_id)
        print("Count   :", len(images))
        print("========================================")

        return {

            "user_id": user_id,

            "count": len(images),

            "images": images,
        }

    except HTTPException:

        raise

    except Exception as e:

        print("========================================")
        print("GET INTRUDERS ERROR")
        print("Error Type :", type(e).__name__)
        print("Error      :", str(e))
        print("========================================")

        raise HTTPException(
            status_code=400,
            detail=str(e),
        )


# =========================================================
# SEND INTRUDER ALERT EMAIL
# =========================================================

@router.post(
    "/alert/{user_id}"
)
async def send_intruder_alert(
    user_id: int,
    latitude: float,
    longitude: float,
    maps_url: str,
    intruder_path: str,
    db: Session = Depends(get_db),
):

    try:

        print("========================================")
        print("INTRUDER ALERT REQUEST")
        print("User ID   :", user_id)
        print("Latitude  :", latitude)
        print("Longitude :", longitude)
        print("Maps URL  :", maps_url)
        print("Image     :", intruder_path)
        print("========================================")

        # -------------------------------------------------
        # Find user
        # -------------------------------------------------

        user = db.query(
            User
        ).filter(
            User.id == user_id
        ).first()

        if not user:

            raise HTTPException(
                status_code=404,
                detail=(
                    f"User {user_id} not found"
                ),
            )

        # -------------------------------------------------
        # Check email
        # -------------------------------------------------

        if not user.email:

            raise HTTPException(
                status_code=400,
                detail="User email not found",
            )

        # -------------------------------------------------
        # Convert path
        # -------------------------------------------------

        image_path = intruder_path.replace(
            "\\",
            os.sep,
        )

        # -------------------------------------------------
        # Convert to absolute path
        # -------------------------------------------------

        if not os.path.isabs(
            image_path
        ):

            image_path = os.path.abspath(
                image_path
            )

        # -------------------------------------------------
        # Expected user folder
        # -------------------------------------------------

        expected_folder = os.path.abspath(
            os.path.join(
                INTRUDER_FOLDER,
                str(user_id),
            )
        )

        # -------------------------------------------------
        # Security check
        # -------------------------------------------------

        if not image_path.startswith(
            expected_folder
        ):

            raise HTTPException(
                status_code=400,
                detail=(
                    "Invalid intruder image path"
                ),
            )

        # =================================================
        # UPDATE INTRUDER DATABASE RECORD
        # =================================================

        filename = os.path.basename(
            image_path
        )

        intruder = db.query(
            Intruder
        ).filter(
            Intruder.user_id == user_id,
            Intruder.filename == filename,
        ).order_by(
            Intruder.id.desc()
        ).first()

        # -------------------------------------------------
        # If record doesn't exist
        #
        # This protects the existing alert flow.
        # -------------------------------------------------

        if not intruder:

            intruder = Intruder(

                user_id=user_id,

                filename=filename,

                image_path=image_path,

                message="Unknown Person",

                detected_at=datetime.utcnow(),
            )

            db.add(
                intruder
            )

        # -------------------------------------------------
        # Save location
        # -------------------------------------------------

        intruder.latitude = latitude

        intruder.longitude = longitude

        intruder.maps_url = maps_url

        intruder.message = (
            "Unknown Person"
        )

        # -------------------------------------------------
        # Save database changes
        # -------------------------------------------------

        db.commit()

        db.refresh(
            intruder
        )

        print("========================================")
        print("INTRUDER LOCATION SAVED TO DATABASE")
        print("Intruder ID :", intruder.id)
        print("User ID     :", user_id)
        print("Latitude    :", latitude)
        print("Longitude   :", longitude)
        print("Maps URL    :", maps_url)
        print("Detected At :", intruder.detected_at)
        print("========================================")

        # =================================================
        # SEND EMAIL
        # =================================================

        email_sent = (
            EmailService.send_intruder_alert(
                recipient_email=user.email,
                user_name=user.full_name,
                latitude=latitude,
                longitude=longitude,
                maps_url=maps_url,
                intruder_image_path=image_path,
            )
        )

        # -------------------------------------------------
        # Check email result
        # -------------------------------------------------

        if not email_sent:

            raise HTTPException(
                status_code=500,
                detail=(
                    "Failed to send "
                    "intruder alert email"
                ),
            )

        print("========================================")
        print("INTRUDER ALERT EMAIL SENT")
        print("User ID :", user_id)
        print("Email   :", user.email)
        print("========================================")

        # =================================================
        # RESPONSE
        # =================================================

        return {

            "success": True,

            "message": (
                "Intruder alert email sent successfully"
            ),

            "user_id": user_id,

            "email": user.email,

            "latitude": latitude,

            "longitude": longitude,

            "maps_url": maps_url,

            "intruder_path": intruder_path,

            "intruder_id": intruder.id,

            "detected_at": (
                intruder.detected_at.isoformat()
                if intruder.detected_at
                else None
            ),
        }

    except HTTPException:

        raise

    except Exception as e:

        db.rollback()

        print("========================================")
        print("INTRUDER ALERT ERROR")
        print("Error Type :", type(e).__name__)
        print("Error      :", str(e))
        print("========================================")

        raise HTTPException(
            status_code=500,
            detail=str(e),
        )