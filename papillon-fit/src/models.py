from datetime import datetime
from typing import List, Optional, Dict, Any
from enum import Enum
import itertools

from pydantic import BaseModel, ConfigDict, EncodedBytes
from garmin_fit_sdk import Decoder, Stream


class Sport(str, Enum):
    SWIMMING = "swimming"


class SubSport(str, Enum):
    LAP_SWIMMING = "lap_swimming"


class Stroke(str, Enum):
    FREESTYLE = "freestyle"
    BREASTSTROKE = "breaststroke"
    BACKSTROKE = "backstroke"
    BUTTERFLY = "butterfly"
    MIXED = "mixed"
    DRILL = "drill"
    REST = "rest"


class BaseValidator(BaseModel):
    model_config = ConfigDict(extra="ignore")


class SessionMesg(BaseValidator):
    timestamp: datetime
    total_distance: float
    total_elapsed_time: float
    enhanced_avg_speed: float
    enhanced_max_speed: float
    total_calories: int
    num_laps: int
    avg_stroke_distance: Optional[float] = None
    avg_swolf: int
    sport: Sport
    sub_sport: SubSport
    avg_heart_rate: int
    max_heart_rate: int
    avg_cadence: int
    max_cadence: Optional[int] = None
    total_strokes: int
    avg_swimming_cadence: float
    max_swimming_cadence: Optional[float] = None


class LapMesg(BaseValidator):
    message_index: int
    timestamp: datetime
    total_distance: float
    sport: Sport
    sub_sport: SubSport
    swim_stroke: Optional[Stroke] = Stroke.REST
    num_lengths: int
    total_elapsed_time: float
    total_calories: int
    avg_swolf: int
    event: str
    avg_heart_rate: Optional[int] = None
    max_heart_rate: Optional[int] = None
    avg_cadence: int
    max_cadence: Optional[int] = None
    intensity: Optional[str] = None
    total_strokes: int
    avg_swimming_cadence: int
    max_swimming_cadence: Optional[int] = None


class LapWithRestMesg(BaseValidator):
    active_lap: LapMesg
    rest_lap: LapMesg


class FitUpload(BaseModel):
    session_mesgs: List[SessionMesg]
    lap_mesgs: List[LapWithRestMesg]

    @classmethod
    def from_fit_file(cls, bytes: bytearray) -> FitUpload:
        try:
            stream = Stream.from_byte_array(bytes)
            decoder = Decoder(stream)

            if not decoder.is_fit():
                raise ValueError("invalid fit file.")

            messages, errors = decoder.read()

            if len(errors) != 0:
                raise ValueError(f"failed to upload file: {errors}.")

        except Exception as e:
            raise ValueError(f"something went wrong: {e}.")

        payload = {
            "session_mesgs": [],
            "lap_mesgs": [],
        }

        for s in messages["session_mesgs"]:
            payload["session_mesgs"].append(s)

        # Making the hard assumption that active and rest laps are ALWAYS consecutive
        # if not we are in the big poopoo
        for active_lap, rest_lap in itertools.pairwise(messages["lap_mesgs"]):
            payload["lap_mesgs"].append(
                {"active_lap": active_lap, "rest_lap": rest_lap}
            )

        return payload
