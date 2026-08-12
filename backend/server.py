from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from routes.monero_wallet_rpc import router as monero_wallet_rpc_router
# from routes.daemon import router as daemon_router
from routes.wallet_routes import router as wallet_router
from routes.process_routes import router as process_router
from utils.exception_handlers.exception_handlers import global_exception_handler

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.add_exception_handler(Exception, global_exception_handler)

app.include_router(monero_wallet_rpc_router)
# app.include_router(daemon_router)
app.include_router(wallet_router)
app.include_router(process_router)