# Baby Track

A Hebrew (right-to-left) installable web app for two parents tracking one baby: feeding, sleep, diapers, growth and health, synced between their phones.

Personal project: I defined the features and design, and built it with Claude Code.

> This is a showcase. The full source code is private; I am happy to walk through it.

<p>
<img src="screenshots/now.png" width="23%" alt="Current state">
<img src="screenshots/journal.png" width="23%" alt="Journal">
<img src="screenshots/trends.png" width="23%" alt="Trends">
<img src="screenshots/health.png" width="23%" alt="Health">
</p>

*Screenshots use invented demo data.*

## Features
- One-handed logging, made for night feeds
- Works offline; entries are queued and sent later, without duplicates
- Live sync between both parents
- Push reminders for feeding, medicine and vaccines
- Export to spreadsheet

## Architecture

```mermaid
flowchart LR
  Phone["Installed web app<br/>React + service worker"] -->|HTTPS| DB[("Supabase Postgres<br/>Row Level Security")]
  DB -->|Realtime| Phone
  Cron["pg_cron, every minute"] --> Fn["Edge Function"]
  Fn -->|Web Push| Phone
  GH["GitHub Actions"] -->|tests, then deploy| CF["Cloudflare"]
  CF -->|app files| Phone
  Backup["Nightly job"] -->|encrypted dump| DB
```

## What I focused on
- **Access control in the database:** each family reads only its own rows, with at most two parents.
- **Tests as a gate:** database, unit and browser tests must pass before anything is deployed.
- **Backups:** nightly, encrypted, with a tested restore.
- **Free tiers only.**

## Tech
React, TypeScript, Vite, Supabase (Postgres, Auth, Realtime, Edge Functions), GitHub Actions, Cloudflare, Playwright, pgTAP

## Code samples
- [CI/CD pipeline](samples/ci-cd.yml)
- [Test: families are isolated](samples/family-isolation.sql)
- [Encrypted backup](samples/encrypted-backup.sh)

<div dir="rtl">

## בעברית
אפליקציית מעקב תינוק לשני הורים: האכלות, שינה, חיתולים, גדילה ובריאות, עם סנכרון בין הטלפונים, עבודה בלי אינטרנט ותזכורות. זהו ריפו תצוגה; הקוד המלא פרטי.

</div>

© 2026 rotemamt. All rights reserved.
