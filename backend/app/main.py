from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.database import Base, engine

# Auth
from app.auth import models as auth_models
from app.auth.router import router as auth_router

# Rides
from app.rides import models as ride_models
from app.rides.router import router as rides_router

# 1. FastAPI app create with full Swagger Docs Metadata
app = FastAPI(
    title="Enterprise Carpool Engine",
    description="Backend APIs for ST Carpool Platform",
    version="1.0.0",
)

# 2. CORS Middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# 3. Startup Event
@app.on_event("startup")
async def startup():
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)


# 4. Auth Router Include
app.include_router(auth_router)

# 5. Rides Router Include
app.include_router(rides_router)


# 6. Root API
@app.get("/")
async def root():
    return {"message": "Backend Microservice Cluster Operational"}


# 7. Health API (With strict real-time Database connectivity check)
@app.get("/health")
async def health():
    async with engine.begin():
        pass

    return {"status": "healthy", "database": "connected"}
