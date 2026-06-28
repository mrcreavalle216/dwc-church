# Dominion World Center — Church App

A mobile-first, app-style site for Dominion World Center (Georgetown, Guyana) with four sections — **Welcome**, **Bulletin**, **Serve**, and a live **Prayer Wall** — in the church's navy/orange brand. Modeled on the structure of DFW Christ Fellowship's app, rebuilt and rebranded for DWC.

Single self-contained `index.html`. Prayer submissions and the leader admin use Supabase.

## Sections

- **Welcome** — hero, service time (Sundays 8:30 AM), quick links, "why we exist," leadership.
- **Bulletin** — order of service, today's teaching with on-device note-taking + email, service times, mission & vision, give, prayer link.
- **Serve** — DWC ministries (R.E.A.L. Network, Go-Forum, CAN Outreach, Media/Podcast, Children's) with "I'm interested" email links, plus what's coming up.
- **Prayer Wall** — categorized approved requests (General / Events / Health / Travel / Visitors), a submit form, and a leader-only admin to approve or delete.

## Prayer backend (Supabase)

Uses the **same Supabase project** as the podcast app.

1. In Supabase → SQL Editor, run **`prayer-setup.sql`** once.
2. Anyone can submit (saved as *pending*). A **leader** approves requests to publish them.
3. To become a leader: sign in once via the "Prayer team sign-in" link, then run:
   ```sql
   update public.app_roles set role='leader'
   where user_id = (select id from auth.users where email='you@example.com');
   ```
4. Add your live URL under Supabase → Authentication → URL Configuration (Site URL + Redirect URLs).

The Supabase URL + anon key are already wired into `index.html` (the anon key is safe to be public — protected by row-level security).

## Deploy

Zero-config static site.

```bash
cd dwc-church
vercel            # preview
vercel --prod     # live
```

Or push to GitHub and import in the Vercel dashboard (framework preset: **Other**).

© Dominion World Center · Georgetown, Guyana
