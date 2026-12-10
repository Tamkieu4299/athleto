# 02: Club ladder domain and seed

**What to build:** One **Club** with **Groups**, an open **Season**, seeded **Members**, and seasonal **Club rating** / **Opening rating** data exists in the API layer so demos work without manual setup.

**Blocked by:** None (can start immediately).

**Status:** resolved

- [x] Single club configuration (display name, veteran birth-year rule) with no club picker in URLs
- [x] Groups with optional short codes; members belong to at most one group
- [x] At most one open season; seeded closed season optional for season-switch demos
- [x] Members can have phone/home on the roster record but those fields are not exposed on public reads