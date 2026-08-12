import json
import psutil
from fastapi import APIRouter, Request
import requests
from fastapi.responses import JSONResponse

router = APIRouter()

RPC_URL = "http://localhost:18083/json_rpc"  # Change port if your monero-wallet-rpc uses a different one
RPC_HEADERS = {"Content-Type": "application/json"}


def call_rpc(method, params=None):
    payload = {
        "jsonrpc": "2.0",
        "id": "0",
        "method": method,
        "params": params or {},
    }

    try:
        # No auth needed — wallet RPC started with --disable-rpc-login
        response = requests.post(RPC_URL, json=payload, headers=RPC_HEADERS, timeout=10)
        response.raise_for_status()
        try:
            return response.json()
        except json.JSONDecodeError:
            # Return the raw text when the response is not JSON
            return {"error": "Invalid JSON response from wallet RPC", "text": response.text}
    except requests.exceptions.RequestException as e:
        return {"error": str(e)}


# Generic proxy route for arbitrary wallet RPC calls
# @router.post("/wallet/rpc/start")
# def start_wallet_rpc():
#     try:
#         monero_wallet_rpc_starter.start_monero_wallet_rpc()
#         return {"status": "monero-wallet-rpc started"}
#     except Exception as e:
#         return JSONResponse(status_code=500, content={"error": str(e)})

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
        print(result)
        return result
    except Exception as e:
        print(e)
        return JSONResponse(status_code=500, content={"error": str(e)})

@router.get("/wallet/balance")
def get_balance():
    print("called get_balance")
    return call_rpc("get_balance")

@router.get("/wallet/address")
def get_address():
    return call_rpc("get_address")

@router.get("/wallet/height")
def get_height():
    return call_rpc("get_height")

@router.get("/wallet/transfers")
def get_transfers():
    """Get all transfers (incoming and outgoing)"""
    params = {
        "in": True,
        "out": True,
        "pending": True,
        "failed": True,
        "pool": True
    }
    return call_rpc("get_transfers", params)

@router.get("/wallet/addresses")
def get_addresses():
    """Get all addresses including subaddresses"""
    # Get primary address
    primary = call_rpc("get_address")
    # Get all subaddresses for account 0
    subaddresses = call_rpc("get_address", {"account_index": 0})
    return {
        "primary": primary,
        "all_addresses": subaddresses
    }

# Utility to check if monero-wallet-rpc is running
def is_wallet_rpc_running():
    for proc in psutil.process_iter(['name', 'cmdline']):
        try:
            if (
                'monero-wallet-rpc' in proc.info['name']
                or (proc.info['cmdline'] and any('monero-wallet-rpc' in c for c in proc.info['cmdline']))
            ):
                return True
        except (psutil.NoSuchProcess, psutil.AccessDenied, psutil.ZombieProcess):
            continue
    return False

# Route to check if monero-wallet-rpc is running
@router.get("/wallet/rpc/status")
def wallet_rpc_status():
    running = is_wallet_rpc_running()
    return {"monero_wallet_rpc_running": running}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("monero_wallet_rpc:app", host="0.0.0.0", port=8001)

