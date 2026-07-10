# Archived: Danish job portal skills

These four CLI skills (Jobbank, Jobdanmark, Jobindex, Jobnet) shipped with the upstream
[MadsLorentzen/ai-job-search](https://github.com/MadsLorentzen/ai-job-search) project and
target the **Danish** job market. This workspace is localized for the **Dutch** market, so
they were moved out of `.agents/skills/` to keep the scraper from triggering on them.

They are kept as worked examples of the portal-skill pattern: `/add-portal` references
their structure when scaffolding a new Dutch portal skill (e.g. for Werkzoeken.nl, which
has documented API endpoints).

To restore one, move its folder back to `.agents/skills/` and run `bun install` in its
`cli/` directory.
