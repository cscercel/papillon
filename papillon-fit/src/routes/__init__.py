from fastapi import APIRouter

from . import upload


router = APIRouter(prefix="/api/v1")

router.include_router(upload.router)
