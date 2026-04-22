from pydantic import BaseModel, Field


class ProgressUpsertRequest(BaseModel):
    lesson_id: str = Field(min_length=1)
    score: int = Field(ge=0, le=100)


class ProgressResponse(BaseModel):
    user_id: str
    lesson_id: str
    score: int


class ProgressListResponse(BaseModel):
    items: list[ProgressResponse]
