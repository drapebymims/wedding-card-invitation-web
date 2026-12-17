# Wedding E-Invitation — Study & Plan

_2026-12-16 · status: PLAN — nothing built yet · owner: Zs_

## 0. TL;DR

- The poster is a **Walimatul Urus** for **Nur Syazrina binti Sabarudin** & **Mohd
  Nur/Nor Shahrurromadhon bin Mohd Shaiti** — Saturday **9 January 2027**, **Galaxy Event Hall**,
  Ampang. 24 days from today.
- We already own a sleeping multi-tenant platform (`wedding-card-invitation-web`): 3 themes,
  RSVP / wishes / gifts, admin, buyer studio + ToyyibPay checkout. Its AWS estate was **torn down
  2026-08-15**; the buyer flow (Aug fn) was never deployed.
- The Malaysian market is crowded at the low end (RM18–RM39 one-time) with a few premium players
  (RM99–RM499). Nobody wins on price; the opening is **design fidelity** (recreate the couple's
  printed card as a live page) + **RSVP/guest-list admin that actually helps the family on the day**.
- **Recommendation:** ship a new, lightweight product — one static template per couple (config
  injected at build) + a shared serverless API (Lambda + DynamoDB, no RDS, ~RM0/month) — and
  dogfood it on Syazrina's wedding. Keep the old repo asleep; borrow its schema/ideas, not its
  AWS bill (RDS ≈ RM80–100/month).
- Suggested pricing: **RM59 / RM129 / RM249** + add-ons. One-time payment via ToyyibPay.
- Five decisions at the end. After your "go" Phase 1 is ~4–5 working days to a live, RSVP-working
  invitation.

---

## 1. The event brief (read from the poster)

| Field | Value |
|---|---|
| Function | Walimatul Urus (wedding reception) |
| Hosts (parents of bride) | **Sabarudin bin Sarip** & **Suzana binti Mohammad Ismail** |
| Bride | **Nur Syazrina binti Sabarudin** (cover card script reads "Syazrina") — *confirm spelling* |
| Groom | **Mohd Nur Shahrurromadhon bin Mohd Shaiti** — *poster script is ornate; two OCR readings differ (Nur/Nor, Shahrurromadhon/Shahruramadhon). Confirm with family.* |
| Date | **Saturday, 9 January 2027** ("SABTU 09 JAN 2027") |
| Venue | **Galaxy Event Hall**, 3rd Floor, Galaxy Ampang Shopping Centre, Mall, Jln Dagang 5, Taman Dagang, 68000 Ampang Jaya, Selangor |
| Aturcara | Jamuan Makan **11:00 pagi – 3:30 petang** · Majlis Bersanding **12:30 tengah hari** |
| Contacts (Hubungi) | **014-644 9976** Zann (Ibu Pengantin) · **016-307 2308** Syazwan · **012-635 2109** Syazmira |
| Extras on poster | "IMBAS QR LOKASI" (maps QR) · honourifics line "Dato'/Datin/Tuan/Puan/Encik/Cik dan Keluarga" · greeting "Assalamualaikum WBT" |
| Poster credit | "TaraHua Design" — the card artwork is a third-party designer's work (see §9 IP) |

**Not on the poster / still needed from the family:** exact name spellings, photos (couple / pre-wedding),
bank account or DuitNow ID for the gift list, music choice, RSVP deadline (suggest Sat 2 Jan 2027),
who administers the RSVP list (e.g. Syazwan / Syazmira), high-res poster or design file.

---

## 2. What we already have

### 2.1 `~/work/wedding-card-invitation-web` (dormant, source complete)

- **Product model:** one codebase + one backend, many couples. Couple = `apps/web/config/couples/<slug>.json`
  → page at `/w/<slug>`. 3 themes (`refined`, `minimal`, `vibrant`) via CSS-variable tokens.
- **Features built:** envelope open screen, hero, countdown, story, event cards + maps + .ics,
  gallery lightbox, RSVP form, wishes (moderated), gift registry (bank accounts), music toggle,
  WhatsApp/Telegram share, ms/en i18n, admin dashboard (RSVP list + stats + CSV, wish moderation,
  gifts), buyer studio (`/studio`, `/templates`, `/pricing`, `/my-cards`, `/checkout`) and
  ToyyibPay order flow (created 2026-08-19).
