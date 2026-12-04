from enum import Enum
from typing import List

from pydantic import computed_field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Env(str, Enum):
    DEV = "dev"
    STAGING = "staging"
    PROD = "prod"


class Settings(BaseSettings):
    ENV: Env
    CLIENT_URL: str
    UPLOAD_CODE: str

    model_config = SettingsConfigDict(env_file=".env")

    @computed_field
    @property
    def origins(self) -> List[str]:
        if self.ENV == Env.DEV:
            return ["*"]
        else:
            return [self.CLIENT_URL]


settings = Settings()
