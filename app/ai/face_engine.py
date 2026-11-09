from insightface.app import FaceAnalysis


class FaceEngine:

    _instance = None

    @classmethod
    def get_model(cls):

        if cls._instance is None:

            model = FaceAnalysis(
                name="buffalo_l",
                providers=["CPUExecutionProvider"],
            )

            model.prepare(
                ctx_id=0,
                det_size=(640, 640),
            )

            cls._instance = model

        return cls._instance