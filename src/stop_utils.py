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