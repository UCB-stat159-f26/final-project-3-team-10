"""Unit tests for stop data utility functions."""

import pandas as pd

from src.stop_utils import (
    parse_stop_datetime,
    parse_call_datetime,
    classify_stop_activity,
    classify_call_source
)


def test_parse_stop_datetime():
    df = pd.DataFrame({
        "StopDate": ["01/15/2024"],
        "StopTime": ["13:30"]
    })

    result = parse_stop_datetime(df)

    assert result.iloc[0] == pd.Timestamp("2024-01-15 13:30")


def test_parse_stop_datetime_invalid():
    df = pd.DataFrame({
        "StopDate": ["invalid"],
        "StopTime": ["13:30"]
    })

    result = parse_stop_datetime(df)

    assert pd.isna(result.iloc[0])


def test_parse_call_datetime():
    df = pd.DataFrame({
        "CreateDatetime": ["2024-01-15 18:00:00+00:00"]
    })

    result = parse_call_datetime(df)

    assert result.iloc[0] == pd.Timestamp(
        "2024-01-15 10:00:00",
        tz = "America/Los_Angeles"
    )


def test_parse_call_datetime_summer():
    df = pd.DataFrame({
        "CreateDatetime": ["2024-07-15 18:00:00+00:00"]
    })

    result = parse_call_datetime(df)

    assert result.iloc[0] == pd.Timestamp(
        "2024-07-15 11:00:00",
        tz = "America/Los_Angeles"
    )


def test_parse_call_datetime_missing():
    df = pd.DataFrame({
        "CreateDatetime": [None]
    })

    result = parse_call_datetime(df)

    assert pd.isna(result.iloc[0])

def test_classify_stop_activity():
    df = pd.DataFrame({
        "CallForService": ["N", "Y", " n ", None, "X"]
    })

    result = classify_stop_activity(df)

    assert result.tolist() == [
        "Proactive",
        "Call-related",
        "Proactive",
        "Unknown",
        "Unknown"
    ]


def test_classify_call_source():
    df = pd.DataFrame({
        "Source": [
            "Telephone",
            "911 Call",
            "OnLine",
            "Officer Initiated",
            "On View",
            "Traffic Stop"
        ]
    })

    result = classify_call_source(df)

    assert result.tolist() == [
        "Public-initiated",
        "Public-initiated",
        "Public-initiated",
        "Officer-initiated",
        "Officer-initiated",
        "Officer-initiated"
    ]


def test_classify_call_source_unknown():
    df = pd.DataFrame({
        "Source": ["Other", None, "CHP Transfer", "Alarm"]
    })

    result = classify_call_source(df)

    assert result.tolist() == ["Unknown"] * 4