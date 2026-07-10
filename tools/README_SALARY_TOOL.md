# Salary Benchmark Tool

## What is this?

The salary lookup tool (`salary_lookup.py`) lets you benchmark company salaries against a baseline from your own data. It's used during the `/apply` workflow to show how a company's compensation compares to market rates.

**This tool is optional.** If you don't have salary data, the salary step is simply skipped during `/apply`.

## How it works

The tool reads a `salary_data.json` file in the repo root containing company salary benchmarks. It uses fuzzy matching to find companies by name, handling accented characters, Dutch legal suffixes (B.V., N.V., V.O.F., Stichting), and common spelling variations.

Useful Dutch data sources: CBS CAO-loon statistics, sector CAO tables (public sector, energy, ICT), Glassdoor/Indeed salary pages, Intermediair salariskompas, recruiter benchmarks, and your own network research. **Record gross monthly salary (bruto maandsalaris) and the hours per week it assumes, and note whether 8% vakantiegeld is included** - otherwise offers are not comparable.

The data format supports any index-based or absolute salary data. For example:
- Index 100 = median salary, higher is better
- Absolute salary values in your currency
- Any custom metric you want to track

## Data format

The tool expects `salary_data.json` with this structure:

```json
{
  "metadata": {
    "source": "My Union Statistics 2025",
    "index_baseline": 100,
    "index_label": "Index",
    "baseline_description": "Index 100 = median salary for private sector"
  },
  "companies": [
    {
      "company": "Coolblue B.V.",
      "city": "Rotterdam",
      "categories": {
        "all_employees": { "count": 500, "index": 108.5 },
        "engineering": { "count": 120, "index": 112.3 }
      }
    },
    {
      "company": "Alliander N.V.",
      "city": "Arnhem",
      "categories": {
        "all_employees": { "count": 200, "index": 105.2 }
      }
    }
  ]
}
```

### Fields

- **metadata.source**: Where the data comes from (for reference)
- **metadata.index_baseline**: The baseline value (e.g., 100 for index-based data)
- **metadata.index_label**: Label for the index column in output
- **metadata.baseline_description**: Human-readable explanation of the baseline
- **companies[].company**: Company name (required)
- **companies[].city**: City/location (optional, used for filtering)
- **companies[].categories**: Named salary categories, each with `count` and/or `index`

## Setup options

### Option A: Create salary_data.json manually

Create the file by hand with data from any source: union statistics, Glassdoor, salary surveys, networking, or personal research.

### Option B: Convert from Excel

If you have salary data in an Excel file:

```bash
pip install openpyxl
python tools/convert_salary_excel.py path/to/salary-data.xlsx \
  --source "My Salary Data 2025" \
  --baseline 100 \
  --baseline-desc "Index 100 = median salary"
```

The converter auto-detects the Excel layout:
- Looks for a "Company"/"Firma" column and an optional "City"/"By" column
- Treats remaining columns as salary data (auto-pairs count/index columns)

### Option C: Build from research

Start with an empty template and add companies as you research them:

```json
{
  "metadata": {
    "source": "Personal research",
    "index_baseline": 0,
    "index_label": "Gross monthly (EUR)",
    "baseline_description": "Bruto maandsalaris at 40 hrs/week, excl. 8% vakantiegeld"
  },
  "companies": [
    {
      "company": "Example B.V.",
      "city": "Utrecht",
      "categories": {
        "medior_engineer": { "index": 4800 },
        "senior_engineer": { "index": 6000 },
        "product_owner": { "index": 5500 }
      }
    }
  ]
}
```

## Usage

```bash
python salary_lookup.py "Coolblue"
python salary_lookup.py "Alliander" --city "Arnhem"
python salary_lookup.py "RecruitNow" --json
python salary_lookup.py --list-all
```

## Important notes

- The data file (`salary_data.json`) is **excluded from git** (see `.gitignore`). Your salary data may be proprietary or confidential.
- If the data file is missing, `salary_lookup.py` exits with a helpful error message and the `/apply` workflow skips the salary benchmark step.
- The fuzzy matcher handles Dutch company name variations: legal suffixes (B.V., N.V., V.O.F., Stichting), accented characters, ij/y spellings, and partial matches.
- When comparing offers, normalize to the same hours per week and check whether vakantiegeld (8%) and 13e maand are included - a EUR 5.000/month offer at 40 hours excl. vakantiegeld can be worth less than EUR 4.800 at 36 hours incl.
