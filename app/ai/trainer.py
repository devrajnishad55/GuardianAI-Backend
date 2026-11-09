import os
import pickle

import cv2
import numpy as np
from insightface.app import FaceAnalysis


class FaceTrainer:

    MODEL_FOLDER = "app/uploads/models"
    OWNER_FOLDER = "app/uploads/owners"

    @staticmethod
    def train(user_id: int):

        os.makedirs(
            FaceTrainer.MODEL_FOLDER,
            exist_ok=True,
        )

        app = FaceAnalysis(
            name="buffalo_l",
            providers=["CPUExecutionProvider"],
        )

        app.prepare(
            ctx_id=0,
            det_size=(640, 640),
        )

        user_folder = os.path.join(
            FaceTrainer.OWNER_FOLDER,
            str(user_id),
        )

        if not os.path.exists(user_folder):
            raise Exception("Owner folder not found")

        embeddings = []

        valid_faces = 0
        invalid_faces = 0

        for file in os.listdir(user_folder):

            path = os.path.join(
                user_folder,
                file,
            )

            image = cv2.imread(path)

            if image is None:
                print(f"Cannot read: {file}")
                continue

            faces = app.get(image)

            if len(faces) != 1:
                print(
                    f"Invalid face: {file} | "
                    f"Faces Found: {len(faces)}"
                )

                invalid_faces += 1
                continue

            print(f"Valid face: {file}")

            embeddings.append(
                faces[0].embedding
            )

            valid_faces += 1

        print(f"\nValid Images   : {valid_faces}")
        print(f"Invalid Images : {invalid_faces}")

        if len(embeddings) < 20:
            raise Exception(
                "Not enough valid face images."
            )

        # Convert to numpy array
        embeddings = np.array(
            embeddings,
            dtype=np.float32,
        )

        # Average all owner embeddings
        owner_embedding = np.mean(
            embeddings,
            axis=0,
        )

        # Normalize
        norm = np.linalg.norm(
            owner_embedding
        )

        if norm == 0:
            raise Exception(
                "Invalid owner embedding."
            )

        owner_embedding = (
            owner_embedding / norm
        )

        # Save in the SAME location
        # that FaceRecognizer expects
        embedding_folder = (
            "app/uploads/embeddings"
        )

        os.makedirs(
            embedding_folder,
            exist_ok=True,
        )

        embedding_path = os.path.join(
            embedding_folder,
            f"owner_{user_id}.npy",
        )

        np.save(
            embedding_path,
            owner_embedding,
        )

        print(
            "========================================"
        )
        print(
            "OWNER EMBEDDING CREATED"
        )
        print(
            f"User ID : {user_id}"
        )
        print(
            f"Path    : {embedding_path}"
        )
        print(
            "========================================"
        )

        return embedding_path