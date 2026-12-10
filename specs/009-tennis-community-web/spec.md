# Feature Specification: Club ladder

**Feature Branch**: `009-tennis-community-web`

**Created**: 2026-12-10

**Status**: Draft

**Input**: User description: "A public website for one tennis club: seasonal standings, member pages, claims, and a club notice. Laptop layout first, usable in a phone browser. Tournaments and later club life are out of this spec."

## User Scenarios & Testing *(mandatory)*

### User Story 1 — Anyone reads the standings (Priority: P1)

As a visitor, I can open the club site and see who stands where this season, without signing in, so I can follow the ladder the way the club already talks about it.

**Why this priority**: The standings are the reason the site exists. A member page with no ladder is not this product.

**Independent Test**: With a seeded open season, a visitor who is signed out can see the podium, filter and sort the list, switch to a closed season, and search for a name with or without Vietnamese diacritics.

**Acceptance Scenarios**:

1. **Given** an open season with rated members, **When** a signed-out visitor opens the site, **Then** they see that season's standings, the count of members in the current result, a podium of every member whose rank is 1, 2, or 3, and the member list.
2. **Given** two members with the same club rating, **When** the visitor views the standings, **Then** those members share one rank, the next rank skips the tied places, and the tie is ordered by name.
3. **Given** a member with no club rating for the season, **When** the visitor views the standings, **Then** that member is absent from the list and the podium.
4. **Given** a member withdrawn from the open season, **When** the visitor views the open standings, **Then** that member is absent. **Given** a closed season that still contains them, **When** the visitor switches to that season, **Then** they appear with the rating and rank that season closed with.
5. **Given** the standings, **When** the visitor filters by male or female, a group, veteran status, an inclusive rating minimum and maximum, or "moved only", **Then** the list, the count, and the podium show only the members who match.
6. **Given** a member whose gender is unspecified, **When** the visitor filters to male or to female, **Then** that member is excluded, and they remain on the unfiltered list.
7. **Given** standings sorted by largest rise or largest fall, **When** a member has no opening rating, **Then** that member is not "moved", is excluded from "moved only", and sorts after members who have an opening rating.
8. **Given** a name or a group short code, **When** the visitor searches with or without Vietnamese diacritics, **Then** the matching members appear.
9. **Given** a closed season, **When** the visitor selects it, **Then** they see that season's standings as they were when it closed.
10. **Given** a phone-width browser, **When** the visitor opens the standings, **Then** the same season, filters, podium, and members are available, with the filters behind one control and the members stacked.

---

### User Story 2 — Anyone opens a member (Priority: P1)

As a visitor, I can open a person on the roster and see their public club identity and their rating in each season, so a shared link answers "who is this and where do they stand?"

**Why this priority**: The standings are a list. The member page is what people share.

**Independent Test**: A signed-out visitor opens a member, including one with no rating and one with an accepted claim, and sees only the public fields.

**Acceptance Scenarios**:

1. **Given** a member, **When** a visitor opens their page, **Then** they see the roster name, group, gender, veteran status, and the club rating for each season.
2. **Given** a member with an accepted claim, **When** a visitor opens the page, **Then** they also see that user's avatar. The roster name does not change to the account's profile name, and the profile bio is absent.
3. **Given** any member, **When** a visitor opens the page, **Then** the birth year, phone number, and home details are absent. Veteran status is shown without the birth year.
4. **Given** a member with no club rating for the open season, **When** a visitor opens the page, **Then** the page still exists.
5. **Given** this spec, **When** a visitor opens a member, **Then** they do not see matches, photos, or head-to-head results.

---

### User Story 3 — An organizer keeps the open season (Priority: P1)

As an organizer, I can enter the roster and the numbers the club has agreed, and I can open the next season without rewriting the one people already shared.

**Why this priority**: Nothing in the stories above appears until an organizer puts members and ratings on the open season.

**Independent Test**: An organizer adds a member, sets a rating, withdraws someone, and opens a new season. A visitor then sees the new standings, and the previous season is unchanged.

**Acceptance Scenarios**:

1. **Given** an organizer, **When** they add or edit a member on the open season, **Then** they can set the roster name, gender (male, female, or unspecified), birth year, group, and club rating.
2. **Given** an organizer assigning the first club rating to a member with no opening rating, **When** a visitor views the standings, **Then** that member appears, and the assignment does not count as movement.
3. **Given** an organizer, **When** they change a club rating on the open season, **Then** the rank, podium, and movement update from that number. A match result cannot be the thing that changes it, because this spec has no matches.
4. **Given** an organizer, **When** they withdraw a member from the open season, **Then** the member leaves the open standings and remains on closed seasons.
5. **Given** a closed season, **When** an organizer tries to change its ratings or roster, **Then** the season stays as it closed.
6. **Given** an open season, **When** an organizer opens the next season, **Then** the previous season closes, each member's opening rating is copied from the club rating they held at the close, and a member who had none starts with an empty opening rating.
7. **Given** the club's first season, **When** it is opened, **Then** every opening rating is empty until an organizer assigns a club rating.
8. **Given** an admin who has not been granted organizer, **When** they edit the open season, **Then** they can do the same work as an organizer.

