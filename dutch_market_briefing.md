# Briefing: Dutch Version of `ai-job-search`

## Executive Summary

The repository is a Claude Code based job-search operating system. It is not primarily a web app. The core flow is:

1. `/setup` builds a structured candidate profile from documents, a pasted CV, or an interview.
2. `/scrape` searches job portals, deduplicates listings, and ranks quick matches.
3. `/apply <url or posting>` evaluates fit, drafts a tailored CV and cover letter in LaTeX, runs a reviewer agent, revises, compiles PDFs, and checks layout.
4. `/expand`, `/upskill`, `/add-template`, salary lookup, and `job_search_tracker.csv` support profile enrichment, career planning, template customization, benchmarking, and tracking.

The repo is already partly designed for localization: the application workflow is country-agnostic, while the search adapters and query templates are Danish-specific. The Dutch version should therefore be a market localization and adapter build, not a full rewrite.

Primary change: replace the Danish job-board layer and Danish-market assumptions with Dutch portals, Dutch job language, Dutch salary/contract norms, and Dutch CV/application conventions.

## What The Current Repo Does

Source: [MadsLorentzen/ai-job-search README](https://github.com/MadsLorentzen/ai-job-search)

| Area | Current behavior | Dutch impact |
|---|---|---|
| Profile setup | Builds `CLAUDE.md` and seven skill files from CV, LinkedIn, diplomas, references, past applications, or interview | Mostly reusable. Add Dutch-specific fields: Dutch education level, language level, work authorization, commute, salary expectations, contract preference |
| Job scraping | Uses `.claude/skills/job-scraper` plus `.agents/skills/*` portal CLIs | Main localization work. Danish portals must be replaced or supplemented |
| Application workflow | `/apply` evaluates fit, drafts CV and cover letter, sends to reviewer, revises, compiles PDFs | Reusable. Change language policy, Dutch motivation-letter norms, CV style, contract/salary evaluation |
| Salary lookup | `salary_lookup.py` reads user-provided `salary_data.json`; Danish normalization baked into company-name matching | Reusable pattern. Replace Danish legal suffix/noise handling and output labels with Dutch norms |
| Templates | CV uses `moderncv`; cover letter uses custom `cover.cls`; `/add-template` can register alternatives | Reusable, but Dutch ATS and "motivatiebrief" templates should be added |
| Tracker | CSV tracks applications | Reusable. Add columns for Dutch application channels, salary, hours, contract type, language, CAO, recruiter/intermediary |

## Dutch Market Assumptions To Build Around

### Job sources

For a Dutch fork, prioritize a mix of broad aggregators, official sources, and specialized channels:

| Priority | Source | Why it matters | Integration recommendation |
|---|---|---|---|
| P0 | LinkedIn Jobs | Original repo already has a country-agnostic LinkedIn public jobs adapter. LinkedIn exposes Dutch location filters, remote/hybrid/on-site filters, and large Netherlands result volumes. Source: [LinkedIn jobs in Netherlands](https://www.linkedin.com/jobs/jobs-in-netherlands) | Reuse existing `linkedin-search`; configure `--location "Netherlands"`, cities, and remote modes |
| P0 | werk.nl / UWV | Official public job portal. Search page is important for coverage and public-sector/regulated employment visibility. A government data request says there was no official all-vacancy API and that data was not available in the requested API form, though scraping may be possible. Source: [data.overheid.nl request for Werk.nl vacancies](https://data.overheid.nl/community/datarequest/vacatures-werk-nl) | Build a careful scraper only if allowed by current terms and robots behavior; otherwise use web search fallback and manual fetch |
| P1 | Werkzoeken.nl | Has published API documentation: REST API, JSON responses, documented rate limits and pagination. Source: [Werkzoeken.nl API documentation](https://www.werkzoeken.nl/doc/) | Best first "proper API" adapter if credentials/access are acceptable |
| P1 | Nationale Vacaturebank | Major Dutch job board with location, branch, popular search terms, salary tools, and broad categories. Source: [Nationale Vacaturebank](https://www.nationalevacaturebank.nl/) | Start with site-search queries and URL fetch; only build scraper after checking terms and stable selectors |
| P1 | Indeed.nl | Broad aggregator and heavily used job-search surface. Source: [Indeed Netherlands](https://nl.indeed.com/) | Prefer low-volume web search/manual fetch; avoid bulk scraping |
| P2 | Intermediair, Monsterboard, Jobbird, Glassdoor, Magnet.me, YoungCapital, Randstad, Yacht, Tempo-Team, sector boards | Useful by segment: professionals, students, staffing, tech, healthcare, government | Add later as optional adapters or site-search templates |
| P2 | Werkenbijdeoverheid.nl and company career pages | Important for government/public sector and direct applications | Add site-search templates and company-monitoring mode |

### Salary and employment norms

The Dutch evaluation layer should understand that compensation is usually framed as gross monthly salary, hours per week, holiday allowance, pension, bonuses, travel allowance, and sometimes CAO scale. Holiday allowance is mandatory and normally at least 8 percent of gross annual salary. Source: [Business.gov.nl holiday allowance](https://business.gov.nl/staff/terms-of-employment/paying-holiday-allowance-to-your-staff/)

CBS publishes CAO wage and contractual working-hours indices, including wages per month/hour with and without special payments. Source: [CBS CAO wages and working hours](https://www.cbs.nl/en-gb/figures/detail/85663ENG)

Add these concepts to the fit score and salary benchmark:

- Gross monthly salary range: `EUR x-y gross/month`.
- Holiday allowance: `8% vakantiegeld`, included or excluded.
- 13th month / eindejaarsuitkering.
- Pension contribution.
- Travel allowance / mobility budget / NS Business Card / lease car.
- Working hours: 32, 36, 38, or 40 hours.
- Contract type: permanent (`vast`), temporary (`tijdelijk`), agency (`uitzend`), secondment (`detachering`), freelance (`zzp`), internship (`stage`), traineeship, side job (`bijbaan`).
- CAO and salary scale: for government, healthcare, education, transport, public sector, and many larger employers.
- Notice period and availability date.

### CV and letter conventions

Dutch CV guidance often expects a short, scannable CV, tailored keywords, PDF output, anti-chronological experience, and a concise profile. Tilburg University recommends a maximum of 2 A4 pages, preferably 1, scannable bullets, job-posting keywords, PDF export, and tailoring to the advertisement. Source: [Tilburg University CV guidance](https://www.tilburguniversity.edu/students/career/your-career-path/cv)

For this repo, use two template modes:

| Mode | Use when | Rules |
|---|---|---|
| ATS/simple Dutch CV | Most online applications, recruiters, larger companies, ATS-heavy portals | No photo by default, simple layout, minimal icons, 1-2 pages, Dutch or English matching posting, no unnecessary personal data |
| Human Dutch CV | Smaller companies, creative roles, Dutch-facing roles where a warmer CV is normal | Optional photo, interests section allowed, still keep content concise and job-relevant |

Recommended default: ATS/simple. Never include BSN, marital status, or sensitive personal data. Date of birth and photo should be opt-in, not default. The repo should ask before adding them.

Language policy should change:

| Current repo | Dutch version |
|---|---|
| CV is always English | CV language should match the posting or the user's market strategy. English for international/tech jobs; Dutch for Dutch-language public sector, healthcare, education, operational, and local roles |
| Cover letter matches posting language, Danish or English | Motivation letter (`motivatiebrief`) matches posting language: Dutch or English |
| "Dear Hiring Manager" fallback | Dutch fallback: `Geachte heer/mevrouw,` for formal letters, or `Beste [naam/team],` where the posting/company tone supports it |

### Education and profile vocabulary

Add Dutch education and labor-market vocabulary:

- Education levels: MBO, HBO, WO, associate degree, bachelor, master, PhD/promotie.
- Dutch/international equivalence: do not over-translate degrees; keep official degree name plus recognized level.
- Language proficiency: Dutch and English with CEFR levels where known.
- Work authorization: EU citizen, visa/sponsorship required, highly skilled migrant status if relevant, but avoid collecting unnecessary immigration data.
- Regions: Randstad, Noord-Holland, Zuid-Holland, Utrecht, Noord-Brabant, Gelderland, Overijssel, Limburg, Groningen, Friesland, Drenthe, Zeeland, Flevoland.
- Commute modes: public transport, bicycle, car, hybrid office rhythm, relocation willingness.

## Product Design For The Dutch Version

Positioning:

> A Claude Code job-search assistant for the Dutch market that finds relevant roles across Dutch job boards, evaluates fit against a verified profile, produces Dutch-appropriate CVs and motivation letters, and tracks applications with salary, contract, and CAO awareness.

The product should not pretend to apply automatically. It should prepare high-quality materials and keep the human in control. This is especially important because the original repo's strength is verified claims and review loops, not blind automation.

## Required Repository Changes

### 1. Rename and re-scope market-specific skills

Create new skills:

- `.agents/skills/werkzoeken-search`
- `.agents/skills/werk-search` or `.agents/skills/uwv-werk-search`
- `.agents/skills/nationalevacaturebank-search`
- Optional later: `.agents/skills/indeed-nl-search`, `.agents/skills/intermediair-search`, `.agents/skills/werkenbijdeoverheid-search`

Keep:

- `.agents/skills/linkedin-search`

Replace Danish trigger language in every Dutch skill:

- "jobs in the Netherlands"
- "vacatures"
- "vacature zoeken"
- "baan zoeken"
- "werk zoeken"
- "solliciteren"
- "motivatiebrief"
- "cv"
- "data engineer Amsterdam"
- "software developer Utrecht"
- "zzp opdracht"
- "detachering"
- "stage"
- "traineeship"

### 2. Update `/setup`

In `.claude/commands/setup.md`, Section 9 currently names Danish portals. Replace that interview with Dutch-market configuration:

- Target role titles in Dutch and English.
- Target job language: Dutch, English, either.
- Dutch language level required or acceptable.
- Cities/regions: Amsterdam, Rotterdam, Den Haag, Utrecht, Eindhoven, Groningen, Arnhem/Nijmegen, Randstad, province list.
- Commute radius and hybrid/on-site preference.
- Contract preferences: vast, tijdelijk, detachering, zzp, uitzend, stage, traineeship.
- Hours: 24/28/32/36/40.
- Salary baseline: gross monthly, annual total, minimum acceptable, holiday allowance assumptions.
- Public sector/CAO interest.
- Portals: LinkedIn, werk.nl, Werkzoeken.nl, Nationale Vacaturebank, Indeed.nl, Intermediair, Monsterboard, company career pages.

Also update the documents extraction path:

- Dutch diplomas and transcripts.
- Dutch reference letters.
- Past `motivatiebrief` and `cv` examples.
- LinkedIn export in Dutch or English.

### 3. Replace `.claude/skills/job-scraper/search-queries.md`

Create Dutch query categories:

```markdown
# Search Queries for Dutch Job Scraper

## Search Sites
Primary:
- linkedin.com/jobs
- werk.nl
- werkzoeken.nl
- nationalevacaturebank.nl
- indeed.com / nl.indeed.com

Secondary:
- intermediair.nl
- monsterboard.nl
- jobbird.com
- werkenbijdeoverheid.nl
- company career pages

## Priority 1: Primary Role
site:linkedin.com/jobs "[PRIMARY_TITLE]" "Netherlands"
site:werk.nl "[PRIMARY_TITLE]" "[CITY]"
site:nationalevacaturebank.nl "[PRIMARY_TITLE]" "[CITY]"
site:nl.indeed.com "[PRIMARY_TITLE]" "[CITY]"

## Priority 2: Dutch Title Variants
"[DUTCH_TITLE]" vacature "[CITY]"
"[ENGLISH_TITLE]" vacature "[CITY]"
"[KEY_SKILL]" "[CITY]" vacature

## Priority 3: Contract/Hours
"[TITLE]" "32 uur" "[CITY]"
"[TITLE]" hybride "[CITY]"
"[TITLE]" zzp opdracht
"[TITLE]" detachering

## Priority 4: Sector/CAO
"[TITLE]" overheid
"[TITLE]" zorg
"[TITLE]" onderwijs
"[TITLE]" scale OR schaal OR CAO
```

### 4. Update `/apply`

Change Step 0 extraction:

- Extract salary range, gross/month vs annual, working hours, contract type, CAO/salary scale, remote/hybrid policy, language requirement, driving license, work authorization hints, application channel, recruiter/intermediary.

Change Step 1 evaluation:

- Add Dutch-market fit dimensions:
  - Language fit.
  - Commute/hybrid fit.
  - Contract/hours fit.
  - Salary/CAO fit.
  - Degree-level fit: MBO/HBO/WO.
  - Sponsorship/work authorization fit if relevant.

Change Step 2 drafting:

- Rename cover letter concept to motivation letter in Dutch contexts.
- Make CV language configurable, not always English.
- Add Dutch salutations and closings.
- Add Dutch tone rules: direct, concrete, modest but not apologetic, role-specific motivation, no inflated claims.
- Add explicit "do not include photo/date of birth unless configured" rule.

Change Step 3 reviewer:

- Reviewer should research company Dutch/English website, "werken bij" page, values, CAO/sector if relevant, and whether the role is direct employer vs recruiter/intermediary.

Change Step 5 PDF verification:

- Keep the mandatory compile-and-inspect loop.
- Add Dutch-specific PDF checks:
  - Dutch diacritics and euro symbols render correctly.
  - No broken hyphenation in Dutch words.
  - CV remains 1-2 pages based on configured mode.
  - Motivation letter remains 1 page.

### 5. Update profile skill files

| File | Dutch version changes |
|---|---|
| `01-candidate-profile.md` | Add Dutch education level, language proficiency, work authorization, commute, availability, contract/hour preferences |
| `02-behavioral-profile.md` | Reusable; add Dutch workplace preference cues if the user has them |
| `03-writing-style.md` | Add Dutch and English style rules; forbid AI-sounding Dutch; define formal vs informal address |
| `04-job-evaluation.md` | Add salary, CAO, contract, language, commute, HBO/WO/MBO scoring |
| `05-cv-templates.md` | Add ATS/simple Dutch CV and optional human Dutch CV template logic |
| `06-cover-letter-templates.md` | Add Dutch `motivatiebrief` structures |
| `07-interview-prep.md` | Add Dutch interview prep, STAR in Dutch, salary/contract negotiation prep |

### 6. Update salary tooling

Keep the current BYO-data pattern. Replace Danish-specific normalization:

Current Danish stripping examples:

- `A/S`, `ApS`, `I/S`, `Danmark`, Nordic variants.

Dutch normalization should strip or normalize:

- `B.V.`, `BV`, `N.V.`, `NV`, `V.O.F.`, `VOF`, `C.V.`, `CV`, `Stichting`, `Cooperatie`, `U.A.`, `Nederland`, `Netherlands`, `Group`, `Holding`, city suffixes.

Expected salary data shape should support:

```json
{
  "company": "Example B.V.",
  "city": "Amsterdam",
  "sector": "ICT",
  "cao": null,
  "categories": {
    "software_engineer": {
      "count": 12,
      "gross_month_min": 4200,
      "gross_month_median": 5200,
      "gross_month_max": 6500,
      "hours_per_week": 40,
      "holiday_allowance_included": false,
      "pension_note": "employer contribution unknown"
    }
  }
}
```

Output should say:

- Gross monthly salary.
- Estimated annual including 8% holiday allowance.
- Whether holiday allowance is included or excluded.
- Hours normalization: compare 32/36/40-hour offers fairly.
- CAO scale if available.

### 7. Update tracker

Replace or extend `job_search_tracker.csv` columns:

```csv
date_found,date_applied,status,company,role,portal,url,location,remote_policy,language,contract_type,hours_per_week,salary_min_gross_month,salary_max_gross_month,holiday_allowance_included,cao_or_scale,recruiter_or_direct,next_action,deadline,notes
```

### 8. Add Dutch application templates

Create at least these templates:

- `templates/dutch_ats_cv/`
- `templates/dutch_motivation_letter_formal/`
- `templates/dutch_motivation_letter_modern/`

Rules:

- `Geachte heer/mevrouw,` as safe formal fallback.
- `Beste [naam],` when named contact and company tone are informal.
- Closing:
  - Formal: `Met vriendelijke groet,`
  - Warmer: `Hartelijke groet,`
- Avoid generic phrases like "met veel enthousiasme" unless justified by the user's actual motivation.
- Use evidence-led paragraphs: fit, motivation, contribution, closing.

## Adapter Implementation Plan

### Adapter contract

Every Dutch portal CLI should emit the same normalized JSON:

```ts
type JobResult = {
  id: string;
  source: "linkedin" | "werk" | "werkzoeken" | "nationalevacaturebank" | "indeed" | string;
  title: string | null;
  company: string | null;
  location: string | null;
  date: string | null;
  deadline: string | null;
  url: string;
  applyUrl: string | null;
  description: string | null;
  employmentType: string | null;
  hours: string | null;
  salary: string | null;
  remotePolicy: string | null;
  language: "nl" | "en" | "mixed" | "unknown";
};
```

### First build order

1. Reuse existing LinkedIn adapter and test Netherlands/city queries.
2. Build `werkzoeken-search` if API access is acceptable.
3. Build a conservative `werk-search` proof of concept for werk.nl using public pages or web-search fallback, because official all-vacancy API access is not available in the requested form per data.overheid.nl.
4. Add `nationalevacaturebank-search` as site-search/manual fetch first.
5. Add optional adapters by target audience.

### Deduplication

Current dedupe should be strengthened:

- URL canonicalization.
- Company + normalized title + city.
- Recruiter repost detection: same description but different agency.
- Source priority: direct employer listing beats aggregator listing.
- Expired listing detection via deadline and page status.

## MVP Definition

The Dutch MVP is complete when:

1. `/setup --section search` asks Dutch-market questions and writes Dutch search config.
2. `/scrape` searches LinkedIn Netherlands plus at least one Dutch source beyond LinkedIn.
3. `/scrape` returns normalized results with title, company, location, date, URL, deadline if available, salary/hours/contract if available.
4. `/apply` can process a Dutch posting and produce:
   - Dutch fit evaluation.
   - Dutch or English CV according to configured language policy.
   - Dutch `motivatiebrief` when posting is Dutch.
   - PDFs that compile and visually pass.
5. Salary evaluation uses Dutch gross monthly terminology and 8% holiday allowance logic.
6. Tracker captures Dutch fields: hours, contract type, salary, CAO, language, remote policy.

## Risks And Decisions

| Risk | Why it matters | Decision |
|---|---|---|
| Portal scraping terms | LinkedIn, Indeed, and some job boards restrict automated access | Keep volume low, prefer APIs where available, use web search/manual fetch fallback, do not commercialize scraping without legal review |
| werk.nl API gap | Official all-vacancy API is not available in the requested form according to data.overheid.nl | Treat werk.nl as a careful scraper or fallback source, not the first "clean API" |
| Dutch vs English applications | Dutch tech/international jobs often accept English; public/local roles often expect Dutch | Make language per posting and per user strategy |
| CV photo/personal data | Dutch guidance varies; ATS can dislike images and unnecessary personal data increases privacy risk | Default no photo/date of birth; opt-in only |
| Salary comparability | Dutch offers differ by hours, holiday allowance, CAO, pension | Normalize salary by hours and holiday allowance before comparing |
| Recruiter duplication | Dutch portals often repost the same job through agencies | Deduplicate on company/title/location/description, and prefer direct employer URLs |

## Suggested Rollout

### Phase 1: Localization without new scrapers

- Update `/setup`, `search-queries.md`, profile files, evaluation framework, Dutch templates, tracker columns.
- Reuse LinkedIn adapter.
- Add web-search queries for werk.nl, Nationale Vacaturebank, Indeed.nl, Intermediair.

### Phase 2: First Dutch adapter

- Build `werkzoeken-search` against documented REST/JSON API if API access is viable.
- Normalize output to the shared `JobResult`.
- Add tests for pagination, rate limits, date parsing, salary strings, and Dutch title variants.

### Phase 3: Official/public-sector coverage

- Add `werk-search` or `werkenbijdeoverheid-search`.
- Add CAO/scale parsing to `/apply` evaluation.
- Add government/public-sector motivation-letter style.

### Phase 4: Market depth

- Add Nationale Vacaturebank/Indeed/Intermediair adapters only where terms and stability allow.
- Add target-company monitoring.
- Add skill-gap trend reports by Dutch market segment.

## Recommended File Checklist

| Path | Action |
|---|---|
| `README.md` | Rebrand as Dutch-market fork; update prerequisites and portal list |
| `SETUP.md` | Dutch setup instructions, portal credentials if any, LaTeX notes |
| `.claude/commands/setup.md` | Replace Danish search interview with Dutch questions |
| `.claude/commands/apply.md` | Dutch extraction, scoring, language, salary, CV/letter rules |
| `.claude/skills/job-scraper/SKILL.md` | Rename Denmark wording to Netherlands wording |
| `.claude/skills/job-scraper/search-queries.md` | Replace with Dutch query strategy |
| `.claude/skills/job-application-assistant/03-writing-style.md` | Add Dutch tone and phrase guidance |
| `.claude/skills/job-application-assistant/04-job-evaluation.md` | Add Dutch market scoring dimensions |
| `.claude/skills/job-application-assistant/05-cv-templates.md` | Add Dutch ATS/human CV variants |
| `.claude/skills/job-application-assistant/06-cover-letter-templates.md` | Add Dutch motivation-letter templates |
| `.agents/skills/linkedin-search` | Keep; add Netherlands examples |
| `.agents/skills/werkzoeken-search` | New adapter |
| `.agents/skills/werk-search` | New adapter or web-search fallback |
| `.agents/skills/nationalevacaturebank-search` | New adapter or site-search fallback |
| `salary_lookup.py` | Dutch normalization and output labels |
| `tools/README_SALARY_TOOL.md` | Dutch salary-data schema and sources |
| `job_search_tracker.csv` | Add Dutch market columns |

## Bottom Line

The Dutch version is very feasible because the repo has a clean separation between the general application workflow and market-specific job search skills. The right first move is not to translate every string. It is to preserve the drafter-reviewer and PDF-verification engine, then rebuild the market layer around Dutch portals, Dutch CV/letter norms, gross monthly salary logic, CAO awareness, contract types, language expectations, and commute/region filtering.

Build the Dutch fork in this order: localized setup and templates, LinkedIn Netherlands reuse, one clean Dutch API/search adapter, salary/tracker localization, then broader portal coverage.
