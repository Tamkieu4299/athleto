# One club on the public site

The public site serves exactly one **Club**. Shared links do not carry a club slug, because a second community is not a current requirement and those links will be posted in chat for years. A **Club** still exists as the owner of **Members**, **Seasons**, and **Tournaments**, so a later second club does not require a new aggregate. Adding that club would be a new decision, and it would break today's public URLs on purpose.

## Considered options

- A club slug in every public URL from day one. Rejected: the site is for one community, and the extra path is noise in every shared link.
- No **Club** entity, with roster data hanging off global config. Rejected: **Standings** and **Tournaments** need a single owner.