- **Backend:** Serverless Python 3.12, RDS Postgres (t4g.micro), Cognito, S3/CloudFront, Amplify.
  98 test functions in 4 files. Migrations 001–004 (rsvps, wishes, gifts, orders).
- **State:** all AWS resources were deleted 2026-08-15 (see `docs/RESTORE.md`, backup kept).
  Git is clean; latest feature commit is Aug 2026. **Not deployed anywhere today.**
- **Gaps vs what a premium invitation needs now:** no aturcara timeline (events only have
  start/end), no contacts section, no Waze link, no QR (location/invite), no gift-registry items /
  DuitNow QR / pledge, no per-guest personal links, no guest list manager, no check-in, no custom
  subdomain per couple (only `/w/<slug>`), rebuild required per edit (static export), RDS
  running cost, single platform-owner admin (couple-facing admin was added for orders, not RBAC).

### 2.2 `~/work/zya-zaryn` (live since 2026-12-16) — the pattern we just proved

Static site (no build step) on Amplify manual zip, own subdomain `zya-zaryn.szdigital.my`
(account `mszar`), splash gate, countdown, .ics, Google Maps button, share, background music
(YouTube official player + CC0 fallback), two canvas particle layers, reveal-on-scroll,
reduced-motion support, 38 headless CDP checks passing on the live domain, `scripts/deploy.sh`
idempotent by app name. Cost ≈ RM0/month. **This is the template and toolchain for Phase 1.**

---

## 3. Market scan (Dec 2026)

| Player | Market | Price (one-time) | Notes / features |
|---|---|---|---|
| Inviting2u | MY | **RM18 / RM30 / RM50** (1 yr / 3 yr / lifetime) + premium designs RM48–85 | Event-based pricing (wedding, birthday, aqiqah…); gift list only from mid tier; own-music upload from mid tier |
| MajlisKenduri | MY | **RM30** (live 6 months) | 193 designs; RSVP, Maps & Waze, music, gallery, guestbook |
| EkadInvite | MY | **RM29 Gold / RM69 Diamond**, no expiry | One-time forever, 48h refund; RSVP, many occasion types; no free plan |
| Kadkahwinmy | MY | digital price list (entry ~RM30 range) | Also sells printed cards + motion video |
| Invitee.my | MY | **RM0 / RM29 / RM59 / RM99** (1 year) | Free tier; tiers add events (1→5), languages (up to 4), RSVP, guestbook, gallery, video/livestream, 10 contacts, e-Gifts with **DuitNow QR** + registry, QR check-in, guest mgmt |
| Wishes2Vows | MY | **RM149 / RM299 / RM499** | Premium: RSVP, guestbook, gift QR codes, guest guide, seating planner, day-of **check-in**, unlimited photos, WhatsApp support |
| Jemly / Kahwin Studio | MY | free-draft + per-card (RM range) | Studio-style builders |
| Nurfa | MY | card + add-ons (music RM15–20) | Design-led, add-ons |
| Chinta (ID) | Indonesia | **IDR 349k / 599k / 749k** (RM ~95 / 165 / 205) | All tiers: RSVP, wishes, **personal link for every guest**; guest caps 150/500/∞, gallery 10/25/50, 6 mo / 1 yr / forever |
| Viding (ID) | Indonesia | paid | Studio editor, **personalised invitations**, split invitation categories (VIP / offline / online), hundreds of themes |
| WithJoy / Zola / Joy (US) | Global | Free + registry commissions | Feature benchmark: RSVP per event, meal choices, guest list, registry, seating, hotel blocks, photo sharing |

**Read:** price floor is RM18–30 and buyers have seen it. A new entrant wins on **what the family
feels on the day** — a page that looks like *their* card, an RSVP list they can screenshot to the
caterer, and a gift list that works with DuitNow — not on feature count. We can price above the
floor if the design is bespoke-from-poster and the admin is genuinely useful.

---

## 4. Feature map — what an e-invitation needs

Priority: **P0** = must exist for Syazrina's launch · **P1** = sellable differentiator (phase 2) ·
**P2** = later / add-on.

