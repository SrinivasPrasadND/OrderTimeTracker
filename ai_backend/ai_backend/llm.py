import logging
import json
from openai import AzureOpenAI

from config import Settings, get_settings

logger = logging.getLogger(__name__)


class AzureLLMClient:
    def __init__(self, settings: Settings | None = None) -> None:
        self.settings = settings or get_settings()

    def is_configured(self) -> bool:
        return all(
            [
                self.settings.azure_openai_endpoint,
                self.settings.azure_openai_api_key,
                self.settings.azure_openai_deployment_name,
                self.settings.azure_openai_api_version,
            ]
        )

    def _client(self) -> AzureOpenAI:
        if not self.is_configured():
            raise ValueError("Azure OpenAI settings are incomplete")
        return AzureOpenAI(
            api_key=self.settings.azure_openai_api_key,
            api_version=self.settings.azure_openai_api_version,
            azure_endpoint=self.settings.azure_openai_endpoint,
        )

    def smoke_test(self) -> str:
        """Minimal chat completion used only to validate Azure OpenAI wiring."""
        client = self._client()
        response = client.chat.completions.create(
            model=self.settings.azure_openai_deployment_name,
            messages=[
                {"role": "system", "content": "Reply with exactly: OK"},
                {"role": "user", "content": "Health check"},
            ],
            temperature=0,
            max_completion_tokens=8,
        )
        content = response.choices[0].message.content or ""
        return content.strip()

    def generate_natural_language_answer(
        self,
        question: str,
        columns: list[str],
        rows: list[list],
        row_count: int,
        max_preview_rows: int = 10,
    ) -> str:
        """Generate a human-readable answer from the SQL result set."""
        client = self._client()

        preview_rows = rows[:max_preview_rows]
        payload = {
            "question": question,
            "columns": columns,
            "rows": preview_rows,
            "row_count": row_count,
            "preview_row_count": len(preview_rows),
        }

        response = client.chat.completions.create(
            model=self.settings.azure_openai_deployment_name,
            messages=[
                {
                    "role": "system",
                    "content": (
                        "You are a data assistant. Write a concise, factual answer "
                        "to the user's question using only the provided query results. "
                        "Do not mention SQL, tables, or internal system details. "
                        "If no rows are present, say no matching records were found."
                    ),
                },
                {
                    "role": "user",
                    "content": (
                        "Create a short natural-language answer for this data:\n"
                        f"{json.dumps(payload, default=str)}"
                    ),
                },
            ],
            temperature=0.2,
            max_completion_tokens=180,
        )

        content = response.choices[0].message.content or ""
        return content.strip()
