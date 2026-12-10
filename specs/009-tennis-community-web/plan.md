# Plan: Tennis community web

**Date**: 2026-12-10

**Glossary**: [GLOSSARY.md](../../GLOSSARY.md)

**Decisions**: [docs/adr/](../../docs/adr/)

One responsive website for a single tennis **Club**. Laptop layout is the primary design. A phone browser uses the same pages. The native app is later. The venue dashboard is unchanged ([ADR 0001](../../docs/adr/0001-community-site-beside-the-dashboard.md), [ADR 0007](../../docs/adr/0007-desktop-first-responsive-site.md)).

## What this site is

The **Club** site does two jobs the references split across products:

- Tennis VCP is the product model: a community ladder, groups, a season, finals, and the daily life of one club.
- ATP Tour is the presentation model: scores, a player page, a draw, stories, and a head-to-head.

The site speaks the glossary. Public pages are about **Members**, not accounts. A person already on the roster **Claims** their **Member** when they want an account ([ADR 0005](../../docs/adr/0005-members-can-exist-before-a-user.md)).

## Feature map

| Reference feature | Our term | Phase |
| --- | --- | --- |
| VCP home ladder, season switch, podium, club stats | **Standings** for the current **Season** | 1 |
| Gender, **Group**, **Veteran**, search, sort, rating band, "moved this season" | Filters on **Standings** | 1 |
| Shareable player page | Public **Member** page | 1 |
| "This is me" | **Claim** | 1 |
| Dismissible club announcement | **Notice** | 1 |
| Finals / event hub, categories by rating band, registration | **Tournament**, **Category**, **Registration** | 2 |
| Draw, schedule, live scores | **Draw** and **Match** scores | 2 |
| Entry fee via transfer to organizers | **Fee** paid to the **Organizer** ([ADR 0006](../../docs/adr/0006-organizers-collect-fees.md)) | 2 |
| ATP scores module on the home page | **Matches** in progress | 2 |
| About the club | **Club** story page | 3 |
| Sponsors | **Sponsor** | 3 |
| Photo albums | **Album** | 3 |
| News and recaps | **Story** | 3 |
| Export / print the ladder | **Standings** export | 3 |
| Head-to-head | **Head-to-head** | 3 |
| Partner finder by rating band | Suggested **Members** inside a **Category** | 4 |
| Friendlies | **Friendly** (still a **Session**) | 4 |
| Feed, comments, direct messages | Existing social surfaces, on the web | 4 |
| Referee scoring on a phone browser | **Organizer** updates a **Match** | 4 |
| Result and registration posters | Generated image for a **Member** or **Match** | 5 |
| Multi-angle livestream and point replay | Not part of the roster or the **Draw**. A later add-on | 5 |

Search on the **Standings** folds Vietnamese diacritics. **Group** aliases (a short code and a longer name) match the same **Group**.

## Pages

Same URLs on a laptop and a phone.

| Page | Who |
| --- | --- |
| `/` **Standings**: **Notice**, season hero, stats, podium, filters, **Member** list | Everyone |
| `/members/{id}` **Member**: **Club rating** by **Season**. **Matches** and photos wait for a later spec | Everyone |
| `/tournaments` and `/tournaments/{id}`: **Categories**, **Registration**, schedule, **Draw**, scores | Everyone; register when signed in |
| `/stories` and `/stories/{id}` | Everyone |
| `/albums` and `/albums/{id}` | Everyone |
| `/about`, `/sponsors` | Everyone |
| `/members/{id}/vs/{id}` **Head-to-head** | Everyone |
| Sign in, **Claim**, my **Registrations** | A **User** |
| Edit **Standings**, **Notice**, **Tournament**, **Match** score | An **Organizer** |

Wide screens keep filters beside the table. Narrow screens keep the same filters behind one control and stack the podium, stats, and **Member** rows. A **Draw** is a bracket when there is width, and a round list when there is not.

## How it is built

- The community site lives in `webapp/`, using the same React, TypeScript, and Vite toolchain as `web/dashboard`. Tailwind for layout. React Router for the URLs above. TanStack Query for server data. `mobile/` stays untouched until this site exists.
- The existing FastAPI app gains **Club**, **Season**, **Member**, **Club rating**, **Tournament**, **Category**, **Registration**, **Draw**, and **Match**. Auth, **Profiles**, media uploads, and **Sessions** stay as they are.
- Client-rendered pages first. Share cards for `/` and **Member** URLs can start as per-route meta tags. Server rendering waits until sharing or search requires it.
- Vietnamese is the default language. English strings exist from the first page, even if the first launch only fills in Vietnamese.
- One **Club** is fixed in configuration. Public URLs omit it ([ADR 0002](../../docs/adr/0002-one-club-public-site.md)).

