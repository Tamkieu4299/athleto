# Tennis community constitution

## Product

- One **Club** public site: standings, members, claims, notice first; tournaments and media later.
- **Desktop-first** responsive web in `webapp/`; native app is out of scope until the web exists.
- Domain language lives in `GLOSSARY.md` and `docs/adr/`.

## Engineering

- **Backend:** Python, FastAPI, Docker for local API (`LIGHT_STACK` / in-memory ladder for Phase 1).
- **Frontend:** React, TypeScript, Vite, Tailwind in `webapp/`.
- Prefer vertical slices tied to `specs/tennis-community-web/` and checklists there.

## Quality

- New ladder behavior MUST match the active spec and ADRs (one open season, organizer-assigned ratings, claim rules, privacy on member pages).
- Tests for ranking and search rules SHOULD live beside the club service.