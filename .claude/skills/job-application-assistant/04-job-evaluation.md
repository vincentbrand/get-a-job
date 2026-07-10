# Job Evaluation Framework

## Scoring Dimensions

Evaluate each job posting against these dimensions:

### 1. Technical Skills Match (0-100)
How well do the required/preferred skills align with the candidate's capabilities?

| Score | Meaning |
|-------|---------|
| 80-100 | Core requirements are primary skills |
| 60-79 | Most requirements match, 1-2 gaps that are learnable |
| 40-59 | Partial match, significant upskilling needed |
| 0-39 | Fundamental mismatch |

**Strong match areas:** agentic AI / LLM application development (MCP, Claude Code, CrewAI, RAG, agent workflows), vector embeddings and vector databases (Weaviate, Qdrant, PGVector), product ownership (PSPO I), full-stack development (Python, TypeScript/JavaScript, Vue3, Angular), technical leadership and team building, stakeholder management
**Moderate match areas:** data engineering (Fidds, Rijkswaterstaat assignments; master's in progress), Rust, PHP/Laravel, NodeJS, Docker, e-commerce platforms (Magento2), UX/design background (CMD bachelor, Figma)
**Weak match areas:** deep MLOps/model training at scale, classical data science/statistics (until master's progresses), DevOps/infrastructure engineering as the core role, embedded/low-level systems (OxidDB notwithstanding), .NET/Java/C# ecosystems

### 2. Experience Match (0-100)
Does work history align with what they're looking for?

| Score | Meaning |
|-------|---------|
| 80-100 | Direct experience in the same domain and role type |
| 60-79 | Related experience, transferable skills clear |
| 40-59 | Adjacent experience, would need to make the case |
| 0-39 | Unrelated experience |

**Strong:** Product Owner / Product Manager (AI-focused), Technical Lead / Engineering Manager, Head of AI/Innovation, AI Engineer (agentic systems), consultant/detachering in these roles
**Moderate:** Innovation Manager, Solutions Architect, Developer Advocate (book + educator certifications support this), Data Engineer
**Entry-level:** Data Scientist (master's in progress), ML Engineer (research-heavy variants)

**Role scope rule (confirmed by Vincent):** target roles in order of preference are (1) leadership/product owner in AI, (2) engineering manager with AI, (3) hands-on development ONLY when centered on agentic systems / implementing agents. A development role without an agentic/AI core (generic full-stack, frontend, data engineering) is automatically **Weak Fit or below** on Career Alignment, regardless of technical match - flag it as out of scope rather than recommending it.

### 3. Behavioral/Culture Fit (0-100)
Does the role and company culture match the behavioral profile? (See `02-behavioral-profile.md`.)

| Score | Meaning |
|-------|---------|
| 80-100 | Culture strongly matches behavioral preferences |
| 60-79 | Mixed signals but mostly compatible |
| 40-59 | Some friction areas |
| 0-39 | Significant culture mismatch |

**Red flags to research:** maintenance-dominated work, pure-execution roles with no product influence, micromanagement signals, rigid single-discipline scoping. Check reviews (Glassdoor, Indeed bedrijfsreviews), media coverage, LinkedIn connections, and network contacts for insider perspective.

### 4. Location & Logistics (Pass/Fail + Notes)
- Remote or hybrid with office reachable from Arnhem (e.g., Arnhem, Nijmegen, Utrecht, Amersfoort, Randstad by train): PASS
- Fully on-site 5 days/week far from Arnhem: FLAG (discuss with user) *[verify Vincent's actual constraints]*
- Requires relocation: FAIL (deal-breaker)
- Frequent international travel: FLAG (discuss with user)

### 5. Dutch Market Fit (Pass/Fail + Notes)
Extract these from every posting and flag mismatches:

- **Language requirement:** Dutch-only, English-only, or bilingual. Vincent handles both natively/fluently - PASS either way, but note which language the application must be in.
- **Contract type:** vast/tijdelijk (loondienst), detachering, uitzend, zzp/freelance. Vincent can work in loondienst or as zzp'er via Moonlight Array *[verify preference per search]*. Flag uitzend constructions for senior roles (usually a red flag).
- **Hours:** 32/36/38/40 per week. Note what the posting offers vs. what Vincent wants *[TODO: preferred hours]*.
- **Salary/CAO:** normalize to gross monthly at the posting's hours; note vakantiegeld (8%), 13e maand, pension, lease/travel budget. For public-sector/energy roles note CAO and schaal. Compare against Vincent's baseline *[TODO: minimum gross monthly / zzp day rate]*.
- **Direct employer vs. intermediair:** prefer direct employer postings; recruiter/detacheerder postings get a note (often duplicated, less negotiating transparency).
- **Work authorization:** not applicable (Dutch national).

### 6. Career Alignment & Motivation (0-100)
Does this role advance career goals and contain tasks that energize?

| Score | Meaning |
|-------|---------|
| 80-100 | Strongly aligned with career direction, clear growth path |
| 60-79 | Good role but only partially aligned with long-term goals |
| 40-59 | Decent job but doesn't build toward career goals |
| 0-39 | Dead end or backwards step |

**Career goals:** *(confirmed by Vincent, July 2026)*
- Primary: leadership or product owner position in AI (AI Product Owner, AI Product Lead, Head of AI/Innovation)
- Primary: engineering manager position with AI (leading teams that build with AI)
- Acceptable: hands-on development when it is agentic development / implementing agents - not generic development
- Keep learning at the frontier (master's, certifications); roles should feed this, not starve it

**Motivation filter:** Evaluate not just whether you *can* do the tasks, but whether the tasks will *energize* you. Consider:
- Tasks that energize: translating business processes into autonomous AI workflows, prototyping new techniques, coaching teams, stakeholder/customer contact, greenfield building
- Tasks that drain: *[inferred]* pure maintenance, execution-only work without product influence, single-discipline confinement, development work with no AI/agentic dimension
- Non-task factors: autonomy, trust-based leadership, innovation appetite of the organization

**Life situation alignment:** Consider personal constraints:
- **Security**: currently has income from RecruitNow + freelance practice; evaluate whether a role is worth giving either up *[verify]*
- **Flexibility**: remote/hybrid preference *[verify]*
- **Professional development**: must be combinable with Master Applied Data Science (2025-2027) - flag roles that clearly won't allow study time

### 7. Salary Benchmark (Optional)

If the salary lookup tool is configured (`salary_data.json` exists), look up the company:
```
python salary_lookup.py "<Company Name>" --json
```

If a city is known from the posting, add `--city "<City>"` to narrow results.

Present findings as:
```
### Salary Benchmark
| Metric | Value |
|--------|-------|
| Gross monthly (median) | EUR X.XXX at XX hrs/week |
| Incl. 8% vakantiegeld (annualized) | EUR XX.XXX |
| vs. posting range | above / within / below |
```

When comparing offers, always normalize: (a) to the same hours per week, and (b) note whether vakantiegeld and 13e maand are included. If the salary tool is not configured, skip this section.

## Output Format

Present the evaluation as:

```
## Job Fit Evaluation: [Role] at [Company]

| Dimension | Score | Notes |
|-----------|-------|-------|
| Technical Skills | XX/100 | [brief note] |
| Experience Match | XX/100 | [brief note] |
| Behavioral Fit | XX/100 | [brief note] |
| Location | PASS/FAIL | [brief note] |
| Dutch Market Fit | PASS/FLAG | [language, contract, hours, salary, direct/intermediair] |
| Career Alignment | XX/100 | [brief note] |

**Overall Score: XX/100** (weighted average of scored dimensions)

### Verdict: [Strong Fit / Good Fit / Moderate Fit / Weak Fit / Poor Fit]

### Key Strengths for This Role
- [bullet points]

### Gaps to Address
- [bullet points]

### Recommendation
[1-2 sentences: apply/skip/apply with caveats]

### Company Research Checklist
- [ ] Checked company website (mission, values, recent news) and "werken bij" page
- [ ] Checked review sites (Glassdoor, Indeed bedrijfsreviews)
- [ ] Checked LinkedIn for team size, recent hires, connections
- [ ] Checked media for restructuring, growth, or workplace issues
- [ ] Determined direct employer vs. recruiter/detacheerder
- [ ] Identified network contacts who may know the team/manager
```

## Weighting
- Technical Skills: 30%
- Experience Match: 25%
- Behavioral Fit: 15%
- Career Alignment: 30%

(Location and Dutch Market Fit are pass/fail/flag, not weighted)

## Thresholds
- **Strong Fit** (75+): Definitely apply, tailor everything
- **Good Fit** (60-74): Apply, address gaps in cover letter
- **Moderate Fit** (45-59): Consider carefully, discuss with user
- **Weak Fit** (30-44): Probably skip unless strategic reasons
- **Poor Fit** (<30): Skip

## Pre-Application: Call the Employer (Best Practice)

Calling before applying is normal and well-regarded in the Netherlands when the posting lists a contact person. **Only call if there are substantive questions** - never call just to "be remembered."

### When to Suggest Calling
- The posting has unclear or ambiguous requirements
- It's unclear which competencies are essential vs. nice-to-have
- The role description is vague about day-to-day tasks
- There's a named contact person who invites questions ("Voor vragen over deze vacature...")
- Contract construction is unclear (loondienst vs. inhuur/zzp)

### Good Questions to Ask
- "What are the primary challenges in this role?"
- "How is time typically divided across the listed responsibilities?"
- "Which competencies are most critical for success in this position?"
- "What does success look like in the first 6-12 months?"

### Rules for the Call
- Prepare a 30-second "elevator pitch" about your background in case they ask
- The call's purpose is **gathering information**, not delivering a pitch
- Take notes - use what you learn to tailor the application
- Reference the conversation naturally in the cover letter ("Na ons telefoongesprek met [naam] sprak vooral ... mij aan")