## Ladder spec rules

Accepted for the first spec, which is the ladder only. Later phases stay in this plan and get their own specs.

- An **Organizer** assigns every **Club rating**. A **Match** does not change it ([ADR 0009](../../docs/adr/0009-organizers-assign-club-ratings.md)).
- Opening a **Season** copies each **Member**'s previous **Club rating** into the **Opening rating**. A **Member** with none starts empty ([ADR 0010](../../docs/adr/0010-new-season-copies-club-ratings.md)).
- An empty **Club rating** leaves the **Member** off the **Standings**. The **Member** page still exists.
- An **Organizer** accepts every **Claim**. One accepted **Claim** per **Member** ([ADR 0011](../../docs/adr/0011-organizer-accepts-claims.md)).
- The public name is the roster name. An accepted **Claim** may add the **User**'s avatar ([ADR 0012](../../docs/adr/0012-roster-name-is-the-public-name.md)).
- **Gender** is male, female, or unspecified. The public page shows **Veteran**, and hides the birth year.
- Equal **Club ratings** share one **Rank**. The next **Rank** skips the tied places. Ties sort by name.
- An **Admin** grants **Organizer** on the **Club** ([ADR 0013](../../docs/adr/0013-organizer-is-a-club-grant.md)).
- One **Season** is open. Opening another closes the previous one, which stays visible and read-only ([ADR 0014](../../docs/adr/0014-one-open-season.md)).
- A **User** has one accepted **Claim**. A **Member** has one waiting **Claim** at a time ([ADR 0011](../../docs/adr/0011-organizer-accepts-claims.md)).
- Withdrawal removes a **Member** from the open **Standings** only ([ADR 0015](../../docs/adr/0015-withdrawal-leaves-past-seasons.md)).
- This spec's **Member** page shows roster name, **Group**, **Gender**, **Veteran**, avatar after an accepted **Claim**, and **Club rating** per **Season**. **Matches** wait for a later spec.
- The podium is every **Member** whose **Rank** is 1, 2, or 3.
- **Standings** sort by **Rank**, by name, by largest rise, or by largest fall. Rise and fall are the **Movement**. A **Member** with an empty **Opening rating** has no **Movement**, sorts after **Members** who have one, and is left out of moved-only. A tie on the sort key breaks by name.
- Filters are **Season**, **Gender**, **Group**, **Veteran**, an inclusive **Club rating** minimum and maximum, search, and moved-only. Search folds Vietnamese diacritics and matches a **Group** by its short code or its name. This spec has no histogram.
- An **Organizer** sets a **Member**'s roster name, **Gender**, birth year, **Group**, and **Club rating**, and withdraws them from the open **Season**. An **Admin** can do the same without a separate grant.
- The **Club** shows one **Notice**. Dismissing it hides it in that browser until the **Notice** changes.

## Phases

**Phase 0 — Shell.** App boots, talks to the API, header and footer reflow, sign-in reuses the current account system.

**Phase 1 — The ladder.** **Club**, **Season**, **Members**, **Standings**, filters, **Member** page, **Notice**, **Claim**. This is the site people share.

**Phase 2 — A tournament.** One real **Tournament** can be published, entered, drawn, and scored. Home shows **Matches** in progress when any exist. **Fees** are instructions, not a checkout.

**Phase 3 — The public club.** **Stories**, **Albums**, about, **Sponsors**, **Standings** export, **Head-to-head**.

**Phase 4 — Members on the web.** **Friendlies**, the feed, messages, partner suggestions, and **Organizer** score entry that is usable on a phone.

**Phase 5 — Heavy club tools.** Posters, then livestream. Livestream is last because it is a broadcast product, not a page on the ladder.

## Explicitly unchanged

- Venue, court, and booking management stay on the dashboard.
- **Friendlies** stay **Sessions** ([ADR 0004](../../docs/adr/0004-tournament-matches-are-not-sessions.md)).
- **Club rating** is not XP ([ADR 0003](../../docs/adr/0003-seasonal-club-rating.md)).
- Phone number and home details are not on the public **Member** ([ADR 0008](../../docs/adr/0008-roster-contact-details-stay-private.md)).
- The Flutter app is out of this plan.
