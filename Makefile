# Makefile - AI Job Search workspace (Dutch market)
#
# Everyday shortcuts. Run `make` or `make help` to list targets.
#
# Examples:
#   make check
#   make init-profile                # fresh clone: copy profile templates into place
#   make cv                          # compile master CV (cv/main_example.tex)
#   make cv COMPANY=coolblue         # compile cv/main_coolblue.tex
#   make letter COMPANY=coolblue ROLE=po
#   make ats COMPANY=coolblue        # ATS text-layer extraction of a compiled CV
#   make search Q="AI product owner"
#   make salary Q="Coolblue" CITY=Rotterdam

.DEFAULT_GOAL := help

COMPANY ?= example
LOC     ?= Netherlands
LIMIT   ?= 10

CV_TEX      = cv/main_$(COMPANY).tex
CV_PDF      = cv/main_$(COMPANY).pdf
LETTER_TEX  = cover_letters/cover_$(COMPANY)_$(ROLE).tex

.PHONY: help check install init-profile search cv letter ats salary clean

help: ## List available targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}'

check: ## Check that required tooling is installed
	@for t in claude python3 bun lualatex xelatex pdftotext; do \
	  if command -v $$t >/dev/null 2>&1; then printf "  \342\234\223 %s\n" $$t; \
	  else printf "  \342\234\227 %s (missing)\n" $$t; fi; \
	done
	@command -v lualatex >/dev/null 2>&1 || echo "  hint: brew install --cask mactex-no-gui   (provides lualatex + xelatex)"
	@command -v pdftotext >/dev/null 2>&1 || echo "  hint: brew install poppler                (provides pdftotext)"

install: ## Install linkedin-search CLI dev dependencies (optional, types only)
	cd .agents/skills/linkedin-search/cli && bun install

init-profile: ## Fresh clone: copy placeholder profile templates into place (never overwrites)
	@copy() { if [ -e "$$2" ]; then echo "  skip    $$2 (exists)"; else mkdir -p "$$(dirname "$$2")" && cp "$$1" "$$2" && echo "  created $$2"; fi; }; \
	copy profile-templates/CLAUDE.md CLAUDE.md; \
	copy profile-templates/01-candidate-profile.md .claude/skills/job-application-assistant/01-candidate-profile.md; \
	copy profile-templates/02-behavioral-profile.md .claude/skills/job-application-assistant/02-behavioral-profile.md; \
	copy profile-templates/04-job-evaluation.md .claude/skills/job-application-assistant/04-job-evaluation.md; \
	copy profile-templates/05-cv-templates.md .claude/skills/job-application-assistant/05-cv-templates.md; \
	copy profile-templates/06-cover-letter-templates.md .claude/skills/job-application-assistant/06-cover-letter-templates.md; \
	copy profile-templates/07-interview-prep.md .claude/skills/job-application-assistant/07-interview-prep.md; \
	copy profile-templates/search-queries.md .claude/skills/job-scraper/search-queries.md; \
	copy profile-templates/main_example.tex cv/main_example.tex; \
	copy profile-templates/tracker-header.csv job_search_tracker.csv
	@echo "Done. Now run: claude -> /setup to populate the placeholders."

search: ## LinkedIn job search: make search Q="AI product owner" [LOC=Netherlands] [LIMIT=10]
	@test -n "$(Q)" || { echo 'Usage: make search Q="AI product owner" [LOC="Utrecht, Netherlands"]'; exit 1; }
	bun run .agents/skills/linkedin-search/cli/src/cli.ts search -q "$(Q)" -l "$(LOC)" --limit $(LIMIT) --format table

cv: ## Compile a CV: make cv [COMPANY=example]  ->  cv/main_<company>.pdf
	@test -f "$(CV_TEX)" || { echo "$(CV_TEX) not found. Available:"; ls cv/main_*.tex; exit 1; }
	cd cv && lualatex -interaction=nonstopmode main_$(COMPANY).tex
	@echo "-> $(CV_PDF)"

letter: ## Compile a cover letter: make letter COMPANY=x ROLE=y  ->  cover_letters/cover_<x>_<y>.pdf
	@test -n "$(ROLE)" || { echo 'Usage: make letter COMPANY=coolblue ROLE=po'; ls cover_letters/cover_*.tex 2>/dev/null; exit 1; }
	@test -f "$(LETTER_TEX)" || { echo "$(LETTER_TEX) not found. Available:"; ls cover_letters/cover_*.tex 2>/dev/null; exit 1; }
	cd cover_letters && xelatex -interaction=nonstopmode cover_$(COMPANY)_$(ROLE).tex
	@echo "-> cover_letters/cover_$(COMPANY)_$(ROLE).pdf"

ats: ## Extract a compiled CV's text layer (what an ATS sees): make ats [COMPANY=example]
	@test -f "$(CV_PDF)" || { echo "$(CV_PDF) not found - run 'make cv COMPANY=$(COMPANY)' first."; exit 1; }
	pdftotext -layout "$(CV_PDF)" - | less

salary: ## Salary lookup: make salary Q="Company" [CITY=Rotterdam]
	@test -n "$(Q)" || { echo 'Usage: make salary Q="Coolblue" [CITY=Rotterdam]'; exit 1; }
	python3 salary_lookup.py "$(Q)" $(if $(CITY),--city "$(CITY)")

clean: ## Remove LaTeX build artifacts (keeps .tex and .pdf)
	rm -f cv/*.aux cv/*.log cv/*.out cv/*.txt
	rm -f cover_letters/*.aux cover_letters/*.log cover_letters/*.out
