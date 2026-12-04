from datetime import datetime
from typing import List, Optional

from pydantic import BaseModel, ConfigDict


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
    sport: str
    sub_sport: str
    avg_heart_rate: int
    max_heart_rate: int
    avg_cadence: int
    max_cadence: Optional[int] = None
    total_strokes: int
    avg_swimming_cadence: float
    max_swimming_cadence: Optional[float] = None


class LapMesg(BaseValidator):
    timestamp: datetime
    sport: str
    sub_sport: str
    swim_stroke: Optional[str] = None
    num_lengths: int
    total_distance: float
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


class FitUpload(BaseModel):
    session_mesgs: List[SessionMesg]
    lap_mesgs: List[LapMesg]
