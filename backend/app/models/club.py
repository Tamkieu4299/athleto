from __future__ import annotations

from enum import Enum


class MemberGender(str, Enum):
    male = "male"
    female = "female"
    unspecified = "unspecified"


class SeasonStatus(str, Enum):
    open = "open"
    closed = "closed"


class ClaimStatus(str, Enum):
    pending = "pending"
    accepted = "accepted"
    refused = "refused"