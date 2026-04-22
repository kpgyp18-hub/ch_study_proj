from app.schemas.inference import InferenceRequest, InferenceResponse


class InferenceService:
    @staticmethod
    def run(payload: InferenceRequest) -> InferenceResponse:
        if payload.target == 'pronunciation':
            return InferenceResponse(label='good', score=0.82, model_version='demo-0.1')

        return InferenceResponse(label='next_lesson_hsk1_03', score=0.76, model_version='demo-0.1')
