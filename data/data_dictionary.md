# Data Dictionary

## 1. Overview

This document describes the variables, preprocessing decisions, and analytical measures used in the police stop component of the project. The crime component is described in Section 12.

The proposed study period is January 1, 2024 through December 31, 2025.

The original datasets are obtained from the Berkeley Police Department. Supplementary geographic boundaries are obtained from the U.S. Census Bureau.

See `data/README.md` for data sources and acquisition instructions.

## 2. Processed Police Stop Dataset

File: `data/processed/stop_events_2024_2025.csv`

- Observations: 8,752
- Variables: 12
- Unit of observation: One unique police stop event

| Variable | Data Type | Description |
|---|---|---|
| LEA_Record_ID | String | Unique stop event identifier |
| datetime | Datetime | Combined stop date and time |
| date | Date | Calendar date of the stop |
| year | Integer | Calendar year |
| month | Integer | Calendar month (1-12) |
| day_of_week | String | Day of the week |
| hour | Integer | Hour of day (0-23) |
| City | String | Reported city of the stop |
| Latitude | Float | Geographic latitude |
| Longitude | Float | Geographic longitude |
| CallForService | String | Indicator of whether the stop is associated with a call for service |
| activity | String | Derived police activity classification |

## 3. Processed Calls for Service Dataset

File: `data/processed/stop_analysis_calls_2024_2025.csv`

- Observations: 120,419
- Variables: 13
- Unit of observation: One recorded service incident

| Variable | Data Type | Description |
|---|---|---|
| Incident_Number | String | Unique incident identifier |
| datetime | Datetime | Incident creation timestamp converted to Berkeley local time |
| date | Date | Local calendar date |
| year | Integer | Calendar year |
| month | Integer | Calendar month (1-12) |
| day_of_week | String | Day of the week |
| hour | Integer | Hour of day (0-23) |
| City | String | Reported city |
| Block_Address | String | Reported block-level incident address |
| ZIP_Code | String | Five-digit geographic identifier |
| Call_Type | String | Recorded incident category |
| Source | String | Reported source of the incident |
| activity | String | Derived call source classification |

## 4. Activity Classification

### Police Stops

| Original CallForService Value | Derived Classification |
|---|---|
| N | Proactive |
| Y | Call-related |
| Missing or unrecognized value | Unknown |

Stops not associated with calls for service are used as a proxy for proactive police activity. This classification does not establish that every such stop was independently initiated by an officer.

### Calls for Service

| Original Source | Derived Classification |
|---|---|
| Telephone | Public-initiated |
| 911 Call | Public-initiated |
| OnLine | Public-initiated |
| Cellular | Public-initiated |
| Voice over Internet Protocol | Public-initiated |
| Officer Initiated | Officer-initiated |
| On View | Officer-initiated |
| Traffic Stop | Officer-initiated |
| Other, ambiguous, or missing values | Unknown |

These classifications are analytical definitions used in this project. They should not be interpreted as independently verified official BPD classifications.

## 5. Supplementary Geographic Variables

The geographic analysis uses the 2024 TIGER/Line ZCTA boundaries.

| Variable | Data Type | Description |
|---|---|---|
| ZCTA5CE20 | String | Original Census ZCTA identifier |
| ZCTA | String | Standardized five-digit geographic identifier |
| geometry | Geometry | Geographic point or polygon representation |
| boundary_distance_m | Float | Distance from a stop location to its assigned ZCTA boundary in meters |
| near_boundary | Boolean | Indicator of whether the stop is within 75 meters of its assigned boundary |

The ZCTA identifiers assigned to police stops are obtained through a spatial join. Calls for service are matched using their reported ZIP codes.

The spatial analysis assumes that the original stop coordinates use WGS84. Distances are calculated using the projected coordinate system EPSG:32610.

## 6. Preprocessing Decisions

### Temporal Processing

- Restrict records to the 2024-2025 study period.
- Combine StopDate and StopTime into a single timestamp.
- Interpret call timestamps as UTC and convert them to America/Los_Angeles.
- Provisionally interpret original stop timestamps as local clock times.
- Exclude records without valid timestamps.

### Event Consolidation

- Consolidate police stop records using LEA_Record_ID.
- Check consistency across repeated stop identifiers before consolidation.
- Count each unique stop event once.
- Verify the uniqueness of Incident_Number in the calls dataset.

### Geographic Filtering

- Retain police stops with Berkeley as their reported city.
- Exclude calls with recorded non-Berkeley addresses.
- Preserve missing coordinates and ZIP codes for eligible temporal analyses.
- Exclude unmatched or missing geographic identifiers from geographic analyses.

### Missing Data

Missing values are not automatically replaced with estimated values.

Records are excluded only when the missing information is required for the corresponding analysis.

## 7. Derived Analytical Measures

| Measure | Definition |
|---|---|
| All Stops | Number of eligible unique police stop events |
| Proactive Stops | Number of stop events classified as proactive |
| Public Calls | Number of incidents classified as public-initiated |
| Stop Share (%) | Area or time interval's stop count divided by the total eligible stop count, multiplied by 100 |
| Proactive Share (%) | Area's proactive stop count divided by the total eligible proactive stop count, multiplied by 100 |
| Call Share (%) | Area or time interval's public call count divided by the total eligible public call count, multiplied by 100 |
| Stop-Call Gap (pp) | Stop share minus public call share |
| Proactive-Call Gap (pp) | Proactive stop share minus public call share |
| Stops per 100 Calls | Proactive stop count divided by public call count, multiplied by 100 |

