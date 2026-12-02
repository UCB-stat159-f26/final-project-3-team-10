# Where People Call for Help vs. Where Police Act

[![Binder](https://mybinder.org/badge_logo.svg)](https://mybinder.org/v2/gh/UCB-stat159-f26/final-project-3-team-10/main)

**Website:** https://ucb-stat159-f26.github.io/final-project-3-team-10/


STAT 159 — Final Project 3\
UC Berkeley, Fall 2026\
Team 10 (Julio Diaz, Heejae Lee, Brianna Jordan)

## Project Overview

This project examines the relationship between public demand for police services, police stop activity, and reported crime in Berkeley.

The project uses three primary datasets from the Berkeley Police Department Transparency Initiative:

-   Calls for Service
-   Police Stop Data
-   Crime Data

Supplementary geographic boundaries from the U.S. Census Bureau are used to facilitate spatial comparisons.

The motivation is to see how three different measures line up across Berkeley: where and when people call for help (calls for service), where and when police act on their own (proactive stops), and where and when crime is reported (crime cases). Each team member led one part:

| Component | Contributor | Language | Narrative report |
|------------------|------------------|------------------|------------------|
| Calls for service | Julio Diaz | Python | [01_calls-for-service.qmd](01_calls-for-service.qmd) |
| Police stops vs. calls | Heejae Lee | Python | [02_stops-vs-calls.qmd](02_stops-vs-calls.qmd) |
| Crime vs. calls and stops | Brianna Jordan | R | [03_crime-vs-calls.qmd](03_crime-vs-calls.qmd) |

All parts use the same study period (January 2024 through December 2025), the same definition of public-initiated calls, and the same 13 ZCTAs for geographic comparisons.

## Calls for Service Analysis

**Contributor:** Julio Diaz

**Assigned Component:** Calls for Service Data

### Research Questions

1.  How do call volume and the mix of call sources vary by month, day of week, and hour of day in Berkeley?
2.  How does the source mix differ across common call types, and how have their annual counts changed over time?

The main comparisons cover January 2024 through December 2025 in Berkeley local time, matching the stop and crime analyses. The notebook also shows annual trends from 2021 through 2025 for historical context.

## Police Stop Analysis

**Contributor:** Heejae Lee

**Assigned Component:** Police Stop Data

**Research Questions:** RQ1 and RQ2

### Research Questions

1.  How does the geographic distribution of police stops compare with the distribution of calls for service across Berkeley?
2.  How does the ratio of officer-initiated stops to calls for service vary by hour of day and day of week?

The current analysis covers January 2024 through December 2025.

Stops not associated with calls for service are used as a proxy for proactive police activity. Public-initiated calls are used as a measure of public demand.

## Crime Analysis

**Contributor:** Brianna Jordan

**Assigned Component:** Crime Data (Berkeley PD Cases)

### Research Questions

1.  Are reported crimes concentrated in the same areas (ZCTAs) as public calls for service and police stops?
2.  How does the number of crime cases per 100 public calls vary by hour of day and day of week?

The crime analysis uses the Berkeley PD Cases (2016 to Current) dataset, limited to cases that occurred from January 2024 through December 2025. The raw data has one row per charge, so charges are combined into one row per case, and non-criminal records are removed, leaving 19,410 crime cases. Call and stop counts come from the tables saved by the stop analysis, so all three measures are directly comparable.

## Repository Structure

| Path | Description |
|------------------------------------|------------------------------------|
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
| environment.yml | Conda environment specification (Python and R) |
| Makefile | Automated analysis pipeline |
| notebooks/00_calls_for_service.ipynb | Calls for service analysis |
| notebooks/05_crime_exploration.qmd | Crime data exploration |
| notebooks/06_crime_preprocessing.qmd | Crime data cleaning and validation |
| notebooks/07_crime_geographic.qmd | Crime geographic analysis (crime RQ1) |
| notebooks/08_crime_temporal.qmd | Crime temporal analysis (crime RQ2) |
| src/crime_utils.R | Reusable R functions |
| tests/test_crime_utils.R | R unit tests |
| notebooks/09_combined_figures.qmd | Combined figures for the main report |
| main.qmd | Main narrative report for the whole project |
| 02_stops-vs-calls.qmd | Police stop narrative report |
| 03_crime-vs-calls.qmd | Crime narrative report |
| ai-documentation.txt | AI usage documentation |
| contributions.qmd | Individual contributions and reflections |
| LICENSE | License for code, text, and data |

## Reproducibility Instructions

### 1. Obtain the Data

Follow the instructions in [Data Sources and Acquisition](data/README.md).

Download the required BPD datasets and supplementary Census ZCTA boundaries and place them in the specified locations under `data/raw/`.

Raw datasets are excluded from Git version control. The notebooks that start from raw data (00 through 06) need these downloads before they can run, including on Binder. Notebooks 07 through 09 and the reports use the processed data and saved tables in the repository, so they run without the raw data.

The stop and calls datasets were downloaded on November 26, 2026, and the crime cases dataset on November 29, 2026. Because the source datasets may be updated, later downloads may not reproduce the exact original results.

### 2. Set Up the Environment

The environment is specified in `environment.yml` and includes both Python (stop and calls analyses) and R (crime analysis), as well as Quarto.

Conda, GNU Make, and Quarto must be installed and available in the system PATH.

Run the following commands from the project root:

```         
make env
conda activate bpd-analysis
```

`make env` creates the `bpd-analysis` environment, or updates it if it already exists.

The analysis was developed and tested using Python 3.13.15 in a Windows virtual environment.

The Conda environment specification is provided for portability, but recreation in a separate Conda environment has not yet been verified.

### 3. Verify the Environment and Data

Run the following commands from the project root:

```         
python -m ipykernel install --sys-prefix --name python3
make check-data
make test
```

GNU Make must be available in the system PATH.

### 4. Reproduce the Analysis

To run everything:

```         
make all
```

To run one part at a time:

```         
make stop-analysis
make crime-analysis
```

For the stop analysis, the Makefile checks the required raw datasets, runs unit tests, executes the exploration and preprocessing notebooks, performs both geographic and temporal analyses, and runs the calls-for-service analysis.

Individual targets are also available:

| Command | Purpose |
|------------------------------------|------------------------------------|
| make check-data | Verify required raw files |
| make test | Run unit tests |
| make explore | Execute exploratory analysis |
| make preprocess | Generate processed datasets |
| make geographic | Execute geographic analysis |
| make temporal | Execute temporal analysis |
| make stop-analysis | Execute the complete police stop analysis |
| make crime-check-data | Verify the raw crime data file |
| make crime-test | Run the R unit tests |
| make crime-explore | Execute the crime data exploration |
| make crime-preprocess | Generate the processed crime dataset |
| make crime-geographic | Execute the crime geographic analysis |
| make crime-temporal | Execute the crime temporal analysis |
| make crime-analysis | Execute the complete crime analysis |
| make crime-report | Execute the crime analysis and render the crime report |
| make env | Create or update the Conda environment |
| make report | Execute the stop analysis and render its Quarto report |
| make calls-report | Run the calls analysis and render the calls report |
| make combined-figures | Make the combined calls, stops, and crime figures |
| make main | Run everything and render the main report |
| make website | Render the project website into _site/ |
| make all | Run all analyses and render all reports (same as make main) |

`make test` runs both the Python and R unit tests. The crime notebooks only need the raw crime file, since they read the call and stop counts from the tables saved by the stop analysis.

None of the analyses use random numbers, so no random seeds are needed.

The full pipeline, including report generation, was successfully tested in the development environment with all 13 unit tests passing and an exit code of zero.

### 5. Generated Outputs

The police stop analysis generates:

-   Two processed datasets
-   Six geographic figures
-   Five geographic analytical tables
-   Eight temporal figures
-   Nine temporal analytical tables

Figures and tables are stored separately from the analysis notebooks to support a report focused on results and interpretation.

## Research Question and Analysis Guide

| Research Question | Analysis Notebook | Final Answer |
|------------------------|------------------------|------------------------|
| Calls: How do call volume and source mix vary over time and across call types? | [Notebook 00](notebooks/00_calls_for_service.ipynb) | [Public Demand: Calls for Service](main.qmd#public-demand-calls-for-service) |
| RQ1: Geographic distribution of police stops and calls for service | [Notebook 03](notebooks/03_stop_geographic.ipynb) | Section 13: Final Findings and Limitations |
| RQ2: Temporal variation in stop-to-call ratios | [Notebook 04](notebooks/04_stop_temporal.ipynb) | Section 9: Final Findings and Limitations |
| Crime RQ1: Geographic distribution of crime, calls, and stops | [Notebook 07](notebooks/07_crime_geographic.qmd) | Section: Answer to Research Question 1 |
| Crime RQ2: Crime cases per 100 public calls by hour and day | [Notebook 08](notebooks/08_crime_temporal.qmd) | Section: Answer to Research Question 2 |

Notebooks 01 and 02 provide the exploratory analysis and preprocessing required for both research questions.

Notebooks 03 and 04 contain the corresponding analytical methods, visualizations, sensitivity analyses, findings, and limitations.

For the crime analysis, notebooks 05 and 06 explore and clean the crime data, and notebooks 07 and 08 answer the two crime research questions. The crime results are summarized in [03_crime-vs-calls.qmd](03_crime-vs-calls.qmd).

The main findings will also be presented in the final report without displaying computational code.

## Key Findings

### Calls for Service

-   In 2024–2025, public-initiated calls peaked in the 4 p.m. hour (5,533 calls) and were lowest in the 5 a.m. hour (1,402 calls), in Berkeley local time.
-   Fridays averaged the most public-initiated calls per day (133.9), and Sundays averaged the fewest (110.8).

### Geographic Analysis

Police stops and public-initiated calls exhibit a strong geographic association across 13 ZCTAs.

-   Pearson correlation: 0.9711
-   Spearman correlation: 0.8956

The overall association remains strong under the examined sensitivity scenarios, although individual geographic shares are sensitive to boundary uncertainty.

### Temporal Analysis

The overall ratio is approximately 7.38 proactive stops per 100 public-initiated calls.

-   Highest hourly ratio: 11 PM (10.54)
-   Lowest hourly ratio: 6 AM (2.16)
-   Weekday ratio: 7.96
-   Weekend ratio: 5.84

Sensitivity analyses indicate that the general hourly patterns are reasonably consistent across years and alternative denominator definitions.

### Crime Analysis

Crime cases are concentrated in almost the same ZCTAs as public calls, and in mostly the same ZCTAs as police stops.

-   Crime vs. public calls: Pearson 0.993, Spearman 0.989
-   Crime vs. police stops: Pearson 0.976, Spearman 0.929

There are about 21.7 crime cases per 100 public calls. The ratio is higher in the evening (5–9 PM) and early morning, and lower in the morning (7–11 AM). Weekdays (22.2) are slightly higher than weekends (20.2). The spikes at midnight and noon mostly come from crime times that were estimated and recorded on the hour. The results hold up without the UC campus, without small ZCTAs, without estimated times, and in each year separately.

## Testing and Validation

Six reusable Python functions are implemented in `src/stop_utils.py`.

All 13 unit tests passed in the development environment.

Seven reusable R functions for the crime analysis are implemented in `src/crime_utils.R`, and all 19 R unit tests in `tests/test_crime_utils.R` pass. The crime preprocessing notebook also checks the cleaned data (one row per case, only 2024–2025, no missing ZIP codes or offense categories) before saving it, and `make crime-analysis` runs the full crime pipeline.

The complete police stop analysis pipeline was successfully executed using GNU Make, with an exit code of zero following the restoration of the geographic notebook.

## License

Code is licensed under the BSD 3-Clause License, text and figures under CC BY 4.0, and the processed data we created under CC0, following the Reproducible Research Standard. See [LICENSE](LICENSE) for details.

## Limitations

-   Proactive police activity is measured using an analytical proxy.
-   Original police stop timestamps are assumed to represent local time.
-   Police stop coordinates have limited spatial precision.
-   ZIP codes and Census ZCTAs are not identical.
-   Stop-to-call ratios do not represent individual police response probabilities.
-   Crime occurrence times are often estimated, and they measure when a crime happened rather than when it was reported.
-   Reported crime only includes crimes that were reported to BPD.
-   Observed associations do not establish causation.

## Team Contributions and Reflections

### Police Stop Analysis — Heejae Lee

Contributions include data exploration, preprocessing, geographic and temporal analyses, reusable Python functions, unit testing, analytical visualizations, data documentation, and automation of the police stop analysis pipeline.

Individual contributions and reflections are documented in [contributions.qmd](contributions.qmd).

AI usage is documented in [ai-documentation.txt](ai-documentation.txt).

The police stop narrative report is available in [02_stops-vs-calls.qmd](02_stops-vs-calls.qmd).

Additional team contributions will be incorporated before final submission.

### Calls for Service Analysis - Julio Diaz

I developed `notebooks/00_calls_for_service.ipynb`, which checks the call data and analyzes Berkeley calls for service by source, year, month, weekday, local hour, and call type. The notebook includes summary tables, visualizations, and written interpretations. It can be run with `make calls-for-service` and is included in the full analysis pipeline.

I wrote and rendered the [calls-for-service report](01_calls-for-service.qmd), aligned its primary comparisons with the 2024–2025 stop and crime analyses, and updated the notebook to save reusable figures and tables under `outputs/`. I also troubleshot the Binder build, verified that the project launched in JupyterLab, and added the Binder badge to the README and main report.

This analysis helped me practice checking data quality and choosing fair comparisons, such as using complete years when comparing monthly patterns. I also learned to describe patterns in the data without treating them as explanations for why calls occurred. My full reflection is in [contributions.qmd](contributions.qmd).

### Crime Analysis - Brianna Jordan

I developed the crime analysis in R: `notebooks/05_crime_exploration.qmd` and `06_crime_preprocessing.qmd` explore and clean the Berkeley PD Cases data, and `07_crime_geographic.qmd` and `08_crime_temporal.qmd` compare crime with public calls and police stops by area and by time. The notebooks use seven tested functions in `src/crime_utils.R`, save their figures and tables under `outputs/`, and can be run with `make crime-analysis`.

I wrote the [crime report](03_crime-vs-calls.qmd) and the [main report](main.qmd), along with `notebooks/09_combined_figures.qmd` for the combined figures. I also added the crime and main report targets and the `make env` update to the Makefile, the R packages to `environment.yml`, the LICENSE, the crime sections of the documentation, and the Quarto website.

This analysis taught me to look closely at the data before trusting it. The arrests data only covered about a month, the crime data had one row per charge instead of per case, and the midnight spike in my results mostly came from estimated times. My full reflection is in [contributions.qmd](contributions.qmd).