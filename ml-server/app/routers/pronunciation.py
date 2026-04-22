from fastapi import APIRouter, Form, HTTPException, UploadFile

from app.schemas.pronunciation import PronunciationResult
from app.services import pronunciation_service

router = APIRouter(prefix='/pronunciation', tags=['pronunciation'])

_MAX_AUDIO_BYTES = 10 * 1024 * 1024  # 10 MB


@router.post('/analyze', response_model=PronunciationResult)
async def analyze(
    audio: UploadFile,
    hanzi: str = Form(...),
    recognized_text: str = Form(default=''),
) -> PronunciationResult:
    data = await audio.read()
    if len(data) > _MAX_AUDIO_BYTES:
        raise HTTPException(status_code=413, detail='Audio file too large (max 10MB)')
    if len(data) == 0:
        raise HTTPException(status_code=400, detail='Empty audio file')

    try:
        result = pronunciation_service.analyze(
            audio_bytes=data,
            hanzi=hanzi,
            recognized_text=recognized_text,
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=f'Analysis failed: {e}')

    return PronunciationResult(**result)
