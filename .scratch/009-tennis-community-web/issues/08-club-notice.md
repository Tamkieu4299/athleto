# 08: Club notice

**What to build:** The club shows at most one **Notice** above the standings; visitors dismiss it per browser until the text changes; organizers replace it rather than stacking.

**Blocked by:** 04 — Standings page, 06 — Organizer ladder maintenance and grants

**Status:** resolved

- [x] Public read returns current notice text and a change token for dismiss logic
- [x] Organizer replace updates the token so dismissed browsers see it again
- [x] No notice when empty