# Simmerly — Research

> **Simmerly** is a free, open-source, local-first Flutter app: a recipe vault,
> weekly meal planner, and smart shopping list that works fully offline with
> no account, no server, and no subscription.
>
> Research compiled 2026-12-17. Every claim below cites its source inline.
> GitHub star counts were verified directly with the `gh` CLI on 2026-12-17.
> Anything that could not be verified is marked **unverified** rather than
> guessed.

## Executive summary

The recipe-manager category is splitting into three camps, and none of them
serves the ordinary home cook who just wants their own recipes on their own
phone:

1. **Commercial apps are moving to subscriptions.** Paprika — for a decade
   the benchmark "buy it once" recipe manager — replaced its one-time
   per-platform purchase with a yearly subscription in Paprika 4
   (released 6 November 2026): free for up to 50 recipes on one device,
   Premium $14.99/year for unlimited recipes, sync, and all platforms
   ([mysouschef.app](https://mysouschef.app/blog/best-recipe-organizer-apps-iphone/),
   prices re-checked 19 November 2026;
   [tapas.cooking](https://tapas.cooking/blog/best-recipe-apps-for-iphone/),
   checked 15 December 2026). The remaining one-time-purchase apps charge
   again per platform and several are Apple-only (see competitor table).
2. **Open-source alternatives all require running a server.** Mealie
   (14,182 stars), Tandoor (8,781), KitchenOwl (3,940), and Grocy (9,769)
   are excellent, actively maintained projects — but every one of them is
   deployed with Docker on hardware the user operates
   ([cooklang.org comparison, updated 7 December 2026](https://cooklang.org/blog/42-tandoor-vs-mealie-vs-kitchenowl/)).
   That is a non-starter for non-technical cooks, students, and anyone
   without a home server.
3. **New launches are AI-first and account-first.** Product Hunt's recipe
   category in late 2026 is dominated by AI meal planners with freemium
   subscriptions (details below) — the opposite of the local-first,
   own-your-data direction the wider software market is moving in.

**The gap:** a polished, genuinely free, open-source, local-first mobile
app — install it, add your recipes, plan the week, get one merged shopping
list, cook step by step — with serving scaling, unit conversion, and a
cooking mode, and with no account, no server, and no paywall. That is
Simmerly.

## Trend signals

### 1. Subscription fatigue and the local-first correction (2026)

Multiple 2026 analyses describe the same shift: users and developers
choosing software that stores data on the device, works offline, and does
not rent access back to its owner.

- "A growing number of developers and users are choosing local-only,
  offline-first software — apps that store your data on your device, work
  without an internet connection, and charge once instead of forever. It's
  not a niche movement anymore. It's a correction." The same piece cites
  subscription exhaustion (6–12 subscriptions per knowledge worker at
  $5–$20/month each), data-hostage lock-in, and outage dependency as the
  drivers ([quietclip.app](https://quietclip.app/blog/offline-first-apps/)).
- "In 2026 it's moved from academic papers to production applications with
  millions of users… a technical response to cloud fragility, subscription
  fatigue, and the realization that users want to own their data again"
  ([xooav.com, 8 June 2026](https://www.xooav.com/2026/06/local-first-software-is-quiet-rebellion.html)).
- FOSDEM dedicated an entire developer room to local-first, CRDTs, and sync
  engines in 2026, and products such as Linear, Figma, Obsidian, and
  Actual Budget are cited as proof the model works at scale
  ([dev.to](https://dev.to/alexcloudstar/local-first-software-is-winning-a-developer-guide-to-building-without-the-cloud-2dcl)).
- On GitHub, a `local-first` repository search (run 2026-12-17 via `gh`)
  returns very large projects at the top — Home Assistant core
  (~92,939 stars, "local control and privacy first") and AnythingLLM
  (~69,323 stars, "local-first") among them — showing how strongly the
  "own your data" framing resonates with the open-source audience Simmerly
  will be published to. (Star counts from `gh search repos "local-first"`
  on 2026-12-17; they move daily.)

Recipes are a textbook local-first use case: the data is personal, small,
long-lived (family recipes outlive any startup), used in kitchens with
floury hands and patchy Wi-Fi, and needed in supermarkets where signal is
often poor. Nothing about a recipe vault needs a server.

### 2. Hacker News: recurring demand, same complaints

Hacker News threads on recipe management repeat a stable set of needs and
frustrations:

- **Show HN: ReciPath** — an open-source, offline-first Flutter recipe
  manager — opens with exactly Simmerly's thesis: "most recipe apps today
  have high monthly costs, overbearing social features, and require an
  internet connection just to see a shopping list," and positions itself as
  "a clean, open-source alternative that belongs to the user, not a
  subscription service" ([news.ycombinator.com/item?id=47060458](https://news.ycombinator.com/item?id=47060458)).
  It is, however, a very small project (14 GitHub stars, verified via `gh`
  on 2026-12-17: [github.com/Cunibon/recipath](https://github.com/Cunibon/recipath)),
  which shows the niche is real but underserved by a polished flagship.
- **Ask HN: Meal Planning App?** (103 points, 135 comments) states the
  core job plainly: "I want to have a list of recipes which I rotate round
  every 4-6 weeks, which then creates a shopping list each week… All the
  meal planning apps are over complicated, focus on specific diets, and
  generally can't seem to do this task"
  ([news.ycombinator.com/item?id=32316604](https://news.ycombinator.com/item?id=32316604)).
  Commenters praise Paprika's import/planning/grocery flow but flag its
  per-platform pricing ("quite pricey as you have to buy it separately on
  each platform") and its inability to share collections, lists, and plans
  within a family — one commenter built their own app (Umami) for that
  reason.
- **Mealie on HN** draws the self-hosted crowd: users praise the importer
  and sharing, recommend Tandoor alongside it, and plug Grocy for
  inventory — while also noting Grocy is "a lot of work to get going"
  ([news.ycombinator.com/item?id=30623852](https://news.ycombinator.com/item?id=30623852)).
  The self-hosting barrier is visible in the thread itself (reverse-proxy
  configuration questions).
- **Show HN: Vanilla Cookbook**, a self-hosted Svelte recipe manager,
  highlights smart unit conversion (cups to grams via an ingredient lookup
  table), ingredient parsing, and local SQLite storage as its selling
  points — evidence that unit conversion and data ownership are features
  users actively look for, not nice-to-haves
  ([news.ycombinator.com/item?id=43452199](https://news.ycombinator.com/item?id=43452199)).
- The classic **local-first software** HN discussion even contains a
  recipe/meal-planner/shopping-list app (RecipeRadar) built local-first
  with peer-to-peer sharing, underlining how naturally this domain fits
  the architecture ([news.ycombinator.com/item?id=21581444](https://news.ycombinator.com/item?id=21581444)).

### 3. Product Hunt: a flood of AI recipe apps, all freemium

Product Hunt's recipe category in November–December 2026 shows intense
launch activity — and a uniform business model Simmerly deliberately
avoids. Recent launches found via search on 2026-12-17:

| Launch | Date | Model |
| --- | --- | --- |
| [Agent Cook Book](https://www.producthunt.com/products/agent-cook-book?utm_campaign=producthunt-api&utm_medium=api-v2&utm_source=Application%3A+community-pulse+%28ID%3A+298480%29) — recipes, meal plans, food diary run by Claude/ChatGPT | 12 Dec 2026 | Free to start, AI-account based |
| [Cookly](https://www.producthunt.com/products/cookly-4) — 14,000+ recipes, 7-day planner, macro tracker | 9 Dec 2026 | Free core, account-based |
| [MealPrepper](https://www.producthunt.com/products/mealprepper?launch=1351291) — save TikTok recipes, plan, one list | 8 Dec 2026 | Free (30 recipes, 1 list); PRO $6/month or $60/year |
| [Recipe Pro](https://www.producthunt.com/products/recipe-pro-2) — cook with what you have | 7 Dec 2026 | 12 free credits; Gold $7.99/month |
| [Cookfolio](https://www.producthunt.com/products/cookfolio?launch=cookfolio) — recipes from social/paper in one cookbook | 2 Dec 2026 | Free to try; Pro/Family plans, EU-hosted data |
| [Pinjula](https://www.producthunt.com/products/pinjula?launch=pinjula) — meal planning for mixed diets/allergies | 29 Nov 2026 | Free (3-day plan); Premium $4.99/month or $34.99/year |
| [Aioli](https://www.producthunt.com/products/aioli-2) — save recipes from TikTok/web | 23 Nov 2026 | Free to start; Aioli+ founding price $34.99/year |
| [MyCookingCalendar](https://www.producthunt.com/products/mycookingcalendar) — world recipes + AI planner | 3 Nov 2026 | Free; Pro $2.99/month |

Two signals matter here. First, **demand is proven and current**: at least
eight recipe/meal-planner products launched on Product Hunt in the six
weeks before this research, all converging on the same core loop —
save recipes → plan the week → one shopping list → cook step by step.
Second, **every one of them monetizes with caps and subscriptions and
leans on AI/cloud accounts**. Cookfolio's pitch is representative: "a
weekly meal planner, a shopping list that merges duplicates, a
step-by-step cooking mode with timers" — exactly Simmerly's feature core,
sold as a hosted service. Nobody in this wave is offering the same loop
free, open-source, and on-device.

### 4. GitHub: big self-hosted projects, no local-first flagship

Verified with the `gh` CLI on 2026-12-17:

- `gh search repos "topic:recipe-manager" --sort stars` returns Mealie
  (14,182), KitchenOwl (3,940), CookCLI (1,474), Recipya (416), and then a
  long tail under 200 stars. Tandoor (8,781) and Grocy (9,769) sit in the
  same range under their own topics. The open-source recipe space is
  healthy — but its leaders are all server software.
- `gh search repos "flutter recipe app" --sort stars` returns starter
  templates and UI demos at the top (128, 50, 37, 32 stars…) — there is
  **no established, full-featured, local-first Flutter recipe app** for a
  new project to collide with. KitchenOwl's Flutter frontend is the
  exception, but it is a client for its self-hosted Flask backend, not a
  standalone local-first app
  ([cooklang.org](https://cooklang.org/blog/42-tandoor-vs-mealie-vs-kitchenowl/)).

### 5. Reddit

**Unverified.** A `site:reddit.com` search for recipe-manager/Paprika-
alternative discussions returned no usable results through the search
tooling available for this research, and no Reddit claims are made in
this document. The HN, Product Hunt, GitHub, and comparison-site evidence
above stands on its own; Reddit sentiment (r/selfhosted, r/MealPrepSunday,
r/Cooking) is a known-unknown to check before any public launch post, not
a signal cited here.

## Competitor analysis

Prices are US dollars as checked by the cited comparison sites in
October–December 2026; star counts verified via `gh` on 2026-12-17.

| App | Type | Pricing / model | Stars (OSS) | Strengths | Gaps |
| --- | --- | --- | --- | --- | --- |
| **Paprika** (4) | Commercial, closed source; iOS/Android/Mac/Windows | Free ≤50 recipes, 1 device, no sync; Premium **$14.99/year** (was one-time $4.99 mobile / $29.99 desktop per platform in Paprika 3) | — | The benchmark: web import that strips recipe "life stories," meal planning, aisle-sorted grocery lists, offline use, pantry with expiry dates ([pntrypal.com](https://pntrypal.com/blog/best-recipe-manager-apps), checked 13 Oct 2026; [mysouschef.app](https://mysouschef.app/blog/best-recipe-organizer-apps-iphone/)) | Moved to subscription in Nov 2026; free tier capped at 50 recipes/1 grocery list; no shared family collections (long-standing HN complaint); closed source, cloud sync account |
| **Mela** | Commercial, closed source; iPhone/iPad/Mac only | Free download; Mela+ **$6.99** iPhone/iPad, **$14.99** Mac, one-time each | — | Clean, minimal, privacy-respecting Apple app; cookbook scan, RSS feeds of recipe blogs, iCloud sync, no account needed ([madebypb.com](https://madebypb.com/cove/recipe-apps-compared), as of 30 Nov 2026) | Apple-only (no Android/Windows); per-platform purchases; no pantry; deliberately minimal feature set |
| **Crouton** | Commercial, closed source; iPhone/iPad/Mac/Watch/Vision Pro | Free ≤5 recipes; Plus **$24.99 once**; Discover **$1.99/mo or $14.99/yr** for newer features | — | Best-in-class Apple cooking experience; AI/OCR cookbook scanning, handwriting import, household sharing via iCloud ([pntrypal.com](https://pntrypal.com/blog/best-recipe-manager-apps)) | Apple-only; free tier is a 5-recipe demo; two overlapping paywalls (Plus + Discover); no pantry |
| **Recipe Keeper** | Commercial, closed source; iOS/Android/Mac/Windows | Free (capped); Pro **$19.99** mobile, **$29.99** desktop, one-time per platform | — | Broadest import (websites, Instagram, TikTok, photos, PDFs, OCR cookbook scans); cross-platform including Android/Windows; works offline ([foodandtechconnect.com](https://www.foodandtechconnect.com/apps/best-recipe-apps/), checked 2 Dec 2026) | Per-platform purchases add up (~$50 for phone + computer); closed source; no pantry; free-tier limits not clearly published |
| **Mealie** | Open source (AGPL-3.0), self-hosted web app (FastAPI + Vue) | Free to self-host (Docker); no official hosted plan | **14,182** | Largest OSS community; polished UI, reliable URL import, meal planning, shopping lists, REST API, cook mode ([cooklang.org](https://cooklang.org/blog/18-open-source-recipe-managers-2026/), updated 7 Dec 2026) | Requires running a server (Docker, reverse proxy for HTTPS); no official phone app (responsive web + third-party clients); unusable for non-technical cooks |
| **Tandoor** | Source-available (AGPL-3.0 + Commons Clause), self-hosted web app (Django + Vue) | Free to self-host; hosted plans from the project (Germany-only hosting per its README, via [cooklang.org](https://cooklang.org/blog/18-open-source-recipe-managers-2026/)) | **8,781** | Most feature-rich OSS option: detailed meal planning, ingredient merging/normalization, nutrition tracking, iCal export, ingredients alongside steps | Heaviest setup (Django + PostgreSQL, 2 containers); dense power-user UI; no official phone app; Commons Clause means not strictly open source |
| **KitchenOwl** | Open source (AGPL-3.0), self-hosted (Flask backend + Flutter apps) | Free to self-host (Docker) | **3,940** | Only OSS option with native iOS/Android/desktop apps; household-first: real-time shared shopping lists, meal planning, expense tracking; shopping list partly works without signal ([savorum.app](https://savorum.app/compare/self-hosted-recipe-managers/)) | Still needs a self-hosted backend and accounts; recipe features secondary to grocery/expense tracking; smaller community |
| **Grocy** | Open source (MIT), self-hosted web app | Free to self-host | **9,769** | "ERP beyond your fridge": full groceries/household inventory, expiry tracking, recipes and meal planning on top of stock levels; beloved by inventory-minded self-hosters ([github.com/grocy/grocy](https://github.com/grocy/grocy); HN plug in [item 30623852](https://news.ycombinator.com/item?id=30623852)) | Inventory-first complexity ("a lot of work to get going"); web UI, self-hosting required; far more system than a home cook wants for recipes + a shopping list |

### What the table shows

- **Free + full-featured + no server does not exist.** Commercial apps cap
  the free tier (5–50 recipes) or charge per platform; OSS apps are free
  but demand Docker. The intersection is empty.
- **Android users are underserved by the polished end.** Mela and Crouton
  — the two most praised cooking experiences — are Apple-only. Paprika and
  Recipe Keeper cover Android but now cost money (subscription or
  per-platform unlocks).
- **The core loop is settled.** Import/save → plan → merged shopping list
  → step-by-step cooking is what every competitor, commercial or OSS,
  converges on. Differentiation is in ownership, price, and polish — not
  in inventing a new loop.
- **Unit handling is a differentiator users notice.** Vanilla Cookbook's
  HN pitch leads with smart unit conversion; Tandoor's ingredient merging
  is repeatedly cited as its edge
  ([savorum.app](https://savorum.app/compare/self-hosted-recipe-managers/)).
  Serving scaling + metric/imperial conversion + duplicate-merging are
  where a local-first app can feel smarter than a notes app without any
  AI or cloud.

## The gap Simmerly fills

**Simmerly is the free, open-source, local-first recipe vault + meal
planner + smart shopping list that needs no account and no server.**

- **Free and open source (MIT), forever.** No recipe cap, no grocery-list
  cap, no "Premium" tier — the direct answer to Paprika 4's subscription
  move and the freemium caps across the Product Hunt wave.
- **Local-first by architecture.** All data lives on the device (SQLite);
  the app works fully offline in the kitchen and the supermarket. No
  sign-up, no sync account, no telemetry, no server to run — the answer
  to the Docker barrier that keeps Mealie/Tandoor/KitchenOwl/Grocy out of
  reach for most cooks.
- **Cross-platform from one Flutter codebase**, Android first — covering
  the platform the polished Apple-only apps (Mela, Crouton) ignore.
- **The proven core loop, done properly:** recipe vault with search, tags,
  and favorites; weekly meal planner; one **merged shopping list**
  (duplicate ingredients combined, grouped by aisle/category, check-off
  while shopping); **serving scaler** that rescales every ingredient;
  **unit conversion** (metric ↔ imperial, volume ↔ weight where density is
  known); and a **cooking mode** (step-by-step, screen stays awake,
  per-step timers).
- **Data ownership in practice:** export/import of the whole vault as open
  JSON (and human-readable formats), so recipes outlive the app — the
  local-first promise made concrete, and the migration path in from
  Paprika/Mealie-style exports.

Originality note: Simmerly is an original implementation of a well-known
category loop. It copies no competitor's code, assets, branding, or
content; competitor names appear in this research document only, for
comparison.

## Why now

1. **Paprika's subscription switch (6 Nov 2026) just created switchers.**
   The most loyal "buy once" user base in the category was moved onto a
   $14.99/year plan with a 50-recipe free cap
   ([mysouschef.app](https://mysouschef.app/blog/best-recipe-organizer-apps-iphone/)).
   Users who refuse subscriptions are actively looking for alternatives
   *right now*, and the comparison sites updated in Nov–Dec 2026 show the
   whole category's pricing being re-litigated.
2. **The AI-account wave leaves the ownership niche open.** Eight-plus
   Product Hunt launches in six weeks all chose cloud AI + freemium. The
   counter-position — no AI, no account, your data on your phone — is
   unclaimed and increasingly fashionable (local-first analyses above).
3. **The OSS leaders prove demand but not accessibility.** Mealie at
   14,182 stars and Grocy at 9,769 (verified 2026-12-17) show how many
   people want open-source recipe tooling; their Docker requirement shows
   how many more are locked out. A store-installable local-first app is
   the missing rung.
4. **Tooling maturity.** Flutter + Drift/SQLite make a polished,
   offline-first, cross-platform app with a real relational data layer a
   one-developer-feasible build in 2026 — ReciPath's HN post already
   demonstrates the stack, at hobby scale
   ([item 47060458](https://news.ycombinator.com/item?id=47060458)).
   Simmerly's opportunity is to do it at flagship quality.

## Target users

- **Home cooks priced out of Paprika-style subscriptions** who want their
  recipe collection, planner, and grocery list in one place without a
  yearly bill or a 50-recipe cap.
- **Android-first households** (the majority platform globally, and the
  one Mela/Crouton don't serve) who want a polished cooking experience.
- **Students and young cooks** — including in Bangladesh and similar
  markets — with one phone, no home server, intermittent connectivity,
  and zero budget for app subscriptions; offline-first and free is the
  whole point.
- **Privacy/local-first-minded users** who already use Obsidian/Actual
  Budget-style tools and want the same ownership guarantees for recipes.
- **Self-hosters' family members**: people who would use Mealie if someone
  else ran it — Simmerly needs nobody to run anything.
- **Meal-preppers** rotating a recipe repertoire over 4–6 weeks who want
  the plan → merged shopping list loop without diet-program baggage (the
  exact Ask HN request).

Explicitly **not** targeted in v1: social/discovery users (no feed, no
public recipes), nutrition/macro trackers, and households needing
real-time multi-user sync (export/import covers sharing in v1; sync is a
roadmap question, not a launch dependency).

## Feature list mapped to gaps

| # | Feature | Gap it answers |
| --- | --- | --- |
| 1 | Unlimited recipe vault (no caps) with photos, source URL, notes | Paprika free cap (50), Crouton (5), MealPrepper (30) |
| 2 | Full-text search, tags/categories, favorites, sort/filter | Finding recipes in a growing vault; Tandoor-grade organization without a server |
| 3 | Structured ingredients (quantity, unit, name, note) with fraction-aware parsing | Enables scaling/conversion/merging — the "smart" core |
| 4 | Serving scaler (½×–4×, arbitrary servings) with clean fraction formatting | Cooking for 2 vs 8; Aioli sells rescaling as AI, Simmerly does it deterministically offline |
| 5 | Unit conversion metric ↔ imperial (g/oz, ml/cup/tbsp/tsp, °C/°F) | Vanilla Cookbook's headline feature; mixed-source recipe collections |
| 6 | Weekly meal planner (breakfast/lunch/dinner/snack slots, drag or tap to assign, copy week) | The Ask HN core job; Paprika/Mealie parity |
| 7 | Merged shopping list: duplicates combined across recipes, quantities summed in a common unit | Cookfolio/Tandoor headline feature; the weekly time-saver |
| 8 | Shopping list grouped by aisle/category, check-off mode, manual items, clear-checked | In-store usability offline; KitchenOwl-style list quality without a backend |
| 9 | Pantry staples list ("already have it" exclusion when generating the list) | Ask HN: "minus any ingredients I still have in the fridge" |
| 10 | Cooking mode: step-by-step, keep-screen-awake, large type, ingredient checklist per step | Crouton-grade cooking experience, on Android too |
| 11 | Per-step timers with local notifications | ReciPath/Cookfolio timer demand; no account needed |
| 12 | Import/export: open JSON vault backup/restore, share a recipe as text/JSON | Data ownership; migration in/out; family sharing without accounts |
| 13 | Recipe duplication + "cooked it" history with ratings and last-cooked date | Rotation planning (don't repeat last week's menu) |
| 14 | Random/"surprise me" picker filtered by tag/time | "What do we eat tonight?" decision fatigue |
| 15 | Prep/cook/total time, servings, difficulty, cuisine fields + filters | Weeknight vs weekend cooking decisions |
| 16 | Dark mode, accessible type scaling, English UI with i18n-ready strings | Kitchen lighting; future localization |
| 17 | 100% offline, no account, no ads, no telemetry; MIT-licensed | The positioning gap itself |

## Risks and honest limits

- **No cloud sync in v1.** Local-first means one device's vault unless the
  user exports/imports. Paprika Premium and KitchenOwl sell sync/shared
  lists; Simmerly must be honest that multi-device real-time sync is a
  roadmap item (possible future routes: file-based sync via the user's
  own cloud drive, or optional self-hosted sync — both keep the
  no-account default). This is the single biggest feature gap vs
  incumbents.
- **Recipe web import is hard to do well offline.** Paprika/Mealie-grade
  URL scraping (schema.org parsing, anti-bot handling) is a large surface;
  v1 should ship manual entry + JSON/text import excellently and treat
  URL import as best-effort/roadmap rather than promising parity.
  (**Unverified:** how reliable schema.org extraction would be from a
  phone without a proxy — needs a spike before committing.)
- **Ingredient parsing edge cases.** Fractions, ranges ("2–3 cloves"),
  "a pinch," and non-English units will break naive parsers; merging and
  scaling must degrade gracefully (keep the original text, never lose
  data). Density-based volume↔weight conversion is only valid for known
  ingredients and must be labeled approximate.
- **Discovery.** A free OSS app with no marketing budget competes for
  attention against venture-backed AI apps launching weekly on Product
  Hunt. Mitigation: GitHub presence, F-Droid-style audiences, HN/Show HN
  and self-hosted-community goodwill (positioned as a complement, not a
  Mealie replacement), and genuinely polished screenshots/README.
- **Category incumbents could respond.** Paprika could soften its free
  tier; KitchenOwl could add a local-only mode. Simmerly's moat is being
  free, MIT, and account-free from day one — hard to copy without
  changing a business model.
- **Maintenance expectations.** Publishing publicly invites issues and
  feature requests (sync, import, iOS builds). Scope discipline — v1
  loop done excellently — matters more than feature count.
- **Reddit sentiment unverified** (see above): community reception in
  r/selfhosted / r/MealPrepSunday is assumed from HN/GitHub signals, not
  measured. Check before launch posts.
- **Pricing facts will drift.** Competitor prices above were checked by
  third-party comparison sites between 13 October and 15 December 2026
  and may already have changed; star counts were verified 2026-12-17 and
  move daily.

## Sources

Trend and market:

- Local-first/offline-first comeback analysis —
  <https://quietclip.app/blog/offline-first-apps/>
- "Local-First Software Is the Quiet Rebellion That Just Went Mainstream"
  (8 June 2026) —
  <https://www.xooav.com/2026/06/local-first-software-is-quiet-rebellion.html>
- "Local-First Software Is Winning: A Developer Guide" (FOSDEM 2026
  local-first room) —
  <https://dev.to/alexcloudstar/local-first-software-is-winning-a-developer-guide-to-building-without-the-cloud-2dcl>
- "Local-First Software: Why the Future of Apps Doesn't Need the Cloud" —
  <https://dev.to/walid_azrour_0813f6b60398/local-first-software-why-the-future-of-apps-doesnt-need-the-cloud-3pgc>

Hacker News:

- Show HN: ReciPath — <https://news.ycombinator.com/item?id=47060458>
- Ask HN: Meal Planning App? — <https://news.ycombinator.com/item?id=32316604>
- Mealie discussion — <https://news.ycombinator.com/item?id=30623852>
- Show HN: Vanilla Cookbook — <https://news.ycombinator.com/item?id=43452199>
- Local-first software discussion —
  <https://news.ycombinator.com/item?id=21581444>

Product Hunt (Nov–Dec 2026 launches):

- Agent Cook Book —
  <https://www.producthunt.com/products/agent-cook-book?utm_campaign=producthunt-api&utm_medium=api-v2&utm_source=Application%3A+community-pulse+%28ID%3A+298480%29>
- Cookly — <https://www.producthunt.com/products/cookly-4>
- MealPrepper — <https://www.producthunt.com/products/mealprepper?launch=1351291>
- Recipe Pro — <https://www.producthunt.com/products/recipe-pro-2>
- Cookfolio — <https://www.producthunt.com/products/cookfolio?launch=cookfolio>
- Pinjula — <https://www.producthunt.com/products/pinjula?launch=pinjula>
- Aioli — <https://www.producthunt.com/products/aioli-2>
- MyCookingCalendar — <https://www.producthunt.com/products/mycookingcalendar>
- Recipe Book: Easy Cooking —
  <https://www.producthunt.com/products/recipe-book-easy-cooking-and-ai-recipes>

Competitor pricing and comparisons (checked Oct–Dec 2026 by the sites):

- <https://pntrypal.com/blog/best-recipe-manager-apps> (checked 13 Oct 2026)
- <https://mysouschef.app/blog/best-recipe-organizer-apps-iphone/>
  (Paprika rows re-checked 19 Nov 2026)
- <https://tapas.cooking/blog/best-recipe-apps-for-iphone/>
  (checked 15 Dec 2026)
- <https://madebypb.com/cove/recipe-apps-compared> (as of 30 Nov 2026)
- <https://www.foodandtechconnect.com/apps/best-recipe-apps/>
  (checked 2 Dec 2026)
- <https://recipes.greyledger.co.uk/guides/best-recipe-keeper-iphone/>
  (checked 11 Nov 2026)
- <https://recipop.app/recipe-organizer-apps> (rechecked 17 Sep 2026)

Open-source competitors (stars verified via `gh` CLI, 2026-12-17):

- Mealie — 14,182 stars, AGPL-3.0 — <https://github.com/mealie-recipes/mealie>
- Tandoor Recipes — 8,781 stars, AGPL-3.0 + Commons Clause —
  <https://github.com/TandoorRecipes/recipes>
- KitchenOwl — 3,940 stars, AGPL-3.0 —
  <https://github.com/TomBursch/kitchenowl>
- Grocy — 9,769 stars, MIT — <https://github.com/grocy/grocy>
- ReciPath — 14 stars, MIT — <https://github.com/Cunibon/recipath>
- Self-hosted comparisons:
  <https://cooklang.org/blog/42-tandoor-vs-mealie-vs-kitchenowl/>,
  <https://cooklang.org/blog/18-open-source-recipe-managers-2026/>,
  <https://savorum.app/compare/self-hosted-recipe-managers/>,
  <https://dev.to/selfhostingsh/recipes-2mh1>,
  <https://selfhosting.sh/replace/allrecipes/>,
  <https://hostedsoftware.org/categories/recipe-management/>

Reddit: searched 2026-12-17 (`site:reddit.com` recipe-manager queries);
no usable results returned — **unverified**, no Reddit claims cited.
