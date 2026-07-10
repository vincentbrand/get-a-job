# Makefile - AI Job Search workspace (Vincent Brand, Dutch market)
#
# Everyday shortcuts. Run `make` or `make help` to list targets.
#
# Examples:
#   make check
#   make cv                          # compile master CV (cv/main_example.tex)
#   make cv COMPANY=coolblue         # compile cv/main_coolblue.tex
#   make letter COMPANY=coolblue ROLE=po
#   make ats COMPANY=coolblue        # ATS text-layer extraction of a compiled CV
#   make search Q="AI product owner"
#   make salary Q="Alliander" CITY=Arnhem

.DEFAULT_GOAL := help

COMPANY ?= example
LOC     ?= Netherlands
LIMIT   ?= 10

CV_TEX      = cv/main_$(COMPANY).tex
CV_PDF      = cv/main_$(COMPANY).pdf
LETTER_TEX  = cover_letters/cover_$(COMPANY)_$(ROLE).tex

.PHONY: help check install search cv letter ats salary clean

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

search: ## LinkedIn job search: make search Q="AI product owner" [LOC=Netherlands] [LIMIT=10]
	@test -n "$(Q)" || { echo 'Usage: make search Q="AI product owner" [LOC="Arnhem, Netherlands"]'; exit 1; }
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

salary: ## Salary lookup: make salary Q="Company" [CITY=Arnhem]
	@test -n "$(Q)" || { echo 'Usage: make salary Q="Alliander" [CITY=Arnhem]'; exit 1; }
	python3 salary_lookup.py "$(Q)" $(if $(CITY),--city "$(CITY)")

clean: ## Remove LaTeX build artifacts (keeps .tex and .pdf)
	rm -f cv/*.aux cv/*.log cv/*.out cv/*.txt
	rm -f cover_letters/*.aux cover_letters/*.log cover_letters/*.out
