<p align="center">
  <img src="claude_animation.gif" alt="Claude Job Search Assistant" width="200">
</p>

# AI Job Search — Vincent Brand (Dutch market)

Personal job-hunt workspace for Vincent Brand, run through [Claude Code](https://claude.com/claude-code) and localized for the **Dutch job market**. Based on [MadsLorentzen/ai-job-search](https://github.com/MadsLorentzen/ai-job-search), which built the original framework for the Danish market.

## What this is

This is not an app — it is a **repository of structured instructions, profile data, and small tools** that turns a Claude Code session into a job application assistant. Claude reads the candidate profile checked into this repo and executes defined workflows against it:

- **Vacancy discovery** (`/scrape`) — searches Dutch job sources (LinkedIn via a bundled CLI; Indeed.nl, Werkzoeken.nl, Nationale Vacaturebank, werk.nl, Intermediair via web search), deduplicates against earlier runs and the tracker, and presents new matches ranked by fit.
- **Fit evaluation** — scores a vacancy against the profile on skills, experience, culture, and career alignment, plus Dutch-market factors: posting language, contract type (vast/tijdelijk/detachering/zzp), hours per week, salary normalized for vakantiegeld, CAO/schaal, commute/hybrid policy, and direct employer vs. recruiter.
- **Application drafting** (`/apply`) — writes a tailored CV (LaTeX/moderncv) and cover letter or motivatiebrief (LaTeX/cover.cls) **in the posting's language**, has a second Claude agent research the company and critique the drafts, revises, compiles both PDFs, and visually inspects them until the layout is right (CV exactly 2 pages, letter exactly 1).
- **ATS verification** — extracts the compiled CV's text layer with `pdftotext` and checks it the way an applicant-tracking system parses it: contact details as literal text, sane reading order, keyword coverage against the posting.
- **Interview preparation** — STAR examples drawn from Vincent's real experience, tough-question prep, and roleplay (in Dutch or English).
- **Supporting tools** — an application tracker CSV with Dutch-market columns, an optional salary benchmark lookup (`salary_lookup.py`, bring your own data), and `/upskill` skill-gap analysis against tracked postings.

### The honesty rules

Two constraints are enforced throughout the workflows, and they are the main reason this setup is trustworthy enough to use:

1. **No fabrication.** Every claim in a CV or letter is checked against the profile in this repo. Posting keywords the profile doesn't support are reported as gaps, never stuffed in. Company-specific claims must be independently verified before they appear in a letter.
2. **No auto-applying.** The system prepares materials and keeps the human in control. Nothing is ever submitted anywhere; Vincent reviews and sends every application himself.

### Target roles (encoded in `CLAUDE.md`)

1. **Leadership / Product Owner in AI** — AI Product Owner, AI Product Lead, Head of AI/Innovation
2. **Engineering Manager with AI** — leading teams that build with AI
3. **Agentic development** — hands-on development *only* when the work centers on agentic systems / implementing agents

Generic development roles (full-stack, frontend, data engineering without an AI core) are out of scope: `/scrape` filters them out and `/apply` scores them Weak Fit regardless of tech-stack match.

## What it does *not* do — honest limitations

- **Scraping is best-effort.** Only LinkedIn has a real CLI integration; the other Dutch boards are covered through web search, which misses postings and can't paginate. Many portals block automated fetching entirely — for those, paste the vacancy text into `/apply` by hand. `/add-portal` can build a proper CLI per board (Werkzoeken.nl, with documented API endpoints, is the best first candidate), but none has been built yet.
- **The LinkedIn CLI is ToS-gray.** It uses LinkedIn's public guest endpoints; automated access is against LinkedIn's terms. Personal use only, low volume.
- **The salary benchmark is empty until fed.** `salary_lookup.py` needs a `salary_data.json` you assemble yourself (CBS/CAO tables, Glassdoor, Intermediair salariskompas, own research). Without it the step is skipped silently.
- **Evaluation quality is capped by open profile gaps.** Salary baseline, commute limits, and deal-breakers are still `[TODO]` (see [Maintaining the profile](#maintaining-the-profile)) — until filled in, the fit evaluation flags these dimensions instead of scoring them.
- **The behavioral profile is inferred**, not from a formal assessment. It is labeled as such in `02-behavioral-profile.md` and should be reviewed before leaning on it in interviews.

## Setup

### 1. Check the toolchain

```bash
make check
```

Prints ✓/✗ per tool with install hints. Full requirements:

| Tool | Needed for | Install (macOS) |
|------|-----------|-----------------|
| `claude` | everything | [claude.com/claude-code](https://claude.com/claude-code) |
| `python3` (3.10+) | salary lookup | preinstalled / `brew install python` |
| `bun` | LinkedIn search CLI | `brew install oven-sh/bun/bun` |
| `lualatex` + `xelatex` | compiling the CV / cover letter PDFs — **mandatory for `/apply`'s verification loop** | `brew install --cask mactex-no-gui`, then restart the terminal |
| `pdftotext` | ATS text-layer check (optional; degrades gracefully) | `brew install poppler` |

> As of July 2026, `bun` and LaTeX were **not yet installed** on this machine — `/apply` will draft `.tex` files but cannot compile-verify them until MacTeX is present. Run `make check` to see where things stand now.

### 2. Install the LinkedIn CLI types (optional)

```bash
make install
```

The CLI itself has zero runtime dependencies and runs with plain `bun`; this only pulls TypeScript dev types.

### 3. Put the repo under version control (recommended)

This folder is **not yet a git repository**. A `.gitignore` is already in place and tuned so that personal data never gets committed — generated applications (`cv/main_*.tex`, `cover_letters/cover_*.tex`), all PDFs, `documents/` contents, `job_search_tracker.csv`, `salary_data.json`, and scraper state are all excluded. To version the framework and profile files:

```bash
git init && git add -A && git commit -m "Dutch-market workspace"
```

### 4. Optional: salary data

Create `salary_data.json` in the repo root (format documented in `tools/README_SALARY_TOOL.md`; Excel converter in `tools/convert_salary_excel.py`). Record **gross monthly salary**, the **hours per week** it assumes, and **whether 8% vakantiegeld is included** — Dutch offers are not comparable otherwise.

There is no onboarding step: the profile is already populated from `documents/cv/VincentBrand-202607-NL.pdf`.

## Usage

Start Claude Code in the repo root:

```bash
claude
```

### Slash commands

| Command | What it does |
|---------|--------------|
| `/scrape` | Search all Dutch sources using the query strategy in `.claude/skills/job-scraper/search-queries.md`. Focused variants: `/scrape product owner`, `/scrape engineering manager`, `/scrape agentic`, `/scrape zzp`, `/scrape broad`. |
| `/apply <url>` | Full drafter-reviewer workflow for one vacancy (steps below). If the portal blocks fetching: `/apply <pasted posting text>`. |
| `/upskill [url]` | Skill-gap heatmap and learning plan against tracked postings (or one posting). Reports land in `upskill/`. |
| `/setup --section search` | Reconfigure search queries (roles, locations, contract types, portals) without redoing the profile. |
| `/add-portal <url>` | Investigate a job board, scaffold a CLI search skill for it, live-test, and wire it into `/scrape`. |
| `/add-template` | Register a custom LaTeX CV/letter template in place of the stock ones (stored under `templates/`). |
| `/expand` | Enrich the profile from public sources referenced in it (repos, portfolio, course syllabi). |
| `/reset profile\|documents\|all` | Wipe profile data and/or `documents/`; shows what will be deleted and requires typed confirmation. |

### What `/apply` does, step by step

1. **Parse** the posting and extract Dutch-market fields: salary (gross monthly; vakantiegeld included?), hours, contract type, CAO/schaal, remote policy, language requirement, direct employer vs. intermediair.
2. **Evaluate fit** against the profile and present a scored table with a verdict — then **ask before drafting**. Out-of-scope roles (see target roles) get flagged here.
3. **Draft** `cv/main_<company>.tex` and `cover_letters/cover_<company>_<role>.tex` in the posting's language. Dutch letters follow motivatiebrief conventions: `Geachte heer/mevrouw,` fallback, consistent u/je register, sober direct tone, `Met vriendelijke groet,`. Generated documents never contain a photo, birthdate, gender, or BSN.
4. **Review** — a second Claude agent (fresh context) researches the company and critiques the drafts; the drafter applies the useful feedback and independently verifies any company claims.
5. **Compile & inspect** — lualatex for the CV, xelatex for the letter; Claude reads the rendered PDFs and iterates until the CV is exactly 2 pages with no orphaned entries and the letter is exactly 1 page with consistent fonts.
6. **ATS check** — `pdftotext` extraction verified for parseability and posting-keyword coverage (in the posting's language). Gaps stay visible.
7. **Present** the result with a pass/fail verification checklist and the key tailoring decisions.

The reviewer step uses the agent defined in `.claude/agents/` alongside Claude Code's built-in general-purpose agent.

### Makefile reference

The `Makefile` wraps the shell commands used around the Claude workflows. `make` or `make help` lists everything; variables are passed as `make target VAR=value`.

| Target | Explanation |
|--------|-------------|
| `make check` | Toolchain check: ✓/✗ for claude, python3, bun, lualatex, xelatex, pdftotext, plus brew hints for anything missing. Run first on any new machine. |
| `make install` | `bun install` for the LinkedIn CLI (dev types only). |
| `make search Q="AI product owner"` | LinkedIn job search from the terminal without opening Claude. Options: `LOC="Utrecht, Netherlands"` (default `Netherlands`), `LIMIT=5` (default 10). Keep volume low. |
| `make cv` | Compile the master CV `cv/main_example.tex` with lualatex → `cv/main_example.pdf`. |
| `make cv COMPANY=coolblue` | Compile a tailored CV that `/apply` generated (`cv/main_coolblue.tex`). Lists available CVs if the file doesn't exist. |
| `make letter COMPANY=coolblue ROLE=po` | Compile a cover letter with xelatex (`cover_letters/cover_coolblue_po.pdf`). Both variables required; run bare to list available letters. |
| `make ats COMPANY=coolblue` | Show the compiled CV's embedded text layer (`pdftotext -layout`, paged in `less`) — exactly what an ATS reads. Use it to spot garbled glyphs, icon-only contact details, or scrambled ordering. Requires the CV to be compiled first. |
| `make salary Q="Alliander" CITY=Arnhem` | Company lookup in the salary benchmark data (`CITY` optional). Errors clearly if `salary_data.json` doesn't exist yet. |
| `make clean` | Delete LaTeX build artifacts (`.aux`, `.log`, `.out`, extracted `.txt`) from `cv/` and `cover_letters/`; keeps every `.tex` and `.pdf`. |

## What "Dutch market" means here, concretely

- **Language policy:** documents match the posting's language — Dutch posting → Dutch CV + motivatiebrief, English posting → English documents. Dutch writing rules (u/je, d/t, samenstellingen, no translated-English phrasing) live in `03-writing-style.md`.
- **Compensation literacy:** salaries are read as bruto maandsalaris; offers are normalized for hours per week (32/36/40) and 8% vakantiegeld before comparison; 13e maand, pension, and lease/travel budget are extracted; CAO and schaal are noted for public-sector/energy/healthcare roles.
- **Contract awareness:** vast, tijdelijk, detachering, uitzend, and zzp are distinguished. Vincent can work in loondienst or as zzp'er via his own practice (Moonlight Array); uitzend constructions on senior roles get flagged.
- **Recruiter detection:** direct-employer postings are preferred; intermediair/detacheerder posts are marked (often duplicated, less transparent).
- **Personal-data rules:** generated CVs never carry photo, birthdate, gender, marital status, or BSN. (Vincent's own master CV PDF is a warmer Dutch-style document with photo — that is his personal-branding artifact, not what this repo generates.)
- **Sources:** Dutch boards replace the upstream Danish ones. The four Danish portal CLIs are archived under `archive/danish-portals/` as worked examples for `/add-portal`.

## Repository map

```
ai-job-search/
├── Makefile                           # Shortcuts (see Makefile reference)
├── CLAUDE.md                          # Profile, target roles, Dutch conventions, verification checklist
├── SETUP.md                           # Detailed setup guide
├── .claude/
│   ├── commands/                      # /apply /setup /expand /add-template /add-portal /reset
│   ├── skills/
│   │   ├── job-application-assistant/ # 01 profile · 02 behavioral · 03 writing style · 04 evaluation
│   │   │                              # 05 CV templates · 06 letter templates · 07 interview prep
│   │   ├── job-scraper/               # /scrape orchestration + Dutch search queries
│   │   └── upskill/                   # /upskill skill-gap analysis
│   ├── agents/                        # Reviewer/research subagent definition
│   └── settings.json                  # Scoped Claude Code permissions
├── .agents/skills/linkedin-search/    # LinkedIn public-jobs CLI (zero runtime deps)
├── archive/danish-portals/            # Upstream Danish portal CLIs (kept as /add-portal references)
├── cv/main_example.tex                # Master moderncv CV with Vincent's data (tailored CVs: main_<company>.tex)
├── cover_letters/                     # cover.cls class + Lato/Raleway fonts (letters: cover_<company>_<role>.tex)
├── templates/                         # Custom templates registered via /add-template
├── documents/cv/VincentBrand-202607-NL.pdf   # Master CV PDF — source of truth for the profile
├── salary_lookup.py                   # Salary benchmark tool (BYO salary_data.json, Dutch name matching)
├── tools/                             # Salary data format docs + Excel→JSON converter
├── job_scraper/                       # Scraper state (seen_jobs.json, gitignored)
├── job_search_tracker.csv             # Application tracker, Dutch-market columns (gitignored)
├── upskill/                           # /upskill reports (gitignored)
├── conversation.md                    # Planning artifact: original analysis conversation
├── dutch_market_briefing.md           # Planning artifact: the localization briefing this fork implements
└── VincentBrand-202607-NL.pdf         # Working copy of the master CV (canonical copy in documents/cv/)
```

## Maintaining the profile

The profile lives in `CLAUDE.md` (narrative + rules) and `.claude/skills/job-application-assistant/01-*.md`–`07-*.md` (structured). Update either directly or via `/setup --section <name>`. Open items, marked `[TODO]` in the files, in order of impact:

1. **Salary baseline / zzp day rate + deal-breakers** (`CLAUDE.md`, `04-job-evaluation.md`) — the fit evaluation can't score compensation until these exist
2. **Commute constraints** — currently assumed: Arnhem-based, remote/hybrid preferred
3. **Growth areas** (`02-behavioral-profile.md`) — needed for "biggest weakness" answers
4. **STAR details marked `[flesh out]`** (`07-interview-prep.md`) — outcomes and specifics only Vincent knows
5. **LinkedIn/GitHub URLs** (`01-candidate-profile.md`, `05-cv-templates.md`) and **references**

When the master CV PDF changes, drop the new version in `documents/cv/` and re-run `/setup` (Path A) to merge updates into the profile files.

## Troubleshooting

- **`lualatex`/`xelatex` not found** — install MacTeX (`brew install --cask mactex-no-gui`) and restart the terminal so `/Library/TeX/texbin` is on PATH. `/apply` cannot finish its verification loop without them.
- **A vacancy URL won't fetch** — the portal blocks automation; paste the full posting text into `/apply` instead.
- **LinkedIn CLI returns nothing / errors** — check `bun` exists (`make check`); LinkedIn rate-limits aggressively, so wait and keep volume low.
- **`salary_data.json` not found** — expected until you create one; the salary step skips itself.
- **Cover letter compile fails with "no line here to end"** — a bullet list ended up inside `\lettercontent{}`; the fix pattern is documented in `06-cover-letter-templates.md`.

## Origins & license

Based on [MadsLorentzen/ai-job-search](https://github.com/MadsLorentzen/ai-job-search) — the drafter-reviewer workflow, PDF verification loop, and portal-CLI pattern come from that project (portal CLI pattern originally by [Mikkel Krogholm](https://github.com/mikkelkrogsholm/skills)). This fork replaces the Danish market layer with a Dutch one and populates the profile for Vincent Brand. Built with [Claude Code](https://claude.com/claude-code).

MIT License.
