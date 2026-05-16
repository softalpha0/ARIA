import os
import requests

BASE_URL = "https://api.elfa.ai/v1"

def get_headers():
    return {"x-elfa-api-key": os.getenv("ELFA_API_KEY")}

def get_token_sentiment(token: str) -> dict:
    res = requests.get(
        f"{BASE_URL}/mentions/token",
        headers=get_headers(),
        params={"token": token, "limit": 50}
    )
    res.raise_for_status()
    return res.json()

def get_trending_tokens() -> dict:
    res = requests.get(
        f"{BASE_URL}/trending/tokens",
        headers=get_headers()
    )
    res.raise_for_status()
    return res.json()

def get_market_context() -> dict:
    res = requests.get(
        f"{BASE_URL}/market/context",
        headers=get_headers()
    )
    res.raise_for_status()
    return res.json()
