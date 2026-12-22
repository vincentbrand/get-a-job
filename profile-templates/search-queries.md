# Search Queries for Job Scraper (Dutch Market)

<!-- SETUP: Customize these queries via /setup --section search -->

Target roles, in order of preference:
1. **[MOST_DESIRED_ROLE_TYPE]**
2. **[SECOND_ROLE_TYPE]**
3. **[ACCEPTABLE_ROLE_TYPE]** - [CONDITIONS, if any]

**Out of scope:** [ROLE_TYPES_TO_FILTER_OUT]. Do not present these even if they match the tech stack.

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

Queries are grouped by priority. Combine each query with location terms ("[YOUR_CITY]", "[NEARBY_CITY]", "Randstad", "remote", "hybride") where the site supports it. Search Dutch AND English titles - Dutch postings use both.

### Priority 1: [MOST_DESIRED_ROLE_TYPE]

```
site:linkedin.com/jobs "[PRIMARY_TITLE]" Netherlands
site:nl.indeed.com "[PRIMARY_TITLE]" vacature
"[PRIMARY_TITLE_DUTCH]" OR "[PRIMARY_TITLE_ENGLISH]" vacature "[YOUR_CITY]"
site:werkzoeken.nl "[PRIMARY_TITLE]"
site:nationalevacaturebank.nl "[PRIMARY_TITLE]"
```

### Priority 2: [SECOND_ROLE_TYPE]

```
site:linkedin.com/jobs "[SECOND_TITLE]" Netherlands
"[SECOND_TITLE]" vacature ([YOUR_CITY] OR [NEARBY_CITY] OR remote)
"[KEY_SKILL]" "[SECOND_TITLE]" vacature
```

### Priority 3: [ACCEPTABLE_ROLE_TYPE]

```
site:linkedin.com/jobs "[THIRD_TITLE]" Netherlands
"[THIRD_TITLE]" vacature "[DISTINGUISHING_KEYWORD]"
zzp opdracht "[THIRD_TITLE]"
```

### Priority 4: Wider Net (run on "broad")

```
"[BROAD_KEYWORD_1]" vacature Nederland
"[BROAD_KEYWORD_2]" vacature ([YOUR_REGION] OR remote)
site:werkenbijdeoverheid.nl [DOMAIN_KEYWORD] vacature
```

## Filtering Rules

1. **Scope rule:** a vacancy outside the target role types is out of scope - skip it silently or list it under "out of scope" if borderline. Check the description, not just the title.
2. **Titles lie in both directions:** a generic title can hide a target-fit role (read the description) and an appealing title can hide an out-of-scope role.

## Location Filter

When evaluating results, verify the job location is within reasonable commute distance from [YOUR_CITY], or remote/hybrid:
- [YOUR_CITY] and surrounding areas (ideal)
- [ACCEPTABLE_CITIES] (good - direct train)
- [BORDERLINE_CITIES] (acceptable if hybrid)
- [TOO_FAR] (too far unless remote-first)
- Remote (NL or EU): always PASS

## Contract Filter

Include [YOUR_CONTRACT_TYPES: loondienst vacancies and/or zzp/interim opdrachten]. Flag uitzend constructions for senior roles.

## Date Filter

Only include jobs posted within the last 14 days, or with an application deadline that has not yet passed. If a posting date cannot be determined, include it but flag as "date unknown".

## Adapting Queries

If the user specifies a focus area, select queries from the matching category and also generate 2-3 custom queries for that focus. For example:
- "/scrape [focus_area]" -> relevant category queries + custom focus-specific queries
- "/scrape zzp" -> zzp/interim opdracht queries across categories
- "/scrape broad" -> all categories including Priority 4
