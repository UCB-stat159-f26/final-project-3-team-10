# Makefile for the Berkeley Police Department analysis

PYTHON ?= python
NBCONVERT = $(PYTHON) -m nbconvert
NB_OPTIONS = --to notebook --execute --ExecutePreprocessor.timeout=1200 --ExecutePreprocessor.kernel_name=python3 --inplace
RSCRIPT ?= Rscript
QUARTO ?= quarto
ENV_NAME = bpd-analysis

.PHONY: all env report stop-analysis check-data test explore preprocess geographic temporal calls-for-service \
	combined-figures main website calls-report crime-analysis crime-report crime-check-data crime-test crime-explore crime-preprocess crime-geographic crime-temporal

# Default target: run every analysis and render all reports
all: main

# Complete police stop analysis pipeline
stop-analysis: geographic temporal calls-for-service

# Check required raw datasets
check-data:
	$(PYTHON) -c "from pathlib import Path; files = ['data/raw/Berkeley_PD_Stop_Data_2024-Current.csv', 'data/raw/callsforservice_csv.csv', 'data/raw/tl_2024_us_zcta520/tl_2024_us_zcta520.shp', 'data/raw/tl_2024_us_zcta520/tl_2024_us_zcta520.shx', 'data/raw/tl_2024_us_zcta520/tl_2024_us_zcta520.dbf', 'data/raw/tl_2024_us_zcta520/tl_2024_us_zcta520.prj']; missing = [f for f in files if not Path(f).is_file()]; assert not missing, f'Missing raw files: {missing}'; print('Required raw data files verified.')"

# Run unit tests (Python and R)
test: crime-test
	$(PYTHON) -m pytest tests/test_stop_utils.py -v

# Execute exploratory analysis
explore: check-data test
	$(NBCONVERT) $(NB_OPTIONS) notebooks/01_stop_exploration.ipynb

# Generate processed datasets
preprocess: explore
	$(NBCONVERT) $(NB_OPTIONS) notebooks/02_stop_preprocessing.ipynb

# Research Question 1: Geographic analysis
geographic: preprocess
	$(NBCONVERT) $(NB_OPTIONS) notebooks/03_stop_geographic.ipynb

# Research Question 2: Temporal analysis
temporal: preprocess
	$(NBCONVERT) $(NB_OPTIONS) notebooks/04_stop_temporal.ipynb

# Run the Berkeley calls-for-service analysis
calls-for-service: check-data
	$(NBCONVERT) $(NB_OPTIONS) notebooks/00_calls_for_service.ipynb

# Create the Conda environment, or update it if it already exists.
# conda env update creates the environment when it doesn't exist yet,
# so this one command works on macOS, Linux, and Windows
env:
	conda env update -n $(ENV_NAME) -f environment.yml --prune

# Generate the narrative report after completing the analysis
report: stop-analysis
	quarto render 02_stops-vs-calls.qmd

# Crime analysis (R / Quarto)

# Complete crime analysis pipeline
crime-analysis: crime-geographic crime-temporal

# Render the crime narrative report after running the crime analysis
crime-report: crime-analysis
	$(QUARTO) render 03_crime-vs-calls.qmd

# Check the raw crime data is downloaded
crime-check-data:
	$(RSCRIPT) -e "f <- 'data/raw/Berkeley_PD_Cases_2016_to_Current.csv'; if (!file.exists(f)) stop('Missing raw file: ', f); message('Crime raw data file verified.')"

# Run the R unit tests
crime-test:
	$(RSCRIPT) -e "testthat::test_dir('tests', stop_on_failure = TRUE)"

# Explore the raw crime data
crime-explore: crime-check-data crime-test
	$(QUARTO) render notebooks/05_crime_exploration.qmd

# Clean the crime data and save data/processed/crime_cases_2024_2025.csv
crime-preprocess: crime-explore
	$(QUARTO) render notebooks/06_crime_preprocessing.qmd

# Crime RQ1: geographic analysis (uses the stop geographic tables)
crime-geographic: crime-preprocess
	$(QUARTO) render notebooks/07_crime_geographic.qmd

# Crime RQ2: temporal analysis (uses the stop temporal tables)
crime-temporal: crime-preprocess
	$(QUARTO) render notebooks/08_crime_temporal.qmd

# Main report

# Combined calls, stops, and crime figures for the main report
combined-figures: stop-analysis crime-analysis
	$(QUARTO) render notebooks/09_combined_figures.qmd

# Render the calls report after running the calls analysis
calls-report: calls-for-service
	$(QUARTO) render 01_calls-for-service.qmd

# Render the main narrative after everything else
main: report calls-report crime-report combined-figures
	$(QUARTO) render main.qmd
# Website

# Render the project website into _site/ (uses the saved results in _freeze/)
website:
	$(QUARTO) render
