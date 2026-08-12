from fastapi import APIRouter
from typing import Optional
from utils.wallet_utils.monero_wallet_rpc_starter import start_monero_wallet_rpc

router = APIRouter()

@router.get("/")
def read_root():
    return {"message": "Hello, world!"}

@router.post("/start_wallet_rpc")
def start_wallet_rpc_endpoint():
    """Start the monero-wallet-rpc with the view-only wallet."""
    return start_monero_wallet_rpc()

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("server:app", host="0.0.0.0", port=8000)
    