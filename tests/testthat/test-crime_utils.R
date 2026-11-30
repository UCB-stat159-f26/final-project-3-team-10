# tests for src/crime_utils.R
# run from project root: Rscript -e "testthat::test_dir('tests/testthat')"

source(file.path("..", "..", "src", "crime_utils.R"), chdir = TRUE)


# --- parse_case_datetime ---

test_that("parse_case_datetime converts UTC to Pacific standard time", {
  result <- parse_case_datetime("2025/01/15 18:00:00+00")
  expected <- as.POSIXct("2025-01-15 10:00:00", tz = "America/Los_Angeles")
  expect_equal(result, expected)
})

test_that("parse_case_datetime handles daylight saving time", {
  result <- parse_case_datetime("2025/07/15 18:00:00+00")
  expected <- as.POSIXct("2025-07-15 11:00:00", tz = "America/Los_Angeles")
  expect_equal(result, expected)
})

test_that("parse_case_datetime returns NA for invalid values", {
  result <- parse_case_datetime(c(NA, "not a date"))
  expect_true(all(is.na(result)))
})


# --- consolidate_cases ---

charge_rows <- data.frame(
  Case_Number = c("A", "A", "B"),
  Occurred_Datetime = c("2025/01/01 10:00:00+00", "2025/01/01 10:00:00+00",
                        "2025/02/01 10:00:00+00"),
  Incident_Type = c("Robbery", "Robbery", "Vandalism"),
  Block_Address = c("2100 CENTER ST", "2100 CENTER ST", NA),
  ZIP_Code = c("94704", "94704", "94710"),
  Statute = c("PC 211", "PC 245", "PC 594")
)

test_that("consolidate_cases keeps one row per case", {
  result <- consolidate_cases(charge_rows)
  expect_equal(nrow(result), 2)
  expect_false(any(duplicated(result$Case_Number)))
})

test_that("consolidate_cases counts charges per case", {
  result <- consolidate_cases(charge_rows)
  expect_equal(result$n_charges[result$Case_Number == "A"], 2)
  expect_equal(result$n_charges[result$Case_Number == "B"], 1)
})

test_that("consolidate_cases stops when a case has conflicting values", {
  conflicting <- charge_rows
  conflicting$ZIP_Code[2] <- "94702"   # same case but different zip
  expect_error(consolidate_cases(conflicting), "conflicting")
})

test_that("consolidate_cases stops when a required column is missing", {
  expect_error(consolidate_cases(charge_rows[, -5]), "missing")
})


# --- standardize_zip ---

test_that("standardize_zip cleans common formats", {
  raw <- c("94704", " 94710 ", "94702.0", "94705-1234")
  expect_equal(standardize_zip(raw), c("94704", "94710", "94702", "94705"))
})

test_that("standardize_zip returns NA for invalid values", {
  expect_true(all(is.na(standardize_zip(c("9470", "ABCDE", NA)))))
})


# --- flag_estimated_time ---

test_that("flag_estimated_time flags times exactly on the hour", {
  times <- as.POSIXct(c("2025-01-01 00:00:00", "2025-01-01 12:00:00",
                        "2025-01-01 12:15:00", NA), tz = "UTC")
  expect_equal(flag_estimated_time(times), c(TRUE, TRUE, FALSE, FALSE))
})

test_that("flag_estimated_time rejects non-datetime input", {
  expect_error(flag_estimated_time("2025-01-01 12:00:00"), "POSIXct")
})


# --- classify_offense ---

test_that("classify_offense assigns each category", {
  types <- c("Burglary Auto", "Robbery", "Disturbance",
             "Vehicle Recovered", NA)
  expect_equal(classify_offense(types),
               c("Property", "Violent", "Other", "Non-criminal", NA))
})


# --- share_by_group ---

test_that("share_by_group shares sum to 100 and ignore NA", {
  result <- share_by_group(c("94704", "94704", "94710", NA, "94702"))
  expect_equal(sum(result$share), 100)
  expect_equal(result$share[result$group == "94704"], 50)
})

test_that("share_by_group stops on all-missing input", {
  expect_error(share_by_group(c(NA, NA)))
})


# --- rate_per ---

test_that("rate_per scales ratios and returns NA for zero denominators", {
  expect_equal(rate_per(c(10, 5), c(100, 0)), c(10, NA))
})

test_that("rate_per stops when lengths differ", {
  expect_error(rate_per(1:3, 1:2), "same length")
})
