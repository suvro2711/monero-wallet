from fastapi import APIRouter
from fastapi.responses import JSONResponse
import psutil
import os
import signal

router = APIRouter()

# List processes related to monero
@router.get("/processes")
def list_processes():
    results = []
    for proc in psutil.process_iter(['pid', 'name', 'cmdline', 'username']):
        try:
            info = proc.info
            name = info.get('name') or ''
            cmdline = ' '.join(info.get('cmdline') or [])
            if any(x in name or x in cmdline for x in ['monero-wallet-rpc', 'monerod', 'monero-wallet-cli']):
                results.append({
                    'pid': info.get('pid'),
                    'name': name,
                    'cmdline': cmdline,
                    'username': info.get('username')
                })
        except (psutil.NoSuchProcess, psutil.AccessDenied, psutil.ZombieProcess):
            continue
    return {"processes": results}


# Kill all monero-related processes
@router.post("/processes/kill")
def kill_processes():
    targets = []
    for proc in psutil.process_iter(['pid', 'name', 'cmdline', 'username']):
        try:
            info = proc.info
            name = info.get('name') or ''
            cmdline = ' '.join(info.get('cmdline') or [])
            if any(x in name or x in cmdline for x in ['monero-wallet-rpc', 'monerod', 'monero-wallet-cli']):
                targets.append(proc)
        except (psutil.NoSuchProcess, psutil.AccessDenied, psutil.ZombieProcess):
            continue

    results = []
    for proc in targets:
        try:
            pid = proc.pid
            username = proc.username()
            # Try graceful terminate first
            proc.terminate()
            try:
                proc.wait(timeout=5)
                results.append({'pid': pid, 'status': 'terminated'})
                continue
            except psutil.TimeoutExpired:
                # Escalate to kill
                proc.kill()
                try:
                    proc.wait(timeout=5)
                    results.append({'pid': pid, 'status': 'killed'})
                    continue
                except psutil.TimeoutExpired:
                    results.append({'pid': pid, 'status': 'failed', 'reason': 'timeout after kill'})
        except psutil.AccessDenied:
            results.append({'pid': proc.pid, 'status': 'failed', 'reason': 'access denied'})
        except psutil.NoSuchProcess:
            results.append({'pid': proc.pid, 'status': 'no such process'})
        except Exception as e:
            results.append({'pid': getattr(proc, 'pid', None), 'status': 'error', 'reason': str(e)})

    return JSONResponse(status_code=200, content={'results': results})


# Kill a specific process by pid
@router.post("/processes/kill/{pid}")
def kill_process(pid: int):
    try:
        proc = psutil.Process(pid)
    except psutil.NoSuchProcess:
        return JSONResponse(status_code=404, content={'pid': pid, 'status': 'no such process'})
    except psutil.AccessDenied:
        return JSONResponse(status_code=403, content={'pid': pid, 'status': 'access denied'})

    try:
        name = proc.name() or ''
        cmdline = ' '.join(proc.cmdline() or [])
    except (psutil.NoSuchProcess, psutil.AccessDenied):
        return JSONResponse(status_code=404, content={'pid': pid, 'status': 'no such process or access denied'})

    # Optional: only allow killing known monero-related processes. If you want a generic kill, remove this check.
    if not any(x in name or x in cmdline for x in ['monero-wallet-rpc', 'monerod', 'monero-wallet-cli']):
        # Return 400 to avoid accidentally killing unrelated processes
        return JSONResponse(status_code=400, content={'pid': pid, 'status': 'refused', 'reason': 'process not recognized as monero related'})

    try:
        proc.terminate()
        try:
            proc.wait(timeout=5)
            return JSONResponse(status_code=200, content={'pid': pid, 'status': 'terminated'})
        except psutil.TimeoutExpired:
            proc.kill()
            try:
                proc.wait(timeout=5)
                return JSONResponse(status_code=200, content={'pid': pid, 'status': 'killed'})
            except psutil.TimeoutExpired:
                return JSONResponse(status_code=500, content={'pid': pid, 'status': 'failed', 'reason': 'timeout after kill'})
    except psutil.AccessDenied:
        return JSONResponse(status_code=403, content={'pid': pid, 'status': 'failed', 'reason': 'access denied'})
    except psutil.NoSuchProcess:
        return JSONResponse(status_code=404, content={'pid': pid, 'status': 'no such process'})
    except Exception as e:
        return JSONResponse(status_code=500, content={'pid': pid, 'status': 'error', 'reason': str(e)})
