# Kalya

**A wedding planner the whole family can edit from one link.**

Events down the side, planning boards below them, and a dashboard that rolls
everything up — days to go, tasks done, bookings confirmed, budget used. No
accounts, no app to install, nothing to explain to relatives: open the link,
start ticking things off, and everyone else sees it within a second.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="screenshot-dark.png">
  <img alt="Kalya dashboard — countdown, progress ring, stat tiles and per-event percentages" src="screenshot-light.png">
</picture>

## Features

- **Countdown dashboard** — days to go, planning time so far, progress ring,
  and "3 of 12"-style tiles for tasks, bookings, shopping and budget.
- **Events with their own progress** — Sangeet & Mehendi, Haldi, Shaadi,
  Reception, the journeys there and back… each with an icon, a date, and a
  completion percentage counted across every planning tab. Add, rename,
  reorder or remove them freely.
- **Planning tabs that match how you work** — Tasks, Bookings, Shopping,
  Budget, Vendors, Guests, Team, Itinerary, Calendar. Add your own (Music,
  Paperwork…) and pick what it holds, which sets its workflow columns.
- **Board, List or Table** — drag cards between columns, tick items off a
  list, or sort a table by any column. Each tab remembers your last view.
- **Priorities and T− deadlines** — every item is Low/Medium/High, and typing
  `T−30` gives it a due date 30 days before its event. Cards warn with
  `In 5d` / `Due today` / `3d overdue`.
- **Live budget** — set a total and a currency; spend rolls up on the
  dashboard as items get done.
- **Real-time sync** — backed by a free [Supabase](https://supabase.com)
  database; two browsers update each other as you type. Without one
  configured, it still runs fully locally in a single browser.

## How it's built

The entire app is **one `index.html`** — no build step, no framework, no npm.
Hosting it is dragging one file anywhere that serves static pages.

```
index.html    the whole app (opens with sample data for a fictional couple)
schema.sql    run once in Supabase: tables, default events and tabs, access policies
```

## Deploy your own

**Just looking?** Clone and double-click `index.html`. It runs immediately
with sample data, saving to that browser only — no server, no database.

**Shared with your family, ~10 minutes:** you need a free
[Supabase](https://supabase.com) account (the database) and anywhere that
hosts a static page (Netlify, Cloudflare Pages, GitHub Pages…).

```bash
git clone https://github.com/YOUR-USERNAME/kalya.git
```

1. **Create the database.** On supabase.com: **New project**, any name and
   region. When it's ready, open **SQL Editor → New query**, paste the whole
   of `schema.sql`, and **Run**. You should see "Success" — that's every
   table, the default events and tabs, and the access policies.

2. **Connect the page to it.** In **Project Settings → API keys**, copy the
   **Project URL** and the **anon public** key — *not* `service_role`, which
   must never appear in a web page. Open `index.html` in any editor and paste
   both into the `CONFIG` block near the top:

   ```js
   const CONFIG = {
     SUPABASE_URL:      "https://yourproject.supabase.co",
     SUPABASE_ANON_KEY: "eyJ...",
   };
   ```

   Open `index.html` in a browser: the "private to this browser" notice is
   gone, and two windows side by side now mirror each other's edits.

3. **Put it online.** The app is one static file, so any of these works:
   - **Netlify** — [app.netlify.com/drop](https://app.netlify.com/drop) and
     drag the folder in, or *Add new site → Import an existing project* to
     connect your clone (build command: none, publish directory: `/`).
     Works with a **private** repo.
   - **Cloudflare Pages** — connect the repo, no build step. Also fine with
     a private repo.
   - **GitHub Pages** — repo *Settings → Pages → Deploy from a branch*.
     Free only for **public** repos, and anyone with the URL can edit your
     plan, so prefer the first two.

4. **Make it yours.** Open the deployed URL → **Settings**: couple names,
   wedding date, currency, budget. **Manage** adds or renames events;
   **+ Add tab** creates new planning tabs. Then share the link — that's the
   whole onboarding for everyone else.

## The data model, in one breath

An **item** (a task, booking, purchase, vendor, guest or helper) lives in one
**planning tab** and is optionally tagged to one **event**. The tab's kind
decides its columns — `Shortlist → Contacted → Booked` for vendors,
`To invite → Invited → Coming` for guests, and so on — and an event's
percentage counts everything tagged to it, whichever tab it lives in.

## A note on access

**Anyone with the link can edit.** That's the deliberate trade for zero
sign-ups. The page embeds only the anon key, and `schema.sql`'s policies give
that key read/write. Treat the URL as unlisted — share it directly, don't post
it publicly. To lock it down later, swap the `..._open` policies for
`auth.role() = 'authenticated'` and enable Supabase email logins.

Also worth knowing:

- Deleting a planning tab deletes its items; deleting an event only untags them.
- **Settings → Export backup** downloads the whole plan as JSON. Do it weekly.
- Supabase's free tier pauses after ~a week idle; opening the page wakes it.
