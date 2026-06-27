"""
Worker entrypoint. Used by the Docker worker containers.

Usage:
    python worker_entrypoint.py match
    python worker_entrypoint.py booking
"""
import asyncio
import logging
import sys

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(name)s %(message)s",
)


def main() -> None:
    if len(sys.argv) < 2 or sys.argv[1] not in ("match", "booking"):
        print("Usage: python worker_entrypoint.py [match|booking]", file=sys.stderr)
        sys.exit(1)

    worker_type = sys.argv[1]

    if worker_type == "match":
        from app.workers.match_registration_worker import MatchRegistrationWorker
        worker = MatchRegistrationWorker()
    else:
        from app.workers.venue_booking_worker import VenueBookingWorker
        worker = VenueBookingWorker()

    asyncio.run(worker.run())


if __name__ == "__main__":
    main()
