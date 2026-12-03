import os

import pandas as pd
import streamlit as st
from dotenv import load_dotenv
from sqlalchemy import create_engine, text


load_dotenv()


def _get_database_url() -> str:
    """
    Retrieve the database connection string.

    Local development:
        .env -> DATABASE_URL

    Deployment:
        Streamlit secrets -> DATABASE_URL
    """

    database_url = os.getenv("DATABASE_URL")

    if not database_url:
        try:
            database_url = st.secrets["DATABASE_URL"]
        except Exception:
            database_url = None

    if not database_url:
        raise RuntimeError(
            "DATABASE_URL was not found. "
            "Add it to your local .env file or Streamlit secrets."
        )

    # Use psycopg v3 with SQLAlchemy.
    if database_url.startswith("postgresql://"):
        database_url = database_url.replace(
            "postgresql://",
            "postgresql+psycopg://",
            1,
        )

    return database_url


@st.cache_resource
def get_engine():
    """
    Create and cache the SQLAlchemy database engine.
    """

    return create_engine(
        _get_database_url(),
        pool_pre_ping=True,
    )


@st.cache_data(ttl=300)
def load_mart(mart_name: str) -> pd.DataFrame:
    """
    Load one of the validated dashboard marts.
    """

    allowed_marts = {
        "mart_executive_monthly",
        "mart_acquisition_channel",
        "mart_retention_cohort",
        "mart_commercial_portfolio",
        "mart_enterprise_accounts",
        "mart_payment_health",
    }

    if mart_name not in allowed_marts:
        raise ValueError(
            f"Unsupported dashboard mart: {mart_name}"
        )

    query = text(
        f"""
        SELECT *
        FROM {mart_name}
        """
    )

    return pd.read_sql_query(
        query,
        get_engine(),
    )