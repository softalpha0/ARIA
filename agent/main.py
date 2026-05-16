import os
import json
import schedule
import time
from dotenv import load_dotenv

from data.nansen import get_smart_money_positions, get_protocol_health
from data.elfa import get_token_sentiment, get_market_context
from data.bybit import get_ticker, get_volatility
from reasoning.zai import decide_allocation
from execution.vault import rebalance

load_dotenv()

USDY_ADDRESS = os.getenv("USDY_ADDRESS")
METH_ADDRESS = os.getenv("METH_ADDRESS")

def gather_market_data() -> dict:
    return {
        "eth_ticker": get_ticker("ETHUSDT"),
        "eth_volatility_7d": get_volatility("ETHUSDT"),
        "usdy_sentiment": get_token_sentiment("USDY"),
        "meth_sentiment": get_token_sentiment("mETH"),
        "market_context": get_market_context(),
        "usdy_smart_money": get_smart_money_positions(USDY_ADDRESS),
        "meth_smart_money": get_smart_money_positions(METH_ADDRESS),
    }

def run_cycle():
    print("ARIA: gathering market data...")
    market_data = gather_market_data()

    print("ARIA: reasoning with Z.AI...")
    decision = decide_allocation(market_data)

    print(f"ARIA: decision -> usdy={decision['usdy_allocation']}bps meth={decision['meth_allocation']}bps signal={decision['signal']}")

    tx_hash = rebalance(
        usdy_allocation=decision["usdy_allocation"],
        meth_allocation=decision["meth_allocation"],
        reasoning=decision["reasoning"],
        signal=decision["signal"]
    )

    print(f"ARIA: rebalanced on-chain -> {tx_hash}")

    with open("decisions.log", "a") as f:
        f.write(json.dumps({**decision, "tx_hash": tx_hash}) + "\n")

if __name__ == "__main__":
    print("ARIA agent starting...")
    run_cycle()
    schedule.every(6).hours.do(run_cycle)
    while True:
        schedule.run_pending()
        time.sleep(60)
