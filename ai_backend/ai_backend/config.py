from pydantic_settings import BaseSettings, SettingsConfigDict
from functools import lru_cache
import pyodbc


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
    )

    # Database connection settings
    db_server: str = "localhost"
    db_name: str = "OrderOperationsDB"
    db_driver: str = "ODBC Driver 17 for SQL Server"
    db_auth_mode: str = "windows"
    db_user: str = ""
    db_password: str = ""

    # Azure OpenAI
    azure_openai_endpoint: str = ""
    azure_openai_api_key: str = ""
    azure_openai_deployment: str = "gpt-4o"
    azure_openai_model: str = ""
    azure_openai_api_version: str = "2024-02-01"

    # Service
    app_env: str = "development"
    app_port: int = 8000

    # Internal API key (used by .NET proxy to authenticate requests)
    internal_api_key: str = ""

    @property
    def azure_openai_deployment_name(self) -> str:
        """Deployment alias support: allow either DEPLOYMENT or MODEL env var."""
        return self.azure_openai_model or self.azure_openai_deployment

    @property
    def resolved_db_driver(self) -> str:
        """Resolve the configured driver, with a fallback to installed SQL Server drivers."""
        installed = set(pyodbc.drivers())
        if self.db_driver in installed:
            return self.db_driver
        if "ODBC Driver 18 for SQL Server" in installed:
            return "ODBC Driver 18 for SQL Server"
        if "ODBC Driver 17 for SQL Server" in installed:
            return "ODBC Driver 17 for SQL Server"
        if "SQL Server" in installed:
            return "SQL Server"
        return self.db_driver

    @property
    def db_connection_string(self) -> str:
        base = (
            f"DRIVER={{{self.resolved_db_driver}}};"
            f"SERVER={self.db_server};"
            f"DATABASE={self.db_name};"
        )

        if self.db_auth_mode.lower() in {"windows", "trusted", "integrated"}:
            return base + "Trusted_Connection=yes;TrustServerCertificate=yes;"

        return (
            base
            + f"UID={self.db_user};"
            + f"PWD={self.db_password};"
            + "TrustServerCertificate=yes;"
        )


@lru_cache
def get_settings() -> Settings:
    return Settings()
