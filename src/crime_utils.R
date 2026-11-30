# Helper functions for the crime cases analysis (Berkeley PD Cases data)
# load with: source("src/crime_utils.R")

# these columns are about the whole case, so they should be the same
# on every row of a case (the other columns change per charge)
CASE_FIELDS <- c("Occurred_Datetime", "Incident_Type",
                 "Block_Address", "ZIP_Code")

# incident types that aren't actually crimes (admin records)
NON_CRIMINAL_TYPES <- c(
  "2nd Response", "City Incident Documentation", "Death Investigation",
  "Missing Adult", "Missing Junvenile", "Outside Agency Report",
  "Runaway Juvenile (601 W&I)", "Vehicle Recovered")

PROPERTY_TYPES <- c(
  "Arson", "Burglary Auto", "Burglary Commercial", "Burglary Residential",
  "Fraud/Forgery", "Identity Theft", "Theft Felony (over $950)",
  "Theft from Auto", "Theft from Person", "Theft Misdemeanor (Under $950)",
  "Vandalism", "Vehicle Stolen")

VIOLENT_TYPES <- c(
  "Assault/Battery Felony", "Assault/Battery Misdemeanor",
  "Brandishing a weapon", "Child Abuse", "Domestic violence",
  "Gun/Weapon", "Homicide", "Kidnapping", "Robbery",
  "Sexual Assault Felony", "Sexual Assault Juvenile",
  "Sexual Assault Misdemeanor")

#' @title Parse case times
#' @description Converts Occurred_Datetime (stored in UTC, like
#'   "2025/05/11 06:00:00+00") to Berkeley local time
#' @param x character vector of timestamps
#' @return POSIXct vector in America/Los_Angeles time (NA if invalid)
#' @examples
#' parse_case_datetime("2025/01/15 18:00:00+00")
parse_case_datetime <- function(x) {
  # take off the "+00" and read as UTC
  utc_times <- lubridate::ymd_hms(sub("\\+00$", "", x),
                                  tz = "UTC", quiet = TRUE)
  lubridate::with_tz(utc_times, tzone = "America/Los_Angeles")
}


#' @title Consolidate cases
#' @description The raw data has one row per charge, so one case can
#'   show up multiple times. This keeps one row per case, but first
#'   checks that the case-level columns match across those rows.
#' @param df data frame of charge-level rows
#' @param id_col column with the case id
#' @param case_fields columns that should be the same within a case
#' @return data frame with one row per case plus n_charges
#'   (number of charges in the case)
#' @examples
#' charges <- data.frame(Case_Number = c("A", "A", "B"),
#'                       ZIP_Code = c("94704", "94704", "94710"))
#' consolidate_cases(charges, case_fields = "ZIP_Code")
consolidate_cases <- function(df, id_col = "Case_Number",
                              case_fields = CASE_FIELDS) {
  missing_cols <- setdiff(c(id_col, case_fields), names(df))
  if (length(missing_cols) > 0) {
    stop("df is missing column(s): ", paste(missing_cols, collapse = ", "))
  }

  # count distinct values of each field within each case
  distinct_counts <- df |>
    dplyr::group_by(.data[[id_col]]) |>
    dplyr::summarise(dplyr::across(dplyr::all_of(case_fields),
                                   dplyr::n_distinct))

  has_conflict <- apply(distinct_counts[case_fields] > 1, 1, any)

  if (any(has_conflict)) {
    bad_ids <- distinct_counts[[id_col]][has_conflict]
    stop(sum(has_conflict), " case(s) have conflicting values (e.g. ",
         paste(head(bad_ids, 3), collapse = ", "), ")")
  }

  df |>
    dplyr::add_count(.data[[id_col]], name = "n_charges") |>
    dplyr::distinct(.data[[id_col]], .keep_all = TRUE)
}


#' @title Standardize ZIP codes
#' @description Cleans ZIP codes into 5 digits so they match the ZCTAs
#'   in the stop analysis (handles "94702.0", ZIP+4, extra spaces)
#' @param x vector of ZIP codes
#' @return character vector of 5-digit ZIPs (NA if it can't be fixed)
#' @examples
#' standardize_zip(c("94704", " 94710 ", "94702.0", "94705-1234"))
standardize_zip <- function(x) {
  zips <- trimws(as.character(x))
  zips <- sub("\\.0$", "", zips)
  zips <- substr(zips, 1, 5)
  ifelse(grepl("^[0-9]{5}$", zips), zips, NA_character_)
}


#' @title Flag estimated times
#' @description Marks times that are exactly on the hour (like 12:00:00),
#'   since a lot of crime times seem to be estimates
#' @param x POSIXct vector
#' @return logical vector (missing times give FALSE)
#' @examples
#' flag_estimated_time(as.POSIXct(c("2025-01-01 12:00:00",
#'                                  "2025-01-01 12:15:00")))
flag_estimated_time <- function(x) {
  if (!inherits(x, "POSIXt")) {
    stop("x needs to be a date-time (POSIXct), not ", class(x)[1])
  }
  on_hour <- lubridate::minute(x) == 0 & lubridate::second(x) == 0
  !is.na(on_hour) & on_hour
}


#' @title Classify offenses
#' @description Groups incident types into Property, Violent, Other,
#'   or Non-criminal
#' @param incident_type character vector of incident types
#' @return character vector of categories (NA if missing)
#' @examples
#' classify_offense(c("Burglary Auto", "Robbery", "Disturbance"))
classify_offense <- function(incident_type) {
  dplyr::case_when(
    is.na(incident_type) ~ NA_character_,
    incident_type %in% NON_CRIMINAL_TYPES ~ "Non-criminal",
    incident_type %in% PROPERTY_TYPES ~ "Property",
    incident_type %in% VIOLENT_TYPES ~ "Violent",
    TRUE ~ "Other"
  )
}


#' @title Share by group
#' @description Counts each group and gets its percent of the total
#'   (NAs are dropped)
#' @param x vector of group labels (e.g. ZCTA or hour)
#' @return data frame with group, count, and share (percent)
#' @examples
#' share_by_group(c("94704", "94704", "94710", NA))
share_by_group <- function(x) {
  x <- x[!is.na(x)]
  if (length(x) == 0) {
    stop("x has no non-missing values")
  }
  counts <- sort(table(x), decreasing = TRUE)
  data.frame(
    group = names(counts),
    count = as.integer(counts),
    share = as.numeric(counts) / sum(counts) * 100
  )
}

#' @title Rate per 100
#' @description Ratio of two counts times a scale, e.g. crimes per 100
#'   calls (same idea as rate_ratio() in stop_utils.py)
#' @param numerator counts on top
#' @param denominator counts on bottom (same length)
#' @param scale default 100
#' @return numeric vector, NA where the denominator is 0
#' @examples
#' rate_per(c(10, 5), c(100, 0))
rate_per <- function(numerator, denominator, scale = 100) {
  if (length(numerator) != length(denominator)) {
    stop("numerator and denominator need the same length (",
         length(numerator), " vs ", length(denominator), ")")
  }
  denominator[denominator == 0] <- NA
  numerator / denominator * scale
}
