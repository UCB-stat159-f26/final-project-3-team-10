# Data Sources and Acquisition

## Overview

This project uses publicly available data from the Berkeley Police Department Transparency Initiative to compare calls for service, police stops, and reported crime across Berkeley.

## Data Source

Berkeley Police Department Transparency Initiative:

https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/search

## Raw Datasets

### 1. Police Stop Data

- Dataset: Berkeley PD Stop Data (2024 - Current)
- File: Berkeley_PD_Stop_Data_2024-Current.csv
- Format: CSV
- Download date: November 26, 2026

Reference:
https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/pages/stop-data

### 2. Calls for Service

- Dataset: callsforservice_csv
- File: callsforservice_csv.csv
- Format: CSV
- Download date: November 26, 2026

### 3. Crime Data

- Dataset: Berkeley PD Cases 2016 to Current
- File: Berkeley_PD_Cases_2016_to_Current.csv
- Format: CSV (downloaded from the Feature Service using Download → CSV)
- Download date: November 29, 2026

Reference:
https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/pages/crimes

Each row in this file is one charge, so a case with several charges shows up more than once. The analysis combines these into one row per case.

#### Why Cases and not the Arrests Log

The Transparency Hub has a few files related to crime and arrests. The Arrests Log only covers about the most recent month and has no location information, so it can't be used for a 2024–2025 comparison by area. The Jail Bookings file only covers the last 30 days. The Cases dataset goes back to 2016 and includes the incident type, occurrence time, and ZIP code for every case, so it is the one used here.

## Data Acquisition Instructions

1. Visit the Berkeley Police Department Transparency
   Initiative data portal.
2. Search for each dataset using its name listed above.
3. Download each dataset in CSV format.
4. Create a `data/raw/` directory from the project root.
5. Save the downloaded files in `data/raw/` using their original filenames.

## Data Management

Raw datasets are excluded from Git version control through `.gitignore`.

The original files will remain unchanged. Data cleaning and transformations are done with reproducible Python code (stops and calls) and R code (crime cases).

Processed data will be stored separately from the original datasets.

## Processed Data

- `data/processed/crime_cases_2024_2025.csv`: cleaned crime cases for 2024–2025, one row per case. Created by `notebooks/06_crime_preprocessing.qmd`. This file is small (about 2 MB), so it is kept in the repository and the crime analysis notebooks can run without the raw data.

## Reproducibility Note

The source datasets may be updated over time. The download date is recorded to document the data snapshot used in this project.

The exact analysis period, filtering criteria, and variable definitions will be documented after inspecting the datasets.

## Supplementary Geographic Data

### U.S. Census Bureau ZCTA Boundaries

- Source: U.S. Census Bureau
- Dataset: 2024 TIGER/Line Shapefiles
- Geographic unit: ZIP Code Tabulation Areas (ZCTAs)
- Download date: November 26, 2026
- Format: Shapefile

Download URL:
https://www2.census.gov/geo/tiger/TIGER2024/ZCTA520/tl_2024_us_zcta520.zip

Download and extract the ZIP file into
`data/raw/tl_2024_us_zcta520/`.

All shapefile components must be stored together in the same directory.

### Purpose

This supplementary dataset provides geographic boundaries for assigning police stop coordinates to ZCTAs and comparing them with the ZIP codes reported in calls for service.

### Limitations

ZCTAs approximate ZIP code geography but are not identical to USPS ZIP codes. Police stop coordinates also have limited spatial precision, which may introduce uncertainty near geographic boundaries.