---

### User Story 4 — A user claims a member (Priority: P2)

As a user, I can ask to be linked to the roster row that is me, and the link appears only after an organizer agrees, so the public ladder cannot be taken over by whoever signs up first.

**Why this priority**: The ladder is already useful without claims. Claims add identity without blocking the public site.

**Independent Test**: Two users ask for members, an organizer accepts one and refuses one, and only the accepted link shows an avatar.

**Acceptance Scenarios**:

1. **Given** a signed-in user and a member with no claim waiting and no accepted claim, **When** the user submits a claim, **Then** the claim waits. The public page does not show the user's avatar yet.
2. **Given** a waiting claim, **When** an organizer accepts it, **Then** that user is linked to that member, and the public page may show the user's avatar under the roster name.
3. **Given** a waiting claim, **When** an organizer refuses it, **Then** no link is made, and another user may ask for that member.
4. **Given** a member with a claim already waiting, **When** another user tries to claim them, **Then** the new claim is refused until the waiting one is accepted or refused.
5. **Given** a user who already has an accepted claim, **When** they try to claim a second member, **Then** the claim is refused.
6. **Given** a member who already has an accepted claim, **When** anyone tries to claim them, **Then** the claim is refused.
7. **Given** a signed-out visitor, **When** they try to claim a member, **Then** they are asked to sign in first. Reading the standings does not require an account.

---

### User Story 5 — The club shows one notice (Priority: P2)

As a visitor, I see the club's current announcement, and I can hide it until the club changes it. As an organizer, I replace that announcement rather than stacking a second one.

**Why this priority**: The notice is how the club speaks on the same page as the ladder. The ladder still works with no notice.

**Independent Test**: An organizer publishes a notice, a visitor dismisses it, the organizer replaces the text, and the notice shows again.

**Acceptance Scenarios**:

1. **Given** a notice, **When** a visitor opens the standings, **Then** the notice is shown above the ladder.
2. **Given** a visitor dismisses the notice, **When** they return in the same browser, **Then** it stays hidden.
3. **Given** a dismissed notice, **When** an organizer replaces its text, **Then** the notice shows again for that browser.
4. **Given** no notice, **When** a visitor opens the standings, **Then** no announcement bar is shown.
5. **Given** an existing notice, **When** an organizer publishes another, **Then** the new text replaces the old one. The site does not show two notices.

---

### User Story 6 — An admin appoints an organizer (Priority: P2)

As an admin, I can trust a user to keep this club's ladder, without making them a venue owner or a court manager.

**Why this priority**: Someone must be allowed to do story 3. Appointing them is separate from editing the ladder.

**Independent Test**: An admin grants organizer to a signed-in user, and that user can edit the open season. A court manager without the grant cannot.

**Acceptance Scenarios**:

1. **Given** an admin, **When** they grant organizer to a user, **Then** that user can maintain the open season, accept or refuse claims, and replace the notice.
2. **Given** an admin, **When** they revoke organizer, **Then** that user can no longer do that work.
3. **Given** a court manager or venue owner who is not an organizer and not an admin, **When** they try to edit the ladder, **Then** they cannot.

---

### Edge Cases

