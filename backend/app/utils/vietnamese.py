from __future__ import annotations

import unicodedata


def fold_vietnamese(text: str) -> str:
    """Lowercase text with Vietnamese diacritics removed for search matching."""
    normalized = unicodedata.normalize("NFD", text.casefold())
    return "".join(ch for ch in normalized if unicodedata.category(ch) != "Mn")