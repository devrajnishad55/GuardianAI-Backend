import os

import cv2
import numpy as np

from app.ai.face_engine import FaceEngine


# =========================================================
# EMBEDDING FOLDER
# =========================================================

BASE_DIR = os.path.dirname(
    os.path.dirname(
        os.path.dirname(
            os.path.abspath(__file__)
        )
    )
)

EMBEDDING_FOLDER = os.path.join(
    BASE_DIR,
    "app",
    "uploads",
    "embeddings",
)


class FaceRecognizer:

    @staticmethod
    def recognize(
        user_id: int,
        image_path: str,
    ):

        # =================================================
        # OWNER EMBEDDING PATH
        # =================================================

        embedding_file = os.path.join(
            EMBEDDING_FOLDER,
            f"owner_{user_id}.npy",
        )

        print("========================================")
        print("FACE RECOGNITION")
        print("Embedding folder :", EMBEDDING_FOLDER)
        print("Embedding file   :", embedding_file)
        print(
            "File exists      :",
            os.path.exists(embedding_file),
        )
        print("========================================")

        # =================================================
        # CHECK OWNER MODEL
        # =================================================

        if not os.path.exists(embedding_file):

            return (
                False,
                "Owner model not found",
            )

        # =================================================
        # LOAD OWNER EMBEDDING
        # =================================================

        owner_embedding = np.load(
            embedding_file
        )

        print(
            "Owner embedding loaded:",
            owner_embedding.shape,
        )

        # =================================================
        # READ IMAGE
        # =================================================

        image = cv2.imread(
            image_path
        )

        if image is None:

            return (
                False,
                "Image not found",
            )

        # =================================================
        # GET FACE MODEL
        # =================================================

        model = FaceEngine.get_model()

        # =================================================
        # DETECT FACE
        # =================================================

        faces = model.get(
            image
        )

        print(
            "Faces detected:",
            len(faces),
        )

        if len(faces) != 1:

            return (
                False,
                "Face not detected",
            )

        # =================================================
        # CURRENT FACE EMBEDDING
        # =================================================

        current_embedding = faces[0].embedding

        print(
            "Current embedding:",
            current_embedding.shape,
        )

        # =================================================
        # NORMALIZE CURRENT FACE EMBEDDING
        # =================================================

        current_norm = np.linalg.norm(
            current_embedding
        )

        if current_norm == 0:

            return (
                False,
                "Invalid face embedding",
            )

        current_embedding = (
            current_embedding / current_norm
        )

        # =================================================
        # COMPARE NORMALIZED EMBEDDINGS
        # =================================================

        distance = np.linalg.norm(
            owner_embedding
            - current_embedding
        )

        print(
            "Face distance:",
            distance,
        )

        # =================================================
        # THRESHOLD
        # =================================================

        threshold = 1.20

        if distance <= threshold:

            print(
                "RESULT: OWNER VERIFIED"
            )

            return (
                True,
                "Owner Verified",
            )

        print(
            "RESULT: UNKNOWN PERSON"
        )

        return (
            False,
            "Unknown Person",
        )