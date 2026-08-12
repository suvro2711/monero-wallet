import os
from subprocess import Popen, PIPE
from typing import Optional
import psutil
from .monero_wallet_rpc_starter import start_monero_wallet_rpc

wallet_dir = "/app/monero-x86_64-linux-gnu-v0.18.4.1"

def start_wallet_cli(wallet_file: Optional[str] = "/wallet_data_testnet/wallet_data_testnet"):
    cli_path = os.path.join(wallet_dir, "monero-wallet-cli")
    if not os.path.isfile(cli_path):
        return {"error": f"monero-wallet-cli not found at {cli_path}"}
    cmd = [
        "./monero-wallet-cli",
        "--testnet",
        "--wallet-file", wallet_file,
        "--password", os.environ.get("MONERO_WALLET_PASSWORD", "")
    ]
    try:
        process = Popen(cmd, stdin=PIPE, stdout=PIPE, stderr=PIPE, text=True, cwd=wallet_dir)
        output_lines = []
        for _ in range(20):
            line = process.stdout.readline()
            if not line:
                break
            output_lines.append(line)
        process.terminate()
        return {"log": output_lines}
    except Exception as e:
        return {"error": str(e)}

def is_daemon_running():
    """Check if monerod is running (by process name)."""
    for proc in psutil.process_iter(['name', 'cmdline']):
        try:
            if 'monerod' in proc.info['name'] or (proc.info['cmdline'] and 'monerod' in ' '.join(proc.info['cmdline'])):
                return True
        except (psutil.NoSuchProcess, psutil.AccessDenied, psutil.ZombieProcess):
            continue
    return False

def is_wallet_rpc_running():
    """Check if monero-wallet-rpc is running (by process name)."""
    for proc in psutil.process_iter(['name', 'cmdline']):
        try:
            if 'monero-wallet-rpc' in proc.info['name'] or (proc.info['cmdline'] and 'monero-wallet-rpc' in ' '.join(proc.info['cmdline'])):
                return True
        except (psutil.NoSuchProcess, psutil.AccessDenied, psutil.ZombieProcess):
            continue
    return False

def start_daemon_if_not_running():
    if is_daemon_running():
        return {"status": "Daemon already running"}
    cmd = [
        "./monerod",
        "--testnet",
        "--data-dir", "/wallet_data_testnet",
        "--log-level", "0"
    ]
    try:
        process = Popen(cmd, stdout=PIPE, stderr=PIPE, text=True, cwd=wallet_dir)
        return {"status": "Daemon started"}
    except Exception as e:
        return {"error": str(e)}

def start_daemon_and_wallet_rpc():
    try:
        daemon_result = start_daemon_if_not_running()
        if "error" in daemon_result:
            return daemon_result
        
        # Check if wallet RPC is already running
        if is_wallet_rpc_running():
            wallet_rpc_result = {"status": "Wallet RPC already running"}
        else:
            wallet_rpc_result = start_monero_wallet_rpc()
        
        return {
            "daemon": daemon_result,
            "wallet_rpc": wallet_rpc_result
        }
    except Exception as e:
        return {"error": str(e)}
