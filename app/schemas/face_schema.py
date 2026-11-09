from pydantic import BaseModel


class FaceRegisterResponse(BaseModel):
    message: str
    image_count: int
    completed: bool