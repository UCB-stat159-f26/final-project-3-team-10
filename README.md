# Where People Call for Help vs. Where Police Act

STAT 159 — Final Project 3  
UC Berkeley, Fall 2026  
Team 10 (Julio Diaz, Heejae Lee, Brianna Jordan)

## Project Overview

This project examines the relationship between public demand for police services, police stop activity, and reported crime in Berkeley.

The project uses three primary datasets from the Berkeley Police Department Transparency Initiative:

- Calls for Service
- Police Stop Data
- Crime Data

Supplementary geographic boundaries from the U.S. Census Bureau are used to facilitate spatial comparisons.

This README currently documents the police stop component. Additional team analyses will be incorporated as they are completed.

## Police Stop Analysis

**Contributor:** Heejae Lee

**Assigned Component:** Police Stop Data

**Research Questions:** RQ1 and RQ2

### Research Questions

1. How does the geographic distribution of police stops compare with the distribution of calls for service across Berkeley?
2. How does the ratio of officer-initiated stops to calls for service vary by hour of day and day of week?

The current analysis covers January 2024 through December 2025.

Stops not associated with calls for service are used as a proxy for proactive police activity. Public-initiated calls are used as a measure of public demand.

## Repository Structure

| Path | Description |
|---|---|
| data/README.md | Data sources and acquisition instructions |
| data/data_dictionary.md | Variable definitions and preprocessing decisions |
| data/raw/ | Original datasets |
| data/processed/ | Generated analytical datasets |
| notebooks/01_stop_exploration.ipynb | Exploratory data analysis |
| notebooks/02_stop_preprocessing.ipynb | Data cleaning and validation |
| notebooks/03_stop_geographic.ipynb | Geographic analysis (RQ1) |
| notebooks/04_stop_temporal.ipynb | Temporal analysis (RQ2) |
| src/stop_utils.py | Reusable Python functions |
| tests/test_stop_utils.py | Unit tests |
| outputs/figures/ | Generated analytical figures |
| outputs/tables/ | Generated analytical tables |
| environment.yml | Python environment specification |
| Makefile | Automated analysis pipeline |
| 02_stops-vs-calls.qmd | Police stop narrative report |
| ai-documentation.txt | AI usage documentation |
| contributions.qmd | Individual contributions and reflections |

## Reproducibility Instructions

### 1. Obtain the Data

Follow the instructions in [Data Sources and Acquisition](data/README.md).

Download the required BPD datasets and supplementary Census ZCTA boundaries and place them in the specified locations under `data/raw/`.

Raw datasets are excluded from Git version control.

The BPD datasets used in this analysis were downloaded on November 26, 2026. Because the source datasets may be updated, later downloads may not reproduce the exact original results.

### 2. Set Up the Environment

The Python environment is specified in `environment.yml`.

Conda, GNU Make, and Quarto must be installed and available in the system PATH.

Run the following commands from the project root:

    make env
    conda activate bpd-analysis

The analysis was developed and tested using Python 3.13.15 in a Windows virtual environment.

The Conda environment specification is provided for portability, but recreation in a separate Conda environment has not yet been verified.

### 3. Verify the Environment and Data

Run the following commands from the project root:

    python -m ipykernel install --sys-prefix --name python3
    make check-data
    make test

GNU Make must be available in the system PATH.

### 4. Reproduce the Police Stop Analysis

Run:

    make stop-analysis

The Makefile checks the required raw datasets, runs unit tests, executes the exploration and preprocessing notebooks, performs both geographic and temporal analyses, and runs the calls-for-service analysis.

Individual targets are also available:

| Command | Purpose |
|---|---|
| make check-data | Verify required raw files |
| make test | Run unit tests |
| make explore | Execute exploratory analysis |
| make preprocess | Generate processed datasets |
| make geographic | Execute geographic analysis |
| make temporal | Execute temporal analysis |
| make stop-analysis | Execute the complete police stop analysis |
| make env | Create the Conda environment |
| make report | Execute the analysis and render the Quarto report |
| make all | Reproduce the analysis and generate the HTML report |

The `make all` target executes the complete police stop analysis pipeline and generates `02_stops-vs-calls.html`.

The full pipeline, including report generation, was successfully tested in the development environment with all 13 unit tests passing and an exit code of zero.

Additional team analyses will be integrated into the Makefile as they are completed.

### 5. Generated Outputs

The police stop analysis generates:

- Two processed datasets
- Six geographic figures
- Five geographic analytical tables
- Eight temporal figures
- Nine temporal analytical tables

Figures and tables are stored separately from the analysis notebooks to support a report focused on results and interpretation.

## Research Question and Analysis Guide

| Research Question | Analysis Notebook | Final Answer |
|---|---|---|
| RQ1: Geographic distribution of police stops and calls for service | [Notebook 03](notebooks/03_stop_geographic.ipynb) | Section 13: Final Findings and Limitations |
| RQ2: Temporal variation in stop-to-call ratios | [Notebook 04](notebooks/04_stop_temporal.ipynb) | Section 9: Final Findings and Limitations |

Notebooks 01 and 02 provide the exploratory analysis and preprocessing required for both research questions.

Notebooks 03 and 04 contain the corresponding analytical methods, visualizations, sensitivity analyses, findings, and limitations.

The main findings will also be presented in the final report without displaying computational code.

## Key Findings

### Geographic Analysis

Police stops and public-initiated calls exhibit a strong geographic association across 13 ZCTAs.

- Pearson correlation: 0.9711
- Spearman correlation: 0.8956

The overall association remains strong under the examined sensitivity scenarios, although individual geographic shares are sensitive to boundary uncertainty.

### Temporal Analysis

The overall ratio is approximately 7.38 proactive stops per 100 public-initiated calls.

- Highest hourly ratio: 11 PM (10.54)
- Lowest hourly ratio: 6 AM (2.16)
- Weekday ratio: 7.96
- Weekend ratio: 5.84

Sensitivity analyses indicate that the general hourly patterns are reasonably consistent across years and alternative denominator definitions.

## Testing and Validation

Six reusable Python functions are implemented in `src/stop_utils.py`.

All 13 unit tests passed in the development environment.

The complete police stop analysis pipeline was successfully executed using GNU Make, with an exit code of zero following the restoration of the geographic notebook.

## Limitations

- Proactive police activity is measured using an analytical proxy.
- Original police stop timestamps are assumed to represent local time.
- Police stop coordinates have limited spatial precision.
- ZIP codes and Census ZCTAs are not identical.
- Stop-to-call ratios do not represent individual police response probabilities.
- Observed associations do not establish causation.

## Team Contributions and Reflections

### Police Stop Analysis — Heejae Lee

Contributions include data exploration, preprocessing, geographic and temporal analyses, reusable Python functions, unit testing, analytical visualizations, data documentation, and automation of the police stop analysis pipeline.

Individual contributions and reflections are documented in [contributions.qmd](contributions.qmd).

AI usage is documented in [ai-documentation.txt](ai-documentation.txt).

The police stop narrative report is available in [02_stops-vs-calls.qmd](02_stops-vs-calls.qmd).

Additional team contributions will be incorporated before final submission.

### Calls for Service Analysis - Julio Diaz

I developed `notebooks/04_calls_for_service.ipynb`, which checks the call data and analyzes Berkeley calls for service by source, year, month, weekday, local hour, and call type. The notebook includes summary tables, visualizations, and written interpretations. It can be run with `make calls-for-service` and is included in the full analysis pipeline.

This analysis helped me practice checking data quality and choosing fair comparisons, such as using complete years when comparing monthly patterns. I also learned to describe patterns in the data without treating them as explanations for why calls occurred.
