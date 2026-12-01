# Should we sell MenuFit?
Decision memo • 1 December 2026 • USD • Worldwide Roblox Studio developer audience

## Investment decision

Fund a private technical trial with time. Keep the entire $100 available. The best evidence for UI checking is also the strongest evidence against a generic paid scanner: competitors already offer the exact workflow we first contemplated. A narrower product might earn a fee if it shows a reproducible defect tied to an actual language, UI object and device width and saves enough time every release. The first build tests the measurement and matching assumptions cheaply.

The likely first buyer is the person responsible for the interface of a multilingual game that already has menus, frequent releases and access to translation data. A solo creator with one English-only menu gets little value. A team with hundreds of runtime-generated controls may want this badly, yet the current design-time scanner will miss those controls. Commercial fit depends on reaching creators between those extremes.

## Research method and strength of evidence

Reviewed marketplace listings and creator documentation for responsive UI, localization, building and animation. Used developer discussions to identify workflows and free substitutes. This is a targeted English-language competitive scan. Listing prices are snapshots from pages indexed on different dates. Ratings measure owner activity, author-reported installs measure distribution, and listings measure supply. None establishes monthly paid unit sales. No public evidence reviewed establishes keyword volume, conversion, TAM or net income for this niche. Offline and non-English competitors are underrepresented.

