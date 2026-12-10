# Athleto

Athleto is a sports social ecosystem for accounts, gatherings, and venues. This language also covers the one tennis **Club** the community site is for.

## People

**User**:
A person with an account who can sign in.
_Avoid_: member, player, account

**Profile**:
The public personal details of one **User**.
_Avoid_: account, member

**Admin**:
A **User** with control across the whole product.
_Avoid_: organizer, court manager

**Organizer**:
A **User** an **Admin** has trusted to maintain the **Club** roster, publish announcements, and run **Tournaments**.
_Avoid_: admin, court manager, venue owner

**Club**:
The single tennis community this site serves. It owns **Members**, **Seasons**, and **Tournaments**.
_Avoid_: workspace, venue, tenant

**Member**:
A person on the **Club** roster. A **Member** may exist before any **User** is linked to them.
_Avoid_: player, athlete, user

**Claim**:
A **User**'s assertion that they are one **Member**. An **Organizer**'s acceptance is what links the two. A **User** has at most one accepted **Claim**. A **Member** has at most one **Claim** waiting.
_Avoid_: signup, registration

## Competition

**Season**:
A named period in which each **Member** has one **Club rating**. One **Season** is open. A closed **Season** keeps the **Club ratings** it had when it closed.
_Avoid_: year (a season may follow the calendar, but the term is the period the **Club** opens)

**Club rating**:
The integer an **Organizer** assigns to one **Member** for one **Season**. A **Match** does not change it.
_Avoid_: XP, rank, points, level

**Opening rating**:
The **Club rating** a **Member** holds when a **Season** opens. It is copied from the end of the previous **Season**, and it is empty when the **Member** had none.
_Avoid_: seed, baseline

**Movement**:
The current **Club rating** minus the **Opening rating**. It is empty when the **Opening rating** is empty.
_Avoid_: delta, form

**Rank**:
A **Member**'s place on the **Standings** for a **Season**, ordered by **Club rating**. **Members** with the same **Club rating** share one **Rank**.
_Avoid_: rating, points

**Gender**:
A **Member** is male, female, or unspecified.
_Avoid_: mixed

**Group**:
A named subset of **Members** used to filter **Standings** and eligibility. A **Member** belongs to at most one **Group**.
_Avoid_: team, building, tower

**Veteran**:
A **Member** whose birth year makes them eligible for veteran filters and **Categories**. The birth year itself is not public. A **Veteran** is not a **Group**.
_Avoid_: senior team

**Standings**:
The ordered **Members** of the **Club** for one **Season** who have a **Club rating** and have not been withdrawn from that **Season**.
_Avoid_: leaderboard, board, rankings

**Tournament**:
An organized competition held by the **Club**, made of **Categories**.
_Avoid_: session, event

**Category**:
A division of a **Tournament** that limits who may enter, such as by gender, **Club rating** band, or **Veteran** status.
_Avoid_: draw, bracket, group

**Registration**:
A **Member**'s entry into a **Category**.
_Avoid_: claim, signup, booking

**Draw**:
The **Matches** of one **Category**, from the first round through the final.
_Avoid_: schedule, group

**Match**:
A contested result between **Members** or pairs of **Members**, with a score.
_Avoid_: session

**Head-to-head**:
The **Match** record between two **Members**.
_Avoid_: rivalry, compare

**Fee**:
The amount a **Registration** requires. It is owed to the **Organizer**, not to the platform.
_Avoid_: checkout, payment

## Play outside a tournament

**Session**:
A hosted gathering with attendees, such as a class, a meetup, or a **Friendly**.
_Avoid_: match, tournament

**Friendly**:
A casual **Match** between **Members** outside any **Tournament**. It is recorded as a **Session**.
_Avoid_: giao lưu, pickup

## What the club publishes

**Notice**:
The one short **Club** announcement shown to everyone. An **Organizer** replaces it by writing a new one.
_Avoid_: story, post

**Story**:
A longer published piece of **Club** news, such as a recap.
_Avoid_: post, notice

**Album**:
The photos from one occasion at the **Club**.
_Avoid_: gallery

**Sponsor**:
A person or organization the **Club** publicly credits.
_Avoid_: partner, ad
