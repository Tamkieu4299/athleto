from __future__ import annotations

from datetime import datetime, timedelta

from app.core.exceptions import NotFoundError
from app.core.store import store

DAY_MAP = {
    0: "mon",
    1: "tue",
    2: "wed",
    3: "thu",
    4: "fri",
    5: "sat",
    6: "sun",
}


class AvailabilityService:
    def get_availability(self, court_id: str, date_str: str) -> dict:
        if court_id not in store.courts:
            raise NotFoundError("Court not found")

        court = store.courts[court_id]
        slot_minutes = court.get("booking_slot_minutes", 60)
        opening_hours = court.get("opening_hours", {})

        date = datetime.strptime(date_str, "%Y-%m-%d")
        day_key = DAY_MAP[date.weekday()]

        day_schedule = opening_hours.get(day_key)
        if not day_schedule or day_schedule.get("closed"):
            return {
                "court_id": court_id,
                "date": date_str,
                "slot_minutes": slot_minutes,
                "slots": [],
            }

        open_time = day_schedule.get("open", "08:00")
        close_time = day_schedule.get("close", "22:00")

        open_h, open_m = map(int, open_time.split(":"))
        close_h, close_m = map(int, close_time.split(":"))

        slots = []
        current = date.replace(hour=open_h, minute=open_m, second=0, microsecond=0)
        end_of_day = date.replace(hour=close_h, minute=close_m, second=0, microsecond=0)

        booked_slots = self._get_booked_slots(court_id, date_str)
        blocked_slots = self._get_blocked_slots(court_id, date_str)

        while current < end_of_day:
            slot_end = current + timedelta(minutes=slot_minutes)
            if slot_end > end_of_day:
                break

            slot_info = {
                "start": current.strftime("%H:%M"),
                "end": slot_end.strftime("%H:%M"),
                "status": "available",
                "booking_id": None,
                "reason": None,
            }

            for booking in booked_slots:
                b_start = booking["start_time"]
                b_end = booking["end_time"]
                if hasattr(b_start, "strftime"):
                    b_start = b_start.strftime("%H:%M")
                if hasattr(b_end, "strftime"):
                    b_end = b_end.strftime("%H:%M")
                if b_start < slot_end.strftime("%H:%M") and b_end > current.strftime("%H:%M"):
                    slot_info["status"] = "booked"
                    slot_info["booking_id"] = booking.get("id")
                    break

            if slot_info["status"] == "available":
                for block in blocked_slots:
                    bl_start = block["start_time"]
                    bl_end = block["end_time"]
                    if hasattr(bl_start, "isoformat"):
                        bl_start = bl_start.isoformat()
                    if hasattr(bl_end, "isoformat"):
                        bl_end = bl_end.isoformat()
                    bl_start_hm = bl_start[11:16] if len(bl_start) > 16 else bl_start
                    bl_end_hm = bl_end[11:16] if len(bl_end) > 16 else bl_end
                    if bl_start_hm < slot_end.strftime("%H:%M") and bl_end_hm > current.strftime("%H:%M"):
                        slot_info["status"] = "blocked"
                        slot_info["reason"] = block.get("reason")
                        break

            slots.append(slot_info)
            current = slot_end

        return {
            "court_id": court_id,
            "date": date_str,
            "slot_minutes": slot_minutes,
            "slots": slots,
        }

    def _get_booked_slots(self, court_id: str, date_str: str) -> list[dict]:
        return [
            b for b in store.bookings.values()
            if b.get("court_id") == court_id
            and b.get("status") in ("confirmed", "pending")
            and str(b.get("start_time", ""))[:10] == date_str
        ]

    def _get_blocked_slots(self, court_id: str, date_str: str) -> list[dict]:
        return [
            b for b in store.court_blocks.values()
            if b.get("court_id") == court_id
            and str(b.get("start_time", ""))[:10] == date_str
        ]