- A brand-new member has no opening rating. The first number an organizer types puts them on the standings and does not count as a rise.
- Two members rise by the same amount. Name breaks the tie, after the shared movement.
- A rating-band filter is inclusive of both ends. A member with no club rating is already off the standings, so the band does not bring them back.
- "Moved only" on a closed season compares that season's final club rating with the opening rating it was given.
- Opening the next season while claims are waiting does not move or cancel those claims. A claim is about the member, not the season.
- Withdrawing a member does not delete the member page and does not remove an accepted claim.
- The podium can hold more than three people when ranks 1, 2, or 3 are tied.
- Search for a group matches its name or its short code, including when the query omits diacritics.
- A visitor who dismissed the notice in one browser still sees it in another browser.
- The first season has no previous season to copy. Every opening rating starts empty.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The site MUST serve one club. Public pages MUST NOT ask the visitor to pick a club.
- **FR-002**: A visitor who is signed out MUST be able to read the standings and any member page.
- **FR-003**: The standings MUST list only members who have a club rating for the selected season and who have not been withdrawn from it.
- **FR-004**: Rank MUST be ordered by club rating. Members with the same club rating MUST share one rank, and the next rank MUST skip the tied places. Ties MUST be ordered by name.
- **FR-005**: The podium MUST include every member on the current result whose rank is 1, 2, or 3, and MUST show how many members are in that result.
- **FR-006**: The standings MUST filter by season, gender, group, veteran, an inclusive club-rating minimum and maximum, search, and moved-only.
- **FR-007**: Search MUST treat Vietnamese letters with and without diacritics as the same, and MUST match a group by its name or its short code.
- **FR-008**: The standings MUST sort by rank, by name, by largest rise, or by largest fall. Rise and fall MUST be the movement. A tie on the chosen sort MUST break by name.
- **FR-009**: A member whose opening rating is empty MUST have no movement, MUST be excluded from moved-only, and MUST sort after members who have an opening rating on rise and fall sorts.
- **FR-010**: Gender MUST be male, female, or unspecified. A male or female filter MUST exclude unspecified members.
- **FR-011**: A public member MUST show roster name, group, gender, veteran status, and club rating per season. It MUST hide birth year, phone number, and home details. Veteran status MUST be derived from birth year without showing that year.
- **FR-012**: An accepted claim MAY show the user's avatar on the member page. It MUST NOT replace the roster name and MUST NOT show the profile bio.
- **FR-013**: This spec's member page MUST NOT show matches, albums, or head-to-head results.
- **FR-014**: An organizer MUST be able to set a member's roster name, gender, birth year, group, and club rating, and MUST be able to withdraw that member from the open season only.
- **FR-015**: A club rating MUST change only when an organizer or an admin sets it. This spec MUST NOT change a club rating from a match.
- **FR-016**: The club MUST have at most one open season. Opening a season MUST close the previous one and copy each member's closing club rating into the new opening rating. A member with no closing rating MUST start the new season with an empty opening rating.
- **FR-017**: A closed season MUST remain readable, including its standings and per-season ratings, and MUST refuse edits to ratings and roster.
- **FR-018**: A claim MUST link a user to a member only after an organizer or an admin accepts it. A user MUST have at most one accepted claim. A member MUST have at most one claim waiting, and MUST NOT receive another claim while one is waiting or after one is accepted.
- **FR-019**: The club MUST show at most one notice. An organizer or an admin replaces it. Dismissing it MUST hide it in that browser until the notice text changes.
- **FR-020**: An admin MUST be able to grant and revoke organizer for this club. Organizer MUST NOT confer venue-owner or court-manager powers, and those roles MUST NOT confer organizer.
- **FR-021**: An admin MUST be able to maintain the open season, decide claims, and replace the notice without a separate organizer grant.
- **FR-022**: The same standings, member, claim, and notice tasks MUST be completable in a laptop-width browser and a phone-width browser. On a narrow screen the standings filters MUST sit behind one control.
- **FR-023**: The site's default language MUST be Vietnamese. The same screens MUST have English strings available.

### Key Entities *(include if feature involves data)*

- **Club**: The one community this site serves. It has seasons, members, groups, and one notice.
- **Season**: A named period with one club rating per member. One season is open. A closed season keeps the ratings it closed with.
- **Member**: A roster person. They may exist before any user is linked. Public name is the roster name.
- **Club rating**: The integer an organizer assigns a member for one season.
- **Opening rating**: The club rating copied in when a season opens. Empty when there was nothing to copy.
- **Movement**: Current club rating minus opening rating. Empty when the opening rating is empty.
- **Rank**: Place on a season's standings. Shared by equal club ratings.
- **Group**: A named subset of members, with an optional short code. A member belongs to at most one group.
- **Gender**: Male, female, or unspecified.
- **Veteran**: The public consequence of a member's birth year. The year itself is not public.
- **Claim**: A user's request to be one member. An organizer's acceptance creates the only link. One accepted claim per user and per member.
- **Notice**: The single announcement the club is currently showing.
- **Organizer**: A trust an admin grants on this club. It is not a venue or court role.
- **User**: An account that can sign in. Distinct from a member until a claim is accepted.
- **Admin**: An account with control across the product, including this club's organizer work.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A signed-out visitor can open the standings and identify the members ranked 1, 2, and 3 for the open season in a single view.
- **SC-002**: A visitor can search a 500-member roster by name, with or without diacritics, and see the matching members without leaving the standings.
- **SC-003**: For any tied club rating, the shared rank and the skipped following rank match on the standings and on each of those members' pages.
- **SC-004**: A member with no club rating for the selected season is absent from that season's standings and still has a page a visitor can open.
- **SC-005**: After an organizer opens a new season, every copied opening rating matches the previous season's closing club rating, and the previous season's standings are unchanged.
- **SC-006**: A claim shows no public avatar until an organizer accepts it, and a second user cannot become the same member.
- **SC-007**: On a public member page, a reviewer can confirm that birth year, phone number, and home details are not present.
- **SC-008**: A visitor can complete standings search, open a member, and dismiss the notice on a phone-width browser and on a laptop-width browser.

## Assumptions

- Sign-in uses the accounts the product already has. This spec does not add a new way to register.
- The club's display name, and the birth year from which veteran status starts, are configured for this one club before launch.
- A group may have a short code. Search uses it when it is present.
- "Name" order uses Vietnamese alphabetical order so the order of a tie stays put.
- Later work, not this spec, covers tournaments, draws, fees, matches, stories, albums, sponsors, standings export, head-to-head, friendlies, the feed, messages, posters, and livestream.
- Venue, court, and booking management stay with the people who already run them. This spec does not change that product.
- The native app is out of this spec. Phone support here means a phone browser on the same site.
