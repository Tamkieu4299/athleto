# 03: Public standings API

**What to build:** Anyone can request seasons and standings for a chosen season with rank (ties and skips), podium, movement, filters, sorts, and Vietnamese diacritic-insensitive search — no sign-in.

**Blocked by:** 02 — Club ladder domain and seed

**Status:** resolved

- [x] List seasons including which is open
- [x] Standings omit members without a club rating or withdrawn from that season
- [x] Shared ranks, movement rules, and moved-only match the ladder spec rules
- [x] Automated tests cover ties, movement with empty opening rating, and diacritic search