| # | Feature | What it does | Pri |
|---|---|---|---|
| 1 | **Cover / splash** | "Assalamualaikum WBT" + names + date, "Buka Jemputan" → animated reveal; starts music | P0 |
| 2 | **Personalised guest name** | `?to=Budi` → "Kepada: Budi dan Keluarga" + RSVP prefilled (personal links) | P1 |
| 3 | **Invitation wording (hero)** | Exact poster text: honourifics line, hosts, "puteri kesayangan kami", bride & groom names in script | P0 |
| 4 | **Countdown** | To 11:00 pagi, 9 Jan 2027 (+08:00) | P0 |
| 5 | **Event & venue** | Date/time, Galaxy Event Hall full address, **Google Maps + Waze** buttons, **Add to Calendar (.ics)**, location QR ("Imbas QR Lokasi") | P0 |
| 6 | **Aturcara Majlis** | Timeline: 11:00 Jamuan Makan mula → 12:30 Majlis Bersanding → 3:30 tamat | P0 |
| 7 | **RSVP** | Name, phone, Hadir / Tidak Hadir, bilangan pax, ucapan; deadline; thank-you state; stored in DB; anti-duplicate + rate limit | P0 |
| 8 | **Ucapan / Guestbook** | Wishes submitted, moderated (approved only), shown on page | P0 |
| 9 | **Gift list / Tanda Kasih** | Bank accounts, **DuitNow QR**, optional registry items, note; guest "saya sudah menunaikan" pledge (optional) | P0 |
| 10 | **Hubungi** | 3 contacts with one-tap `wa.me` WhatsApp links | P0 |
| 11 | **Share + QR** | WhatsApp share text, copy link, QR PNG of the invitation (for the printed card) | P0 |
| 12 | **Background music** | Toggle FAB; YouTube official player (commercial songs) + CC0 fallback, like zya-zaryn | P0 |
| 13 | **Gallery** | Couple photos in a lightbox (client-supplied) | P1 |
| 14 | **Story / Doa** | Short story timeline; a Qur'anic verse (only sourced text, e.g. Ar-Rum 21) | P1 |
| 15 | **Admin dashboard** | RSVP list + stats (hadir / tidak hadir / jumlah pax) + **CSV export**, wish moderation, gift view, search | P0 |
| 16 | **Guest list + personal links** | Add guest rows, generate `?to=` links + per-guest QR for check-in; WhatsApp click-to-chat per guest | P1 |
| 17 | **Check-in QR** | Day-of door scan: mark guest arrived, count actual attendance | P1/P2 |
| 18 | **Seating chart** | Table assignment (only if venue wants it) | P2 |
| 19 | **Reminders** | "H-7" reminder text + WhatsApp broadcast helper (manual, no API needed) | P2 |
| 20 | **Privacy & trust** | `noindex`, robots disallow, private RSVP data, PDPA notice, data deletion after event, HTTPS | P0 |

**Non-negotiable engineering rules** (learned on zya-zaryn): mobile-first 390 with 320 safe,
prefers-reduced-motion, no horizontal overflow, no invented religious text, no fake content,
headless verification on the live domain before handover.

---

## 5. Architecture — options and recommendation

