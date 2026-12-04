import json

from fastapi import APIRouter, Request, HTTPException, UploadFile, File, Header
from garmin_fit_sdk import Decoder, Stream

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
        stream = Stream.from_byte_array(content)
        decoder = Decoder(stream)

        if not decoder.is_fit():
            raise HTTPException(
                status_code=400,
                detail="invalid fit file.",
            )

        messages, errors = decoder.read()

        if len(errors) != 0:
            raise HTTPException(
                status_code=400,
                detail=f"failed to upload file: {errors}.",
            )

    except Exception as e:
        raise HTTPException(status_code=500, detail=f"something went wrong: {e}.")

    # Validate messages
    payload = {
        "session_mesgs": [],
        "lap_mesgs": [],
    }

    for s in messages["session_mesgs"]:
        try:
            session_mesg = models.SessionMesg.model_validate(s)
            payload["session_mesgs"].append(session_mesg)
        except Exception as e:
            raise HTTPException(
                status_code=400,
                detail=f"failed to parse session info: {e}.",
            )

    for lap in messages["lap_mesgs"]:
        try:
            lap_mesg = models.LapMesg.model_validate(lap)
            payload["lap_mesgs"].append(lap_mesg)
        except Exception as e:
            raise HTTPException(
                status_code=400,
                detail=f"failed to parse lap info: {e}.",
            )

    return payload
