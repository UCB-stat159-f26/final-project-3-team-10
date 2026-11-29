# Makefile for the Berkeley Police Department analysis

PYTHON ?= python
NBCONVERT = $(PYTHON) -m nbconvert
NB_OPTIONS = --to notebook --execute --ExecutePreprocessor.timeout=1200 --ExecutePreprocessor.kernel_name=python3 --inplace

.PHONY: all env report stop-analysis check-data test explore preprocess geographic temporal calls-for-service

# Default target
all: report

# Complete police stop analysis pipeline
stop-analysis: geographic temporal calls-for-service

# Check required raw datasets
check-data:
	$(PYTHON) -c "from pathlib import Path; files = ['data/raw/Berkeley_PD_Stop_Data_2024-Current.csv', 'data/raw/callsforservice_csv.csv', 'data/raw/tl_2024_us_zcta520/tl_2024_us_zcta520.shp', 'data/raw/tl_2024_us_zcta520/tl_2024_us_zcta520.shx', 'data/raw/tl_2024_us_zcta520/tl_2024_us_zcta520.dbf', 'data/raw/tl_2024_us_zcta520/tl_2024_us_zcta520.prj']; missing = [f for f in files if not Path(f).is_file()]; assert not missing, f'Missing raw files: {missing}'; print('Required raw data files verified.')"

# Run unit tests
test:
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
	$(NBCONVERT) $(NB_OPTIONS) notebooks/04_calls_for_service.ipynb

# Create the reproducible Conda environment
env:
	conda env create -f environment.yml

# Generate the narrative report after completing the analysis
report: stop-analysis
	quarto render 02_stops-vs-calls.qmd