| | A. Revive `wedding-card-invitation-web` | **B. New lightweight product (recommended)** |
|---|---|---|
| Stack | Next static export + Serverless + RDS + Cognito + Amplify + buyer studio | Static template + config baked per couple + HTTP API/Lambda/**DynamoDB** (SAM) + Amplify |
| Running cost | RDS t4g.micro ≈ **US$15–21 / month** + Cognito/CloudFront/etc. | ≈ **RM0** (on-demand DynamoDB, Lambda, Amplify static) |
| Time to live pilot | 2–4 days of infra work (new account/resources, migrations, layer, deploy, buyer flow untested live) + theme + missing features | **~4–5 days** end-to-end incl. RSVP/wishes/gifts/admin |
| Couple edits | Rebuild whole app; content baked in JSON | Rebuild one small `dist/<slug>/` — seconds |
| Upside | Buyer studio, pricing, checkout, 98 tests already written | Clean slate, fits zya-zaryn toolchain, no RDS to babysit |
| Risk | Heavy revive, unknown defects in never-deployed flow | Must write RSVP/wishes/gifts API fresh (~350 lines + tests) |

**Recommendation: B.** Keep `wedding-card-invitation-web` untouched (dormant, documented). Borrow
from it: the per-couple config schema and theme-token vocabulary (`--c-primary…`), the component
inventory, the public API shape (`/public/rsvps`, `/public/wishes`, `/public/gifts`), admin
stats/CSV, and later the ToyyibPay order flow (`toyyibpay.py`) if we sell self-serve.

### 5.1 Target shape

```
~/work/kad-invite/                 (name TBD)
├── sites/
│   ├── template/                  index.html · styles.css · app.js · assets/ (like zya-zaryn)
│   └── themes/                    crisp.css, ref-smart.css, damask-biru.css (CSS vars)
├── couples/<slug>/config.json     THE per-couple source of truth (baked at build)
├── scripts/
│   ├── build-couple.mjs           config + theme → dist/<slug>/ (injects JSON, meta, og)
│   └── deploy.sh                  zip dist + couples to Amplify app (idempotent, prints job id)
├── services/invite-api/           SAM: Lambda (py3.12) + HTTP API + DynamoDB
│   └── invite_module/             public_handler.py · admin_handler.py · validate.py · rate.py
├── site/  admin/                  admin dashboard (static, calls admin API)
└── docs/  AGENTS.md · agent-facts · handoff · plan
```

### 5.2 Data model — DynamoDB single table `kad-invite`

| PK | SK | Record |
|---|---|---|
| `C#<slug>` | `META` | couple config snapshot, admin key hash, status, created_at |
| `C#<slug>` | `RSVP#<ulid>` | name, phone, attendance (`hadir`/`tidak`), pax, message, guest token, ip_hash, created_at |
| `C#<slug>` | `WISH#<ulid>` | name, message, approved, created_at (GSI on `C#<slug>#WSTATUS#<status>`) |
| `C#<slug>` | `GIFT#<ulid>` | name, item/amount, message, thanked, created_at |
| `C#<slug>` | `GUEST#<id>` | guest name, phone, token, link sent, rsvp_id (P1) |
| `RL#<ipHash>#<min>` | `count` | rate-limit bucket, TTL 2 min |

### 5.3 API (HTTP API, JSON envelope `{success, data, error}`)

- Public: `POST /public/rsvp` · `POST /public/wish` · `GET /public/wishes?slug=&cursor=` (approved only) ·
  `POST /public/gift-pledge` · `GET /public/health`
- Admin (`Authorization: Bearer <couple-admin-key>`, constant-time compare, per-key throttle):
  `GET /admin/rsvps?slug=` · `GET /admin/stats?slug=` · `PATCH /admin/wish/{id}` · `DELETE /admin/wish/{id}` ·
  `GET /admin/gifts?slug=` · `PATCH /admin/gift/{id}` · `GET/POST /admin/guests` (P1) ·
  `GET /admin/export.csv?slug=`
- Limits: Lambda reserved-free, API GW throttling (e.g. 20 rps burst 40), per-IP rate limit in
  DynamoDB, body ≤ 8 KB, input validation + escaping in UI (no innerHTML on guest text).
- CORS: only our host(s). No secrets in the frontend; admin key lives only in the admin URL/session.

### 5.4 URL & hosting

- One Amplify app (mszar account, region ap-southeast-1). Couples as paths `/<slug>/` under a
  product subdomain (e.g. `kad.szdigital.my`), optionally a dedicated subdomain per couple for
  the top tier (`<slug>.kad.szdigital.my`) — Amplify allows prefix subdomains on an association.
- Ads/SEO: pages are `noindex`; the product's own marketing landing page is separate and indexable.
- Deploy: `scripts/deploy.sh` (idempotent by app name; prints job id), verify with `curl --resolve`
  + headless CDP suite, exactly like zya-zaryn.

---

## 6. Phase 1 — Syazrina & Shahrurromadhon (target live 26 Dec 2026)

Event is **Sat 9 Jan 2027** (24 days). Guest invitations usually go out H-14 to H-7 → **live by
Sat 26 Dec**, RSVP deadline **Sat 2 Jan**.

| Day | Work |
|---|---|
| D0–1 | Confirm decisions; collect assets (names spelling, photos, bank/DuitNow, music); lock content sheet |
| D1–2 | Theme **"Damask Biru"** (from the poster: slate-blue `#6f86ad` + cream `#f3eee2`, damask frame ornament in SVG/CSS, script names); page sections 1–12 + music + share/QR |
| D2–4 | `invite-api` (SAM): rsvp / wish / gift-pledge + admin endpoints, tests; admin page (passcode) |
| D4–5 | Deploy to `syazrina.<product-domain>`; headless suite on live; family UAT (WhatsApp) → fixes |
| D6 | Handover kit: link, QR PNG, WhatsApp share copy, admin link + 1-page guide (CSV export for caterer) |
| D7 → event | Live; monitor RSVPs; export list; optional day-of check-in if time |

**What the family must provide:** exact name spelling · 2–6 photos · bank/DuitNow account(s) for
gift list · music choice (YouTube link or "CC0 music-box") · RSVP deadline confirmation · who gets
admin access.

---

## 7. Pricing & packaging (proposal)

One-time payment (no subscription), 30-day free draft so the couple can see it before paying.
Payment: ToyyibPay (FPX / DuitNow / e-wallet; we have the integration from the old repo).

| Tier | Price | Included |
|---|---|---|
| **Asas** | **RM59** | 1 event · splash, wording, countdown, venue + Maps/Waze + .ics + location QR, aturcara, contacts, music toggle, share + invitation QR · live 1 year |
| **Sempurna** ⭐ | **RM129** | + RSVP (hadir/pax/phone) · ucapan moderated guestbook · gift list (bank + DuitNow QR + registry) · admin dashboard (stats, list, CSV export) · photo gallery · 3 events · live 1 year |
| **Sempurna Pro** | **RM249** | + custom theme from your printed card (poster→site) · personal guest links + guest list manager · check-in QR at the door · up to 2 languages · own subdomain · live 18 months · WhatsApp support |
| Add-ons | RM20–60 | extra event, gallery expansion, custom domain setup, motion video cover, music request |

**Unit economics:** marginal cost per couple ≈ Amplify static + DynamoDB + API GW (< RM1/month
even across dozens of couples); ToyyibPay fee on RM129 ≈ RM2–4; a couple-year is essentially
pure margin after design time (~1–2 h per done-for-you build once the theme exists).

**Go-to-market:** (1) the pilot itself as the portfolio piece (real live link), (2) IG/TikTok
"poster → live invitation" before/after, (3) 3–5 SEO pages ("kad kahwin digital", "e-invitation
majlis"), the low-end competitors all do this, (4) partnerships: kad kahwin printers, photographers,
pelamin/dewan (cross-sell with `wedlink`), (5) WhatsApp/agent reseller (RM30–40 commission).

**Positioning:** *"Kad jemputan digital yang direka semula daripada kad cetak anda"* — a live site
that looks like the card you paid a designer for, plus an RSVP list and gift page that works for
Malaysian families. Not "yet another template".

---

## 8. Phase 2–3 (after the pilot)

- **Phase 2 (3–4 days):** couple config script, 3–4 themes, service landing page (pricing, live
  demo, gallery, order form → WhatsApp or ToyyibPay checkout), onboarding SOP, privacy/terms pages.
- **Phase 3:** self-serve studio (form → preview → pay → live), personal guest links, check-in QR,
  seating, WhatsApp broadcast helper, custom domains, EN/BM/中文/淡米尔, guest photo upload, live
  stream embed.

---

## 9. Risks & guardrails

- **Poster artwork is TaraHua Design's.** Do not copy/redraw their ornament art without permission.
  We build an *inspired* blue-damask theme from our own or public-domain/CC0 ornament assets, or
  ask the family for the designer's file/permission.
- **Name spellings** must be confirmed by the family before publishing (script OCR is ambiguous).
- **Religious text**: only sourced Qur'an/dua with citation; never AI-composed scripture.
- **Music**: no commercial MP3 hosted. Use the official YouTube embed (as zya-zaryn) or CC0.
- **Guest PII (PDPA):** collect only name, optional phone, pax, message; state the purpose on the
  form; admin-only access; delete/export on request; `noindex` + robots disallow.
- **Spam/abuse:** rate-limit public POSTs, escape guest text, moderate wishes before display.
- **No fake data** in demos; RSVP counts must come from the DB.
- **Old repo stays untouched** (dormant, backup kept); never delete its content.

---

## 10. Open decisions — answer these and building starts

1. **Build route:** new lightweight product (B, recommended) vs revive `wedding-card-invitation-web` (A)?
2. **Domain/URL:** product subdomain e.g. `kad.szdigital.my` with couples at `/syazrina/` (or
   `syazrina.kad.szdigital.my`)? — or a new brand domain? Service name?
3. **Pricing:** confirm RM59 / RM129 / RM249 (+ add-ons), or a lower entry (RM39)?
4. **Pilot status:** is Syazrina's wedding a paid pilot or a free showcase? Who on the family side
   owns the admin (e.g. Syazwan / Syazmira)?
5. **Assets owner:** who collects exact names, photos, DuitNow/bank, music, RSVP deadline — you or
   the family directly?
