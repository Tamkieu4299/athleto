from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    app_name: str = "Tennis Community API"
    app_env: str = "development"
    light_stack: bool = False
    jwt_secret: str
    jwt_issuer: str = "sports-social"
    jwt_expires_minutes: int = 60 * 24 * 3
    postgres_dsn: str
    mongo_dsn: str
    elasticsearch_url: str

    admin_email: str
    admin_password: str
    admin_display_name: str = "Admin"

    redis_url: str
    kafka_bootstrap_servers: str
    kafka_consumer_group_id: str = "athleto-workers"

    s3_endpoint_url: str = ""
    s3_access_key: str = ""
    s3_secret_key: str = ""
    s3_bucket: str = "athleto-media"
    s3_region: str = "us-east-1"
    s3_public_url: str = ""

    @property
    def postgres_async_dsn(self) -> str:
        """psycopg AsyncConnection DSN — strips SQLAlchemy driver prefix."""
        return self.postgres_dsn.replace("postgresql+psycopg://", "postgresql://")


settings = Settings()

