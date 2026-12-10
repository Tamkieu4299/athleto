# 01: Community webapp shell

**What to build:** The community site boots in the browser with routing, API access, responsive chrome, and Vietnamese/English strings. A signed-out visitor sees a real layout (header/footer) and can reach the standings route; sign-in reuses the existing account login.

**Blocked by:** None (can start immediately).

**Status:** resolved

- [x] Dev server builds and loads `/` with shared layout
- [x] React Router serves `/` and `/members/:id` placeholders wired to the API base URL
- [x] TanStack Query and Tailwind match the plan’s stack
- [x] Default UI language is Vietnamese with English available