from utils.wallet_utils.wallet_utils import start_daemon_if_not_running
import subprocess
import os
import psutil

def handle_rpc_connection_error():
    """
    Handles the case when monero-wallet-rpc is not reachable (e.g., HTTPConnectionPool error).
    Checks and starts daemon and monero-wallet-rpc if needed.
    Returns a status dict.
    """
    daemon_status = start_daemon_if_not_running()
    # Try to start monero-wallet-rpc if not running
    rpc_status = None
    try:
        rpc_running = False
        for proc in psutil.process_iter(['name', 'cmdline']):
            try:
                if 'monero-wallet-rpc' in proc.info['name'] or (proc.info['cmdline'] and 'monero-wallet-rpc' in ' '.join(proc.info['cmdline'])):
                    rpc_running = True
                    break
            except (psutil.NoSuchProcess, psutil.AccessDenied, psutil.ZombieProcess):
                continue
        if not rpc_running:
            wallet_dir = "/app/monero-x86_64-linux-gnu-v0.18.4.1"
            cmd = [
                "./monero-wallet-rpc",
                "--wallet-file", "/wallet_data_testnet/wallet_data_testnet",
                "--password", os.environ.get("MONERO_WALLET_PASSWORD", ""),
                "--rpc-bind-port", "18083",
                "--daemon-address", "localhost:28081",
                "--log-level", "1",
                "--testnet"
            ]
            subprocess.Popen(cmd, cwd=wallet_dir)
            rpc_status = "monero-wallet-rpc started"
        else:
            rpc_status = "monero-wallet-rpc already running"
    except Exception as rpc_exc:
        rpc_status = f"Error starting monero-wallet-rpc: {rpc_exc}"
    return {
        "daemon_status": daemon_status,
        "rpc_status": rpc_status
    }
