# Seasonal club rating, not tour points or XP

A **Member** has one **Club rating** per **Season**: a single integer the **Standings** sort by. That is the identity of a community ladder (one number people compare), not a professional tour formula and not the platform's XP.

XP stays a separate progress currency on the **User**. Publishing tour-style points, or reusing XP as the ladder, would be painful to take back once **Ranks** have been shared.

## Considered options

- Separate singles and doubles ratings. Rejected for the first seasons: one integer is what the club compares. A second ladder can be added later without renaming this one.
- ATP-style points that decay and depend on event weight. Rejected: this club does not run a tour.
