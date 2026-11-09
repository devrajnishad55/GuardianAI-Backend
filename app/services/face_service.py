import os
import uuid

from fastapi import HTTPException, UploadFile

UPLOAD_FOLDER = "app/uploads/owners"


async def save_face_image(
    user_id: int,
    image: UploadFile,
):

    user_folder = os.path.join(
        UPLOAD_FOLDER,
        str(user_id),
    )

    os.makedirs(
        user_folder,
        exist_ok=True,
    )

    # Maximum 30 images allowed
    total_images = len(os.listdir(user_folder))

    if total_images >= 30:
        raise HTTPException(
            status_code=400,
            detail="Maximum 30 face images allowed.",
        )

    filename = f"{uuid.uuid4()}.jpg"

    file_path = os.path.join(
        user_folder,
        filename,
    )

    contents = await image.read()

    with open(file_path, "wb") as file:
        file.write(contents)

    # Count after saving
    total_images = len(os.listdir(user_folder))

    return {
        "file_path": file_path,
        "image_count": total_images,
        "completed": total_images == 30,
    }