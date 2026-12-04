import json

from fastapi import APIRouter, Request, HTTPException, UploadFile, File, Header

from src.config import settings
from src import models


router = APIRouter(prefix="/upload", tags=["Upload"])


@router.post("/", response_model=models.FitUpload)
async def upload_fit_file(
    request: Request,
    x_upload_code: str = Header(...),
    file: UploadFile = File(...),
):
    # Check Headers for upload code
    if x_upload_code != settings.UPLOAD_CODE:
        raise HTTPException(
            status_code=403,
            detail="unauthorized upload.",
        )

    # Read bytes
    content = await file.read()

    try:
        payload = models.FitUpload.from_fit_file(content)
    except Exception as e:
        raise HTTPException(
            status_code=400,
            detail="unable to parse uploaded fit file.",
        )

    return payload
