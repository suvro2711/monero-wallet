
import os
from subprocess import Popen, PIPE
import psutil
import time

WALLET_DIR = "/app/monero-x86_64-linux-gnu-v0.18.4.1"
VIEW_ONLY_WALLET = "/wallet_data_testnet/wallet_view_only"

def is_wallet_rpc_running():
    """Check if monero-wallet-rpc is already running."""
    for proc in psutil.process_iter(['name', 'cmdline']):
        try:
            if 'monero-wallet-rpc' in proc.info['name'] or (
                proc.info['cmdline'] and 'monero-wallet-rpc' in ' '.join(proc.info['cmdline'])
            ):
                return True
        except (psutil.NoSuchProcess, psutil.AccessDenied, psutil.ZombieProcess):
            continue
    return False

def start_monero_wallet_rpc(wallet_file: str = VIEW_ONLY_WALLET):
    """Start monero-wallet-rpc with the view-only wallet (no password required)."""
    
    # Check if wallet RPC is already running
    if is_wallet_rpc_running():
        return {"status": "already_running", "message": "monero-wallet-rpc is already running"}
    
    # Verify wallet file exists
    if not os.path.isfile(wallet_file):
        return {"status": "error", "message": f"Wallet file not found: {wallet_file}"}
    
    # Verify monero-wallet-rpc executable exists
    rpc_path = os.path.join(WALLET_DIR, "monero-wallet-rpc")
    if not os.path.isfile(rpc_path):
        return {"status": "error", "message": f"monero-wallet-rpc not found at {rpc_path}"}
    
    cmd = [
        "./monero-wallet-rpc",
        "--testnet",
        "--wallet-file", wallet_file,
        "--password", "",
        "--rpc-bind-port", "18083",
        "--rpc-bind-ip", "0.0.0.0",
        "--daemon-address", "localhost:28081",
        "--log-file", "/wallet_data_testnet/wallet-rpc-view-only.log",
        "--disable-rpc-login",
        "--disable-rpc-ban",
        "--trusted-daemon",
        "--confirm-external-bind"
    ]
    
    try:
        process = Popen(
            cmd, 
            stdin=PIPE, 
            stdout=PIPE, 
            stderr=PIPE, 
            text=True, 
            cwd=WALLET_DIR
        )
        
        # Give it a moment to start
        time.sleep(2)
        
        # Check if process is still running
        if process.poll() is not None:
            stderr = process.stderr.read()
            return {"status": "error", "message": f"Failed to start: {stderr}"}
        
        return {
            "status": "success",
            "message": "monero-wallet-rpc started successfully",
            "wallet": wallet_file,
            "port": 18083
        }
    except Exception as e:
        return {"status": "error", "message": f"Exception: {str(e)}"}