| Alternative | Evidence and implication |
| --- | --- |
| GameShip | $4.99 listing. Scans visible StarterGui elements across devices, including localization growth. Closest direct alternative. Scanning the whole project or flagging long strings alone is weak differentiation. [Store listing](https://create.roblox.com/store/asset/74306114545525) |
| DeviceLab | Listing showed $9.99 and zero reviews in the retrieved snapshot. Offers multi-device previews, clipping warnings and source navigation. A preview dashboard would compete on an established feature set. [Store listing](https://create.roblox.com/store/asset/85509999390884/DeviceLab-Mobile-MultiDevice-UIGUI-Preview) |
| UILint | The author reported over 1,500 installs of the free linter. Its Studio workflow scans a selected screen and its paid offering adds design-tool integration. This is adoption evidence for free linting. An install gives no evidence of willingness to pay for localized overflow. [Developer announcement](https://devforum.roblox.com/t/4921926) |
| Roblox UI Checker | Free, open-source whole-project or selection scan. Useful baseline when timing a manual review and comparing false positives. [Project](https://github.com/Cliking2/Roblox-UI-Checker) |
| Roblox Player Emulator | Included in Studio. Can change locale and elongate translated text. Manual visual checks already cover much of the job for small projects. Any paid feature should shorten the search for defects and preserve the context needed to fix them. [Testing modes](https://create.roblox.com/docs/studio/testing-modes) |
| Localization Extractor | Advertised at $7.99 on itch.io with string extraction and coverage checks. Adjacent workflow and different acquisition channel. It makes selling a generic CSV export a weak strategy. [Listing](https://hamzazahigames.itch.io/roblox-localization-extractor) |

A developer tutorial documents menu controls being translated unexpectedly. A separate developer describes the repetitive work of associating dialog strings with their source. These support the existence of localization workflow problems. Neither author requested this exact product. [Tutorial](https://devforum.roblox.com/t/4282362) · [Feature request](https://devforum.roblox.com/t/4338995)

## Why this niche ahead of the alternatives?

| Category | Actual market signal | Budget and execution judgment |
| --- | --- | --- |
| Animation | Moon Animator 2 had more than 1,800 owner reviews and a $19.99 sale listing. Historical free users make revenue estimates unreliable. [Listing](https://create.roblox.com/store/asset/4725618216/Moon-Animator-2) | Building an editor means supporting rigs, keyframes and animation workflows. Stronger category adoption, much more engineering and support. |
| Map building | Contour Terrain already offers editable roads, parking bays, slopes and terrain. Its creator advertised an earlier release at $6.99. [Developer thread](https://devforum.roblox.com/t/4875253) | A single truck depot has a narrower audience. Catching up with the existing toolkit requires more geometry, interaction design and visual QA. |
| Localized UI testing | Multiple free scanners and a $4.99 direct rival. Official tooling already includes locale emulation. | A targeted experiment can be built in a small workspace and evaluated against the renderer. A positive result justifies deeper localization work; substitute tools make a generic release unattractive. |

## Product and technical risks

A useful finding reads “Inventory → Title, German, phone viewport.” The first version can produce that from a real local table entry. A separate 30% width stress test covers source strings without usable entries. Mixing those two signals would exaggerate accuracy. The plugin labels them separately.

Three things could kill the business. First, target developers may keep translations in Roblox’s cloud or resolve UI at runtime. A scanner with zero matches for those projects has little value. Second, real layouts often include wrapping, scale constraints and custom fonts. Skipping them avoids false confidence but may exclude the buyer’s most important screen. Third, users may find a free tool adequate even if ours is more precise. Count all three before expanding engineering scope. Roblox documents both manual cloud translation and local localization objects. [Manual translations](https://create.roblox.com/docs/production/localization/manual-translations) · [LocalizationTable](https://create.roblox.com/docs/reference/engine/classes/LocalizationTable)

A prospective paid feature is comparing two scans and showing newly broken translations after a menu or language update. A release checklist would then have repeat value. This feature is unbuilt. Verify comparable plugins against the same fixtures before claiming an exclusive capability.

## Pricing and economics

Proposed first paid test: $4.99 one-time, matching the nearest competitor. Revisit $9.99 only after measuring time saved by language-specific regression reporting. The table shows gross receipts for hypothetical units at one price, before processing costs, taxes, reimbursements and developer time.

| Units | At $4.99 | At $9.99 |
| ---: | ---: | ---: |
| 0 | $0 | $0 |
| 5 | $24.95 | $49.95 |
| 20 | $99.80 | $199.80 |
| 50 | $249.50 | $499.50 |

At $4.99, even 20 sales fall short of $100 gross. For actual profitability track realized payout minus cash expenses, then subtract development and support hours valued at your chosen hourly rate. Keep hosting, ads and subscriptions at $0 for the pilot. Store distribution lets someone purchase without contacting you. Maintenance, QA, customer issues and seller-account operation remain ongoing work. [Creator Store policy and economics](https://create.roblox.com/docs/production/creator-store)

## Organic launch experiment

1. **Technical trial.** Run the included fixture, compare its findings with Studio, then try three representative menus you have permission to use. Record visible label count, checked count, skipped reasons, eligible table matches and verified findings. The supplied demo establishes correctness on known inputs; separate menus establish coverage.
2. **Competitive trial.** Run Studio’s free emulator and one free scanner on those menus. Time how long it takes to identify the same element and language. Record whether they already return the same actionable result. Stop or change scope if they do so just as quickly.
3. **Private pass criteria.** Proposed thresholds, chosen for the experiment: at least 80% of visible text controls measured in the target sample, at least 9 of 10 reported overflow cases reproducible under an equivalent content width, and one translated defect the baseline missed or took materially longer to locate. For small samples keep raw counts. Exclude width-risk predictions from confirmed defects.
4. **Listing test.** Once payout eligibility and technical gates are satisfied, publish an English listing with a literal searchable title such as “MenuFit – Translated Menu Text Checker.” Show a real before/after screenshot and supported control types. Use Store search alone for a 30-day trial. The Creator Hub and Studio Toolbox provide discovery. Results placement and buyer traffic are uncertain. [Toolbox](https://create.roblox.com/docs/projects/assets/toolbox)
5. **Decision after 30 days.** Record observed sales, reimbursements, support time and any organic feedback. As a proposed spending rule, three independent paid sales are enough to investigate a second version. Zero sales and no exposure data leave demand unresolved. Check whether the listing is findable for relevant queries before changing the product. A listing with meaningful exposure and no purchases suggests revisiting price or value. Avoid inferring impressions from game analytics or attributing every purchase to search when the dashboard lacks attribution.

## Seller operations and ownership

Buyer geography and seller eligibility are separate. Roblox requires supported residency, account verification, two-step verification and Stripe onboarding with banking details. Linked-bank payouts follow Roblox’s schedule. Apple Pay and Visa are insufficient evidence of seller eligibility. Public material reviewed does not confirm Uzbekistan for this Roblox arrangement. Use accurate details in the official account flow. Roblox specifies a parent/guardian Stripe process for creators aged 13–17. No ID or bank details belong in this workspace. [Official requirements](https://create.roblox.com/docs/production/creator-store) · [Account-specific check](https://create.roblox.com/settings/eligibility/priced-assets)

You own the account and decide on pricing, release and spending. Development assistance can cover implementation, debugging, fixtures, research and listing copy. The current project is private and has no ongoing background operator. The next release decision is whether the fixture passes and whether realistic menus produce enough trustworthy localized findings.
