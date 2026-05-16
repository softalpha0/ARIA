import os
import requests

BASE_URL = "https://api.nansen.ai/v1"

def get_headers():
    return {"x-api-key": os.getenv("NANSEN_API_KEY")}

def get_token_flows(token_address: str, chain: str = "mantle") -> dict:
    res = requests.get(
        f"{BASE_URL}/token/flows",
        headers=get_headers(),
        params={"address": token_address, "chain": chain}
    )
    res.raise_for_status()
    return res.json()

def get_smart_money_positions(token_address: str, chain: str = "mantle") -> dict:
    res = requests.get(
        f"{BASE_URL}/smart-money/positions",
        headers=get_headers(),
        params={"address": token_address, "chain": chain}
    )
    res.raise_for_status()
    return res.json()

def get_protocol_health(protocol: str) -> dict:
    res = requests.get(
        f"{BASE_URL}/protocol/{protocol}/health",
        headers=get_headers()
    )
    res.raise_for_status()
    return res.json()
