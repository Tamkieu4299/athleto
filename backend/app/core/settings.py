from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    app_name: str = "Sports Social Ecosystem"
    app_env: str = "development"
    jwt_secret: str = "change-me"
    jwt_issuer: str = "sports-social"
    jwt_expires_minutes: int = 60 * 24 * 3
    postgres_dsn: str = "postgresql+psycopg://sports:sports@localhost:5432/sports"
    mongo_dsn: str = "mongodb://localhost:27017"
    elasticsearch_url: str = "http://localhost:9200"

    admin_email: str = "admin@sportssocial.app"
    admin_password: str = "Admin@123!"
    admin_display_name: str = "Admin"


settings = Settings()

