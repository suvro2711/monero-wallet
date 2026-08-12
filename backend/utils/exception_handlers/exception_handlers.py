from fastapi import Request, HTTPException
from fastapi.responses import JSONResponse
from fastapi.exceptions import RequestValidationError
import traceback
from .exception_handler_utils import handle_rpc_connection_error
from .exception_handler_constants import ExceptionPatterns

async def http_exception_handler(request: Request, exc: HTTPException):
    return JSONResponse(
        status_code=exc.status_code,
        content={"detail": exc.detail},
    )

async def validation_exception_handler(request: Request, exc: RequestValidationError):
    return JSONResponse(
        status_code=422,
        content={"detail": exc.errors()},
    )

async def global_exception_handler(request: Request, exc: Exception):
    error_str = str(exc)
    # Check for HTTPConnectionPool error
    if ExceptionPatterns.MONERO_WALLET_RPC_CONNECTION in error_str:
        recovery_status = handle_rpc_connection_error()
        return JSONResponse(
            status_code=503,
            content={
                "detail": "monero-wallet-rpc or daemon was not running. Attempted to start them.",
                **recovery_status,
                "original_error": error_str
            },
        )
    # Default global handler
    return JSONResponse(
        status_code=500,
        content={"detail": "An unexpected error occurred.", "error": error_str, "trace": traceback.format_exc()},
    )

