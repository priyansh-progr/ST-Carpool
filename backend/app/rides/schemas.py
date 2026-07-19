from pydantic import BaseModel, Field, ConfigDict, EmailStr
from datetime import date, time, datetime
from typing import Optional

# ==========================================
#          RIDE SCHEMAS (DTOs)
# ==========================================


class RideCreate(BaseModel):
    driver_id: int  # Temporary request body placement for demo verification
    pickup_address: str
    destination_address: str
    pickup_lat: float
    pickup_lng: float
    destination_lat: float
    destination_lng: float
    scheduled_date: date
    scheduled_time: time
    available_seats: int = Field(..., gt=0)
    price: Optional[float] = 0.0
    allowed_delay: Optional[int] = Field(0, ge=0)
    auto_accept: Optional[bool] = False
    is_recurring: Optional[bool] = False


class RideResponse(BaseModel):
    id: int
    driver_id: int
    pickup_address: str
    destination_address: str
    pickup_lat: float
    pickup_lng: float
    destination_lat: float
    destination_lng: float
    scheduled_date: date
    scheduled_time: time
    available_seats: int
    price: float
    allowed_delay: int
    auto_accept: bool
    is_recurring: bool
    status: str
    created_at: datetime
    updated_at: datetime

    model_config = ConfigDict(from_attributes=True)


# ==========================================
#       RIDE REQUEST SCHEMAS (DTOs)
# ==========================================


class RideRequestCreate(BaseModel):
    ride_id: int
    passenger_id: int  # Temporary for demo
    driver_id: int  # Temporary for demo
    message: Optional[str] = None


class RideRequestUpdate(BaseModel):
    request_id: int


class RideRequestResponse(BaseModel):
    id: int
    ride_id: int
    passenger_id: int
    driver_id: int
    message: Optional[str]
    status: str
    requested_at: datetime
    updated_at: datetime

    model_config = ConfigDict(from_attributes=True)
