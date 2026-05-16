import os
import json
import hashlib
from web3 import Web3

w3 = Web3(Web3.HTTPProvider(os.getenv("MANTLE_RPC", "https://rpc.mantle.xyz")))

with open("../artifacts/contracts/ARIAVault.sol/ARIAVault.json") as f:
    VAULT_ABI = json.load(f)["abi"]

def get_vault_contract():
    return w3.eth.contract(
        address=Web3.to_checksum_address(os.getenv("VAULT_ADDRESS")),
        abi=VAULT_ABI
    )

def build_reasoning_hash(reasoning: str) -> bytes:
    return hashlib.sha256(reasoning.encode()).digest()

def rebalance(usdy_allocation: int, meth_allocation: int, reasoning: str, signal: str) -> str:
    vault = get_vault_contract()
    account = w3.eth.account.from_key(os.getenv("AGENT_PRIVATE_KEY"))
    reasoning_hash = build_reasoning_hash(reasoning)

    tx = vault.functions.rebalance(
        usdy_allocation,
        meth_allocation,
        reasoning_hash,
        signal
    ).build_transaction({
        "from": account.address,
        "nonce": w3.eth.get_transaction_count(account.address),
        "gas": 200000,
        "gasPrice": w3.eth.gas_price
    })

    signed = w3.eth.account.sign_transaction(tx, os.getenv("AGENT_PRIVATE_KEY"))
    tx_hash = w3.eth.send_raw_transaction(signed.raw_transaction)
    receipt = w3.eth.wait_for_transaction_receipt(tx_hash)
    return receipt.transactionHash.hex()
