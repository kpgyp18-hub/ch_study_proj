from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.routers.health import router as health_router
from app.routers.inference import router as inference_router
from app.routers.pronunciation import router as pronunciation_router

app = FastAPI(title='ch-study-ml-server', version='0.1.0')

app.add_middleware(
    CORSMiddleware,
    allow_origins=['http://localhost:5050', 'http://localhost:7070',
                   'http://localhost:9090', 'http://localhost:8080'],
    allow_credentials=True,
    allow_methods=['*'],
    allow_headers=['*'],
)

app.include_router(health_router)
app.include_router(inference_router, prefix='/api/v1')
app.include_router(pronunciation_router, prefix='/api/v1')
