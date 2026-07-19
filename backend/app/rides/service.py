from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.future import select
from sqlalchemy import and_, desc
from datetime import date

# Core SQLAlchemy Models Mapping Imports
from app.rides.models import Ride, RideRequest
from app.rides.schemas import RideCreate, RideRequestCreate


class RideService:

    # ==========================================================================
    #                                 RIDES
    # ==========================================================================

    @staticmethod
    async def create_ride(db: AsyncSession, ride_dto: RideCreate) -> Ride:
        """
        Ride data database me permanently save karega. Status relies on server_default.
        """
        new_ride = Ride(**ride_dto.model_dump())

        db.add(new_ride)
        await db.commit()
        await db.refresh(new_ride)
        return new_ride

    @staticmethod
    async def get_all_active_rides(db: AsyncSession) -> list[Ride]:
        """
        Find Ride screen khulte hi saari active aur scheduled rides dikhane ke liye.
        (Bina kisi strict search filter ke default view)
        Added sorting: chronologically ordered by date and time.
        """
        query = (
            select(Ride)
            .where(and_(Ride.status == "SCHEDULED", Ride.available_seats > 0))
            .order_by(Ride.scheduled_date, Ride.scheduled_time)
        )
        result = await db.execute(query)
        return result.scalars().all()

    @staticmethod
    async def search_rides(
        db: AsyncSession,
        pickup: str | None = None,
        destination: str | None = None,
        target_date: date | None = None,
    ) -> list[Ride]:
        """
        Find Ride screen filters ke basis par entries query karega.
        Indentation error fixed. Optional handling added for better flexibility.
        """
        query = select(Ride).where(
            and_(
                Ride.status == "SCHEDULED",
                Ride.available_seats > 0,
            )
        )

        # Filters tabhi apply honge agar frontend se provide kiye gaye hain
        if pickup:
            query = query.where(Ride.pickup_address.ilike(f"%{pickup}%"))

        if destination:
            query = query.where(Ride.destination_address.ilike(f"%{destination}%"))

        if target_date is not None:
            query = query.where(Ride.scheduled_date == target_date)

        # Added sorting: sequential time based ordering
        query = query.order_by(Ride.scheduled_date, Ride.scheduled_time)

        result = await db.execute(query)
        return result.scalars().all()

    @staticmethod
    async def get_ride_by_id(db: AsyncSession, ride_id: int) -> Ride | None:
        """
        Primary key data mapping extraction tool.
        """
        query = select(Ride).where(Ride.id == ride_id)
        result = await db.execute(query)
        return result.scalar_one_or_none()

    @staticmethod
    async def update_available_seats(
        db: AsyncSession, ride_id: int, seats_change: int
    ) -> Ride | None:
        """
        Logical state adjustment tool. (No DB commit here - Relying on single unit calling scope)
        """
        ride = await RideService.get_ride_by_id(db, ride_id)
        if not ride:
            return None

        updated_seats = ride.available_seats + seats_change
        if updated_seats < 0:
            return None

        ride.available_seats = updated_seats
        return ride

    # ==========================================================================
    #                            RIDE REQUESTS
    # ==========================================================================

    @staticmethod
    async def check_duplicate_request(
        db: AsyncSession, ride_id: int, passenger_id: int
    ) -> bool:
        """
        Database uniqueness redundancy verification.
        """
        query = select(RideRequest).where(
            and_(
                RideRequest.ride_id == ride_id, RideRequest.passenger_id == passenger_id
            )
        )
        result = await db.execute(query)
        return result.scalar_one_or_none() is not None

    @staticmethod
    async def get_request_by_id(
        db: AsyncSession, request_id: int
    ) -> RideRequest | None:
        """
        Request ID base context lookup validation pipeline helper.
        """
        query = select(RideRequest).where(RideRequest.id == request_id)
        result = await db.execute(query)
        return result.scalar_one_or_none()

    @staticmethod
    async def create_ride_request(
        db: AsyncSession, request_dto: RideRequestCreate
    ) -> RideRequest | None:
        """
        Validates allocations state and writes an atomic transaction to memory.
        """
        is_duplicate = await RideService.check_duplicate_request(
            db, request_dto.ride_id, request_dto.passenger_id
        )
        if is_duplicate:
            return None

        ride = await RideService.get_ride_by_id(db, request_dto.ride_id)
        if not ride or ride.available_seats <= 0:
            return None

        new_request = RideRequest(**request_dto.model_dump())

        # Guarded safe state execution for auto-approval workflow handling
        if ride.auto_accept:
            new_request.status = "ACCEPTED"
            seats_updated = await RideService.update_available_seats(
                db, request_dto.ride_id, -1
            )
            if not seats_updated:
                return None
        else:
            new_request.status = "PENDING"

        db.add(new_request)
        await db.commit()
        await db.refresh(new_request)
        return new_request

    @staticmethod
    async def get_driver_requests(
        db: AsyncSession, driver_id: int
    ) -> list[RideRequest]:
        """
        Pending incoming car owner alerts interface data array retrieval.
        """
        query = select(RideRequest).where(
            and_(RideRequest.driver_id == driver_id, RideRequest.status == "PENDING")
        )
        result = await db.execute(query)
        return result.scalars().all()

    @staticmethod
    async def get_passenger_requests(
        db: AsyncSession, passenger_id: int
    ) -> list[RideRequest]:
        """
        Co-Rider logging track list dataset parameters context load.
        """
        query = select(RideRequest).where(RideRequest.passenger_id == passenger_id)
        result = await db.execute(query)
        return result.scalars().all()

    @staticmethod
    async def accept_request(db: AsyncSession, request_id: int) -> RideRequest | None:
        """
        Atomic commit point for request approval execution with strict state dependency order.
        """
        ride_req = await RideService.get_request_by_id(db, request_id)
        if not ride_req or ride_req.status != "PENDING":
            return None

        # Safer Execution Order: Adjust internal memory metrics first before shifting status markers
        seats_updated = await RideService.update_available_seats(
            db, ride_req.ride_id, -1
        )
        if not seats_updated:
            return None

        ride_req.status = "ACCEPTED"

        await db.commit()
        await db.refresh(ride_req)
        return ride_req

    @staticmethod
    async def reject_request(db: AsyncSession, request_id: int) -> RideRequest | None:
        """
        Atomic commit point for request rejection.
        """
        ride_req = await RideService.get_request_by_id(db, request_id)
        if not ride_req or ride_req.status != "PENDING":
            return None

        ride_req.status = "REJECTED"
        await db.commit()
        await db.refresh(ride_req)
        return ride_req
