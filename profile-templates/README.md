# Profile templates

The files in this folder are **anonymous placeholder versions** of the profile files that drive this workspace. The live versions (in the repo root, `.claude/skills/`, and `cv/`) contain the owner's personal data and are **gitignored** — so a fresh clone of this repository is missing them.

To set up a fresh clone:

```bash
make init-profile   # copies each template into place (never overwrites existing files)
claude
/setup              # populate the placeholders with your own profile
```

| Template | Copied to |
|----------|-----------|
| `CLAUDE.md` | `CLAUDE.md` |
| `01-candidate-profile.md` … `07-interview-prep.md` | `.claude/skills/job-application-assistant/` |
| `search-queries.md` | `.claude/skills/job-scraper/search-queries.md` |
| `main_example.tex` | `cv/main_example.tex` |
| `tracker-header.csv` | `job_search_tracker.csv` |

Only files 01, 02, 04, 05, 06, 07 live here — `03-writing-style.md` and the `SKILL.md` files contain no personal data and are tracked directly in their normal locations.

The templates keep this fork's **Dutch-market localization** (motivatiebrief conventions, vakantiegeld/CAO-aware evaluation, Dutch portals and query patterns) with `[PLACEHOLDER]` tokens where personal data goes. `/setup` replaces the tokens.
