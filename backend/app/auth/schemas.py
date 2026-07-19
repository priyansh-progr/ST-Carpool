from pydantic import BaseModel
from pydantic import EmailStr
from typing import Optional
from pydantic import Field


class SendOtpRequest(BaseModel):
    email: EmailStr


class VerifyOtpRequest(BaseModel):
    email: EmailStr
    otp: str


class SetPasswordRequest(BaseModel):
    email: EmailStr
    password: str


class VehicleRequest(BaseModel):
    vehicle_number: str
    vehicle_name: str
    vehicle_type: str
    vehicle_color: str
    max_seats: int


class CompleteProfileRequest(BaseModel):
    email: EmailStr
    first_name: str
    last_name: str
    department: str
    gender: Optional[str] = None
    phone_number: Optional[str] = None
    profile_photo: Optional[str] = None
    vehicles: list[VehicleRequest] = Field(default_factory=list)


class LoginRequest(BaseModel):
    email: EmailStr
    password: str


class TokenResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str
    user_id: int
    first_name: str | None = None
    last_name: str | None = None
    email: EmailStr
    is_verified: bool
    profile_completed: bool
