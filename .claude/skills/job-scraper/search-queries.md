# Search Queries for Job Scraper (Dutch Market - Vincent Brand)

Target roles, in order of preference (confirmed July 2026):
1. **Leadership / Product Owner in AI**
2. **Engineering Manager / Tech Lead with AI**
3. **Agentic development** - development roles ONLY when centered on agentic systems / implementing agents

**Out of scope:** generic development roles (full-stack, frontend, data engineering) without an agentic/AI core. Do not present these even if they match the tech stack.

## Search Sites

Primary (Dutch job market):
- **linkedin.com/jobs** - LinkedIn job listings (filter: Netherlands / city) - also available via the `linkedin-search` CLI in `.agents/skills/linkedin-search`
- **nl.indeed.com** - broad Dutch aggregator
- **werkzoeken.nl** - Dutch job board (has a documented API)
- **nationalevacaturebank.nl** - major Dutch job board
- **werk.nl** - official UWV portal (public sector visibility)

Secondary (site-search via WebSearch):
- **intermediair.nl** - professionals
- **werkenbijdeoverheid.nl** - government roles
- Company career pages ("werken bij") - direct Google searches with `site:` filters for target companies

## Query Categories

Queries are grouped by priority. Combine each query with location terms ("Arnhem", "Nijmegen", "Utrecht", "Amersfoort", "Randstad", "remote", "hybride") where the site supports it. Search Dutch AND English titles - Dutch postings use both.

### Priority 1: AI Product Owner / AI Leadership (most desired)

```
site:linkedin.com/jobs "AI product owner" Netherlands
site:linkedin.com/jobs ("product manager AI" OR "AI product manager") Netherlands
site:linkedin.com/jobs ("head of AI" OR "AI lead") Netherlands
site:nl.indeed.com "product owner" AI vacature
"product owner AI" OR "product owner kunstmatige intelligentie" vacature
"product owner innovatie" vacature (AI OR data)
"head of AI" OR "AI lead" OR "manager AI" vacature Nederland
site:werkzoeken.nl "product owner" AI
site:nationalevacaturebank.nl "product owner" AI
```

### Priority 2: Engineering Manager / Tech Lead with AI

```
site:linkedin.com/jobs "engineering manager" AI Netherlands
site:linkedin.com/jobs ("tech lead" OR "technical lead") (AI OR "machine learning" OR LLM) Netherlands
"engineering manager" vacature AI Nederland
"development manager" OR "software development manager" vacature AI
"tech lead" vacature (AI OR GenAI OR LLM) (Arnhem OR Nijmegen OR Utrecht OR Amersfoort OR remote)
"team lead" AI OR "teamlead software" AI vacature
"CTO" OR "head of engineering" AI scale-up vacature Nederland
site:werkenbijdeoverheid.nl (AI OR data) (lead OR manager) vacature
```

### Priority 3: Agentic Development (dev work ONLY if agent-focused)

Only present development roles whose core is agentic systems, LLM applications, or implementing agents. Check the description, not just the title: keywords like "agents", "agentic", "LLM", "GenAI", "RAG", "MCP", "copilot", "AI-workflows" must describe the actual work.

```
site:linkedin.com/jobs ("AI engineer" OR "LLM engineer" OR "GenAI engineer") Netherlands
"agentic" vacature Nederland
"AI engineer" vacature (agents OR LLM OR GenAI) Nederland
"LLM" vacature developer OR engineer Nederland
"RAG" OR "vector database" vacature Nederland
"AI developer" vacature (Python OR TypeScript) (Arnhem OR Utrecht OR remote)
zzp opdracht ("AI engineer" OR "LLM" OR agentic OR "AI agents")
```

### Priority 4: Strategic AI / Wider Net (optional, run on "broad")

```
"AI consultant" OR "AI specialist" vacature Nederland (strategie OR implementatie)
"innovatie" "AI" vacature (product OR platform) Nederland
"developer advocate" OR "AI trainer" OR "AI adoptie" vacature Nederland
zzp opdracht "product owner" AI OR interim "product owner" AI
```

## Filtering Rules

1. **Agentic-only rule for dev roles:** a development vacancy without a clear AI/agentic core is out of scope - skip it silently or list it under "out of scope" if borderline. Titles like "Senior Full Stack Developer", "Frontend Developer", "Data Engineer" only pass if the description shows the work is building agents / LLM applications.
2. **Leadership roles need no AI in the title** if the team/product is clearly AI-centered (e.g., engineering manager at an AI company) - read the description.

## Location Filter

When evaluating results, verify the job location is within reasonable commute distance from Arnhem, or remote/hybrid. Acceptable areas *(verify with Vincent)*:
- Arnhem, Nijmegen and surrounding areas (ideal)
- Utrecht, Amersfoort, Ede/Wageningen, Apeldoorn (good - direct train)
- Amsterdam, Eindhoven, Den Bosch (acceptable if hybrid, ~1h+)
- Randstad fully on-site 5 days/week (borderline - flag)
- Groningen, Maastricht, Zeeland on-site (too far unless remote-first)
- Remote (NL or EU): always PASS

## Contract Filter

Vincent can work in loondienst (vast/tijdelijk) or as zzp'er via Moonlight Array. Include both employee vacancies and zzp/interim opdrachten. Flag uitzend constructions for senior roles.

## Date Filter

Only include jobs posted within the last 14 days, or with an application deadline that has not yet passed. If a posting date cannot be determined, include it but flag as "date unknown".

## Adapting Queries

If the user specifies a focus area, select queries from the matching category and also generate 2-3 custom queries for that focus. For example:
- "/scrape product owner" -> Priority 1 queries only
- "/scrape engineering manager" -> Priority 2 queries only
- "/scrape agentic" -> Priority 3 queries + custom LLM/MCP/agents queries
- "/scrape zzp" -> zzp/interim opdracht queries across categories
- "/scrape broad" -> all categories including Priority 4
