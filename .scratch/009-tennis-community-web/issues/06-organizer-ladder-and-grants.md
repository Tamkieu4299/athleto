# 06: Organizer ladder maintenance and grants

**What to build:** Organizers and admins maintain the open season (roster, ratings, withdrawal, open next season) while closed seasons refuse edits. Admins grant and revoke **Organizer** on the club without conferring venue or court powers.

**Blocked by:** 02 — Club ladder domain and seed, 03 — Public standings API

**Status:** resolved

- [x] Organizer or admin can CRUD member fields on the open season and withdraw from open season only
- [x] Opening a new season closes the previous and copies opening ratings per ADR rules
- [x] Court managers and venue owners without organizer grant cannot edit
- [x] Admin can grant/revoke organizer