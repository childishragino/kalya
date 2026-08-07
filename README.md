# Kalya

**A wedding planner the whole family can edit from one link.**

Events down the side, planning boards beside them, and an overview that rolls
everything up — days to go, what's done, what's still to pay. No app to
install and nothing to explain to relatives: open the link, start ticking
things off, and everyone else sees it within a second.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="screenshot-dark.png">
  <img alt="Kalya overview — countdown, progress ring, stat tiles and per-event percentages" src="screenshot-light.png">
</picture>

*Sample plan shown: Siri & Sitar, 30 January 2027.*

## Pick your ceremonies

A wedding isn't one event, and no two traditions agree on which ones. Kalya
ships three starter sets — run one SQL file, or switch anytime in the app
under **Events → Manage**:

| Template | Events |
|---|---|
| `template-hindu.sql` | Mehendi · Sangeet · Haldi · Shaadi · Reception |
| `template-christian.sql` | Engagement Party · Bridal Shower · Wedding · Reception |
| `template-muslim.sql` | Engagement · Mayoon · Nikkah · Reception |

None of it is fixed. Every event and every planning tab can be renamed,
re-ordered, given a different icon, added to or deleted — so a Civil ceremony,
a Mata Ki Chowki, a Rehearsal Dinner or a second reception overseas all fit.
Each template file also has two commented-out lines for adding **Journey
There** and **Return Journey** if guests are travelling.

## Features

- **Overview** — days to go, how long you've been planning, a progress ring,
  and tiles for to-dos done, bookings confirmed, shopping bought and money paid.
  Every tile is a link into the tab behind it.
- **A photo of the couple**, with a built-in editor: drag to reposition, zoom,
  rotate, choose Wide/Classic/Square, and four subtle looks.
- **Events with their own progress** — each with an icon, a date and a
  completion percentage counted across every planning tab.
- **Planning tabs that match how you work** — To-do List, Bookings, Shopping,
  Budget, Vendors, Guests, Team, Calendar. Add your own (Music, Paperwork,
  Mehendi Artists…) and choose what it holds, which sets its workflow columns.
- **Board, List or Table** — drag cards between columns, tick items off, or
  sort a table by any column. Each tab remembers your last view.
- **Priorities and T− deadlines** — every item is Low/Medium/High, and typing
  `T−30` sets a due date 30 days before its event. Cards warn with `In 5d`,
  `Due today`, `3d overdue`.
- **Deposits, properly** — each item carries a **total quote** and **paid so
  far**, so the Budget tab shows what's settled, what's outstanding, and which
  balance falls due next. Vendors who take a deposit now add up correctly.
- **Attachments** — photos, quotes and PDFs on any item; images open in a
  lightbox, files download.
- **Add from anywhere** — on an event page, add straight into any tab and it's
  tagged to that event automatically.
- **Real-time sync** — two browsers update each other as you type. Without a
  database configured it still runs fully, saving to that one browser.

## How it's built

The entire app is **one `index.html`** — no build step, no framework, no npm,
no dependencies to install. Hosting it is dragging one file anywhere that
serves static pages.

```
index.html               the whole app (opens with a sample plan)
schema.sql               run once in Supabase: tables, starter tabs, access policies
template-hindu.sql       ┐
template-christian.sql   ├ optional: pick ONE to set your ceremonies
template-muslim.sql      ┘
lockdown.sql             optional: require a sign-in instead of open link-sharing
```

## Deploy your own

**Just looking?** Clone and double-click `index.html`. It runs immediately
with the sample plan, saving to that browser only — no server, no database.

**Shared with your family, ~10 minutes.** You need a free
[Supabase](https://supabase.com) account (the database) and anywhere that
hosts a static page (Netlify, Cloudflare Pages, GitHub Pages…).

```bash
git clone https://github.com/YOUR-USERNAME/kalya.git
```

1. **Create the database.** On supabase.com: **New project**, any name and
   region. When it's ready, open **SQL Editor → New query**, paste all of
   `schema.sql`, and **Run**. You should see "Success" — that's every table,
   the starter tabs, and the access policies. *(Run these as the default
   admin role, not with RLS impersonation on.)*

2. **Choose your ceremonies.** New query → paste one of the three
   `template-*.sql` files → **Run**. Skip this if the default set already
   suits you, and change your mind later in the app rather than in SQL.

3. **Connect the page.** In **Project Settings → API keys**, copy the
   **Project URL** and the **anon public** key — *not* `service_role`, which
   must never appear in a web page — into the `CONFIG` block near the top of
   `index.html`:

   ```js
   const CONFIG = {
     SUPABASE_URL:      "https://yourproject.supabase.co",
     SUPABASE_ANON_KEY: "eyJ...",
   };
   ```

   Open the file: the "private to this browser" notice is gone, and two
   windows side by side now mirror each other's edits.

4. **Put it online.**
   - **Netlify** — [app.netlify.com/drop](https://app.netlify.com/drop) and
     drag the folder in, or *Add new site → Import an existing project* to
     connect your clone (build command: none, publish directory: `/`).
   - **Cloudflare Pages** — connect the repo, no build step.
   - **GitHub Pages** — *Settings → Pages → Deploy from a branch*. Free only
     for public repos — and a public repo means your database keys are public
     too, so prefer the first two.

5. **Make it yours.** On the deployed page: **Settings** for couple names,
   wedding date, currency and budget; **Events → Manage** to rename, reorder
   or swap the whole set; **+ Add tab** for new planning tabs. Then share the
   link — that's the entire onboarding for everyone else.

## The data model, in one breath

An **item** — a to-do, booking, purchase, vendor, guest or helper — lives in
one **planning tab** and is optionally tagged to one **event**. The tab's kind
decides its workflow columns (`Shortlist → Contacted → Booked` for vendors,
`To invite → Invited → Coming` for guests), and an event's percentage counts
everything tagged to it, whichever tab it lives in. Money works the same way
everywhere: `cost` is the agreed price, `paid` is what's actually gone out,
and the difference is the balance.

## Access

By default **anyone with the link can edit** — the deliberate trade for zero
sign-ups. The page embeds only the anon key, and `schema.sql` gives that key
read/write. Treat the URL as unlisted: share it directly, don't post it
publicly. The page also sends `noindex`, so search engines skip it.

Want it properly private? Run **`lockdown.sql`**, then in Supabase:
**Authentication → Sign In / Up**, turn *off* new signups; **Users → Add user**
for each family member; **URL Configuration**, set your site's address. Guests
then sign in with a one-time link emailed to them, and the URL alone gets a
stranger nowhere. The sign-in screen is already built into `index.html`.

Also worth knowing:

- Deleting a planning tab deletes its items; deleting an event only untags them.
- **Settings → Export backup** downloads the whole plan as JSON. Do it weekly.
- Photos and attachments are stored inline in the database. Fine for one
  wedding; if you're planning to run this for many, move them to Supabase
  Storage first.
- Supabase's free tier pauses after ~a week idle; opening the page wakes it.

## Licence

No licence — all rights reserved. The code is here to read, and to deploy for
your own wedding. Ask before republishing it or using it commercially.
