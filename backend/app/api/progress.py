from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.security import get_current_user
from app.db.deps import get_db
from app.models.progress import Progress
from app.models.user import User
from app.schemas.progress import ProgressListResponse, ProgressResponse, ProgressUpsertRequest

router = APIRouter(prefix='/progress', tags=['progress'])


@router.post('', response_model=ProgressResponse)
def upsert_progress(
    payload: ProgressUpsertRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> ProgressResponse:
    record = (
        db.query(Progress)
        .filter(Progress.user_id == current_user.id, Progress.lesson_id == payload.lesson_id)
        .first()
    )

    if record:
        record.score = payload.score
    else:
        record = Progress(user_id=current_user.id, lesson_id=payload.lesson_id, score=payload.score)
        db.add(record)

    db.commit()
    db.refresh(record)

    return ProgressResponse(user_id=record.user_id, lesson_id=record.lesson_id, score=record.score)


@router.get('/me', response_model=ProgressListResponse)
def get_my_progress(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> ProgressListResponse:
    rows = db.query(Progress).filter(Progress.user_id == current_user.id).all()
    items = [ProgressResponse(user_id=row.user_id, lesson_id=row.lesson_id, score=row.score) for row in rows]
    return ProgressListResponse(items=items)
