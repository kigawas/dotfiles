"""Helpers for building URL paths."""

import re
import unicodedata


def normalize(text):
    """Return text in NFKD form with combining marks removed."""
    decomposed = unicodedata.normalize("NFKD", text)
    return "".join(c for c in decomposed if not unicodedata.combining(c))


def slugify(text, sep="-"):
    text = normalize(text).lower()
    text = re.sub(r"[^a-z0-9]+", sep, text)
    return text.strip(sep)
