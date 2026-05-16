import requests

BASE_URL = "https://api.bybit.com/v5"

def get_ticker(symbol: str) -> dict:
    res = requests.get(
        f"{BASE_URL}/market/tickers",
        params={"category": "spot", "symbol": symbol}
    )
    res.raise_for_status()
    return res.json()["result"]["list"][0]

def get_klines(symbol: str, interval: str = "D", limit: int = 7) -> list:
    res = requests.get(
        f"{BASE_URL}/market/kline",
        params={"category": "spot", "symbol": symbol, "interval": interval, "limit": limit}
    )
    res.raise_for_status()
    return res.json()["result"]["list"]

def get_volatility(symbol: str) -> float:
    klines = get_klines(symbol, interval="D", limit=7)
    closes = [float(k[4]) for k in klines]
    avg = sum(closes) / len(closes)
    variance = sum((c - avg) ** 2 for c in closes) / len(closes)
    return (variance ** 0.5) / avg
