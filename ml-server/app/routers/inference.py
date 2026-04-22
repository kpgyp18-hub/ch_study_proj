from fastapi import APIRouter

from app.schemas.inference import InferenceRequest, InferenceResponse
from app.services.inference_service import InferenceService

router = APIRouter(prefix='/inference', tags=['inference'])


@router.post('', response_model=InferenceResponse)
def inference(payload: InferenceRequest) -> InferenceResponse:
    return InferenceService.run(payload)
