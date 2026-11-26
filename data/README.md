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

## Data Acquisition Instructions

1. Visit the Berkeley Police Department Transparency
   Initiative data portal.
2. Search for each dataset using its name listed above.
3. Download each dataset in CSV format.
4. Create a `data/raw/` directory from the project root.
5. Save the downloaded files in `data/raw/` using their original filenames.

## Data Management

Raw datasets are excluded from Git version control through `.gitignore`.

The original files will remain unchanged. Data cleaning and transformations will be performed using reproducible Python code.

Processed data will be stored separately from the original datasets.

## Reproducibility Note

The source datasets may be updated over time. The download date is recorded to document the data snapshot used in this project.

The exact analysis period, filtering criteria, and variable definitions will be documented after inspecting the datasets.