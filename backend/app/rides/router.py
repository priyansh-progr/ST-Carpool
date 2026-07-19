from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from datetime import date

from app.database import get_db
from app.rides.service import RideService
from app.rides.schemas import (
    RideCreate,
    RideResponse,
    RideRequestCreate,
    RideRequestUpdate,
    RideRequestResponse,
)

router = APIRouter(prefix="/rides", tags=["Rides"])


# ==========================================
#                  RIDES
# ==========================================


@router.post(
    "/create", response_model=RideResponse, status_code=status.HTTP_201_CREATED
)
async def create_ride(ride_dto: RideCreate, db: AsyncSession = Depends(get_db)):
    """
    Rider creates a carpool offer. Saves to database via Service Layer.
    """
    ride = await RideService.create_ride(db, ride_dto)
    if not ride:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Failed to create ride offer.",
        )
    return ride


@router.get(
    "/search", response_model=list[RideResponse], status_code=status.HTTP_200_OK
)
from typing import Optional

async def search_rides(
    pickup: str,
    destination: str,
    target_date: Optional[date] = None,
    db: AsyncSession = Depends(get_db),
):
    return await RideService.search_rides(
        db,
        pickup,
        destination,
        target_date,
    )


@router.get("/{ride_id}", response_model=RideResponse, status_code=status.HTTP_200_OK)
async def get_ride_by_id(ride_id: int, db: AsyncSession = Depends(get_db)):
    """
    Fetch comprehensive meta configuration logs against a specific ride allocation token.
    """
    ride = await RideService.get_ride_by_id(db, ride_id)
    if not ride:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Requested ride record not found.",
        )
    return ride


# ==========================================
#              RIDE REQUESTS
# ==========================================


@router.post(
    "/request", response_model=RideRequestResponse, status_code=status.HTTP_201_CREATED
)
async def create_ride_request(
    request_dto: RideRequestCreate, db: AsyncSession = Depends(get_db)
):
    """
    Passenger books a slot. Checks capacity constraints automatically inside service loop.
    """
    request_log = await RideService.create_ride_request(db, request_dto)
    if not request_log:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Cannot request ride. Check duplicate bounds, missing record or full inventory seats.",
        )
    return request_log


@router.get(
    "/driver/requests",
    response_model=list[RideRequestResponse],
    status_code=status.HTTP_200_OK,
)
async def get_driver_requests(driver_id: int, db: AsyncSession = Depends(get_db)):
    """
    Rider opens Alerts screen to check live pending allocation request rows.
    """
    return await RideService.get_driver_requests(db, driver_id)


@router.get(
    "/passenger/requests",
    response_model=list[RideRequestResponse],
    status_code=status.HTTP_200_OK,
)
async def get_passenger_requests(passenger_id: int, db: AsyncSession = Depends(get_db)):
    """
    Co-Rider tracks history logs and status timelines inside private dashboard profile panels.
    """
    return await RideService.get_passenger_requests(db, passenger_id)


@router.put(
    "/request/accept",
    response_model=RideRequestResponse,
    status_code=status.HTTP_200_OK,
)
async def accept_request(body: RideRequestUpdate, db: AsyncSession = Depends(get_db)):
    """
    Rider approves allocation pipeline ticket. Depletes inventory seats capacity.
    """
    approved_request = await RideService.accept_request(db, body.request_id)
    if not approved_request:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Unable to accept request. Target is closed or inventory allocation exhaustion error.",
        )
    return approved_request


@router.put(
    "/request/reject",
    response_model=RideRequestResponse,
    status_code=status.HTTP_200_OK,
)
async def reject_request(body: RideRequestUpdate, db: AsyncSession = Depends(get_db)):
    """
    Rider declines allocation transaction request logging entries.
    """
    declined_request = await RideService.reject_request(db, body.request_id)
    if not declined_request:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Unable to reject request. Target missing or life-cycle state expired.",
        )
    return declined_request
