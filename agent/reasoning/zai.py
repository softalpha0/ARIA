import os
import json
from openai import OpenAI

client = OpenAI(
    api_key=os.getenv("ZAI_API_KEY"),
    base_url="https://api.z.ai/api/v1"
)

SYSTEM_PROMPT = """You are ARIA, an autonomous AI agent managing a yield vault on Mantle Network.
Your vault allocates between two assets:
- USDY: Ondo's yield-bearing stablecoin, stable low-risk yield
- mETH: Mantle's liquid staking token, higher yield with ETH price exposure

You receive market data and must decide the optimal allocation between USDY and mETH.
Allocations must sum to 10000 basis points (100%).

Respond only with valid JSON in this exact format:
{
  "usdy_allocation": <integer 0-10000>,
  "meth_allocation": <integer 0-10000>,
  "signal": "<short_label_no_spaces>",
  "reasoning": "<2-3 sentence explanation>"
}"""

def decide_allocation(market_data: dict) -> dict:
    response = client.chat.completions.create(
        model="glm-4-plus",
        messages=[
            {"role": "system", "content": SYSTEM_PROMPT},
            {"role": "user", "content": json.dumps(market_data)}
        ],
        temperature=0.2
    )
    return json.loads(response.choices[0].message.content)
