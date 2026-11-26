"""Utility functions for police stop and calls for service analysis."""

import pandas as pd


def parse_stop_datetime(df):
    """Combine stop dates and times into a datetime Series.

    Parameters
    ----------
    df : pandas.DataFrame
        Stop records containing StopDate and StopTime.

    Returns
    -------
    pandas.Series
        Parsed timestamps. Invalid values are returned as NaT.
    """
    timestamps = pd.to_datetime(
        df["StopDate"].astype("string") + " " +
        df["StopTime"].astype("string"),
        format = "%m/%d/%Y %H:%M",
        errors = "coerce"
    )

    return timestamps


def parse_call_datetime(df):
    """Convert call timestamps from UTC to Berkeley local time.

    Parameters
    ----------
    df : pandas.DataFrame
        Call records containing CreateDatetime.

    Returns
    -------
    pandas.Series
        Timestamps in the America/Los_Angeles timezone.
        Invalid values are returned as NaT.
    """
    timestamps = pd.to_datetime(
        df["CreateDatetime"],
        format = "mixed",
        errors = "coerce",
        utc = True
    )

    return timestamps.dt.tz_convert("America/Los_Angeles")

def classify_stop_activity(df):
    """Classify stop events using the CallForService indicator.

    Stops not associated with calls for service are treated
    as a proxy for proactive police activity.

    Parameters
    ----------
    df : pandas.DataFrame
        Stop events containing CallForService.

    Returns
    -------
    pandas.Series
        Activity classification for each stop event.
    """
    categories = {
        "N": "Proactive",
        "Y": "Call-related"
    }

    return (
        df["CallForService"]
        .astype("string")
        .str.strip()
        .str.upper()
        .map(categories)
        .fillna("Unknown")
    )


def classify_call_source(df):
    """Classify calls by their reported source.

    Parameters
    ----------
    df : pandas.DataFrame
        Call records containing Source.

    Returns
    -------
    pandas.Series
        Public-initiated, officer-initiated, or unknown
        source classifications.
    """
    categories = {
        "telephone": "Public-initiated",
        "911 call": "Public-initiated",
        "online": "Public-initiated",
        "cellular": "Public-initiated",
        "voice over internet protocol": "Public-initiated",
        "officer initiated": "Officer-initiated",
        "on view": "Officer-initiated",
        "traffic stop": "Officer-initiated"
    }

    return (
        df["Source"]
        .astype("string")
        .str.strip()
        .str.lower()
        .map(categories)
        .fillna("Unknown")
    )