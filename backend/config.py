from pydantic_settings import BaseSettings
from functools import lru_cache


class Settings(BaseSettings):
    app_password: str = "Digguspus"
    jwt_secret: str = "dev-secret-change-in-production"
    jwt_algorithm: str = "HS256"
    jwt_expire_hours: int = 720  # 30 days

    database_url: str = ""

    mqtt_broker: str = ""
    mqtt_port: int = 8883
    mqtt_username: str = ""
    mqtt_password: str = ""

    home_assistant_url: str = "http://homeassistant.local:8123"
    home_assistant_token: str = ""

    latitude: float = 59.9139   # Oslo
    longitude: float = 10.7522

    transit_stop_ids: str = "NSR:StopPlace:337"  # Comma-separated

    class Config:
        env_file = ".env"
        case_sensitive = False


@lru_cache()
def get_settings() -> Settings:
    return Settings()