Ratios with zero denominators are represented as missing values rather than infinity.

## 8. Analytical Samples

| Analysis | Police Stops | Public Calls |
|---|---:|---:|
| RQ1: Geographic comparison (all stops) | 8,702 | 89,439 |
| RQ1: Geographic comparison (proactive stops) | 6,596 | 89,439 |
| RQ2: Temporal comparison (proactive stops) | 6,612 | 89,574 |

The analytical sample sizes differ because geographic analyses require usable geographic identifiers, while temporal analyses do not.

These counts correspond to the data snapshot used in the current analysis.

## 9. Sensitivity Analyses

### Geographic Analysis

- Exclude stop events within 75 meters of ZCTA boundaries.
- Repeat the correlation analysis without ZCTA 94720.

### Temporal Analysis

- Compare hourly patterns separately for 2024 and 2025.
- Compare ratios using public-initiated calls and all calls for service as alternative denominators.

## 10. Limitations

- Police stop coordinates have limited spatial precision.
- ZIP codes and Census ZCTAs are not identical.
- Reported geographic fields may contain inaccuracies.
- Activity classifications are analytical proxies.
- Original timestamp conventions require further confirmation.
- Stop-to-call ratios do not measure individual police response probabilities.
- Observed associations do not establish causation.

## 11. Reproducibility

The preprocessing and analytical procedures are implemented in the following notebooks:

1. `notebooks/01_stop_exploration.ipynb`
2. `notebooks/02_stop_preprocessing.ipynb`
3. `notebooks/03_stop_geographic.ipynb`
4. `notebooks/04_stop_temporal.ipynb`

Reusable Python functions are maintained in `src/stop_utils.py`.

Unit tests are maintained in `tests/test_stop_utils.py`.

Generated figures and analytical tables are stored in `outputs/figures/` and `outputs/tables/`, respectively.

The raw datasets are preserved without modification.

## 12. Crime Cases Component

### Processed Crime Cases Dataset

File: `data/processed/crime_cases_2024_2025.csv`

- Observations: 19,410
- Variables: 12
- Unit of observation: One crime case (the raw data has one row per charge)
- Created by: `notebooks/06_crime_preprocessing.qmd`

| Variable | Data Type | Description |
|---|---|---|
| case_number | String | Unique case identifier (first four digits are the reporting year) |
| datetime | Datetime | Occurrence time in Berkeley local time, saved with its UTC offset |
| year | Integer | Calendar year of occurrence |
| month | Integer | Calendar month (1-12) |
| hour | Integer | Hour of day (0-23) |
| day_of_week | String | Day of the week |
| day_type | String | Weekday or Weekend |
| incident_type | String | Incident category recorded by BPD |
| offense_category | String | Property, Violent, or Other (see below) |
| n_charges | Integer | Number of charge rows combined into the case |
| zcta | String | Five-digit ZIP code, used to match the ZCTAs in the stop analysis |
| estimated_time | Boolean | TRUE if the occurrence time is exactly on the hour |

### Offense Categories

Incident types are grouped with `classify_offense()` in `src/crime_utils.R`.

| Category | Incident types |
|---|---|
| Property | Arson, auto/commercial/residential burglary, fraud/forgery, identity theft, felony and misdemeanor theft, theft from auto, theft from person, vandalism, vehicle stolen |
| Violent | Felony and misdemeanor assault/battery, brandishing a weapon, child abuse, domestic violence, gun/weapon, homicide, kidnapping, robbery, sexual assault (felony, misdemeanor, juvenile) |
| Other | All remaining crime types, such as disturbance, narcotics, vehicle code violations, DUI, and municipal code violations |
| Non-criminal (removed) | 2nd Response, City Incident Documentation, Death Investigation, Missing Adult, Missing Juvenile, Outside Agency Report, Runaway Juvenile, Vehicle Recovered |

### Crime Preprocessing Decisions

- **Consolidation:** Charge-level rows were combined into one row per `Case_Number`. Occurrence time, incident type, block address, and ZIP code were checked to be identical within every case before combining (no conflicts were found).
- **Time zone:** `Occurred_Datetime` is stored in UTC and was converted to America/Los_Angeles, the same as calls for service.
- **Study period:** Cases that occurred from January 1, 2024 through December 31, 2025 (local time) were kept. One case with no occurrence time was dropped.
- **Non-criminal records:** 162 cases with non-criminal incident types were removed.
- **Geography:** ZIP codes were standardized to five digits. All cases had a usable ZIP code.
- **Estimated times:** About 33% of occurrence times are exactly on the hour, which suggests many are approximate. These are flagged rather than removed and used in a sensitivity check.

### Crime Analytical Sample

| Step | Cases |
|---|---:|
| Raw rows (charges) | 146,882 |
| Unique cases (2016–2026) | 107,305 |
| Cases occurring in 2024–2025 | 19,572 |
| After removing non-criminal records | 19,410 |

### Crime Reproducibility

The crime notebooks are written in R (Quarto):

1. `notebooks/05_crime_exploration.qmd`
2. `notebooks/06_crime_preprocessing.qmd`

Reusable R functions are in `src/crime_utils.R`, and unit tests are in `tests/test_crime_utils.R`.