from pydantic import BaseModel


class PronunciationResult(BaseModel):
    acoustic_score: float
    text_score: float
    combined_score: float
    feedback: str
    recognized_text: str
    expected_text: str
