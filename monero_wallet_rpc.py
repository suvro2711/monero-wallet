
from fastapi import APIRouter, Request
import requests
from fastapi.responses import JSONResponse
import sys
import os
# sys.path.append(os.path.join(os.path.dirname(__file__), '..', 'utils'))
from utils import monero_wallet_rpc_starter

router = APIRouter()

RPC_URL = "http://localhost:18083/json_rpc"  # Change port if your monero-wallet-rpc uses a different one
RPC_HEADERS = {"Content-Type": "application/json"}

# Helper to call monero-wallet-rpc
def call_rpc(method, params=None):
    payload = {
        "jsonrpc": "2.0",
        "id": "0",
        "method": method,
        "params": params or {}
    }
    try:
        response = requests.post(RPC_URL, json=payload, headers=RPC_HEADERS, timeout=5)
        response.raise_for_status()
        try:
            return response.json()
        except requests.exceptions.JSONDecodeError:
            return {"error": "Invalid JSON response from wallet RPC", "text": response.text}
    except requests.exceptions.RequestException as e:
        return {"error": str(e)}


# Generic proxy route for arbitrary wallet RPC calls
@router.post("/wallet/rpc/start")
def start_wallet_rpc():
    try:
        monero_wallet_rpc_starter.start_monero_wallet_rpc()
        return {"status": "monero-wallet-rpc started"}
    except Exception as e:
        return JSONResponse(status_code=500, content={"error": str(e)})

# Generic proxy route for arbitrary wallet RPC calls
@router.post("/wallet/rpc")
async def proxy_wallet_rpc(request: Request):
    try:
        body = await request.json()
        method = body.get("method")
        params = body.get("params", {})
        if not method:
            return JSONResponse(status_code=400, content={"error": "Missing 'method' in request body"})
        result = call_rpc(method, params)
        return result
    except Exception as e:
        return JSONResponse(status_code=500, content={"error": str(e)})

@router.get("/wallet/balance")
def get_balance():
    return call_rpc("get_balance")

@router.get("/wallet/address")
def get_address():
    return call_rpc("get_address")

@router.get("/wallet/height")
def get_height():
    return call_rpc("get_height")

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("monero_wallet_rpc:app", host="0.0.0.0", port=8001)
