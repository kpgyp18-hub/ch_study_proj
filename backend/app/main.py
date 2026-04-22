from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.auth import router as auth_router
from app.api.health import router as health_router
from app.api.progress import router as progress_router
from app.db.database import Base, engine
from app.models import progress, user  # noqa: F401

app = FastAPI(title='ch-study-backend', version='0.1.0')

app.add_middleware(
    CORSMiddleware,
    allow_origins=['http://localhost:7070', 'http://localhost:9090', 'http://localhost:8080'],
    allow_credentials=True,
    allow_methods=['*'],
    allow_headers=['*'],
)


@app.on_event('startup')
def on_startup() -> None:
    Base.metadata.create_all(bind=engine)


app.include_router(health_router)
app.include_router(auth_router, prefix='/api/v1')
app.include_router(progress_router, prefix='/api/v1')
