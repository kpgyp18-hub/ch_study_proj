from typing import Literal

from pydantic import BaseModel, Field


class InferenceRequest(BaseModel):
    text: str = Field(min_length=1)
    target: Literal['pronunciation', 'recommendation'] = 'pronunciation'


class InferenceResponse(BaseModel):
    label: str
    score: float
    model_version: str
