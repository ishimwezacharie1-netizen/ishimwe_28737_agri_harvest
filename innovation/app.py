import os

import oracledb
import pandas as pd
import streamlit as st


def get_connection():
    return oracledb.connect(
        user=os.getenv("ORACLE_USER"),
        password=os.getenv("ORACLE_PASSWORD"),
        dsn=os.getenv("ORACLE_DSN"),
    )


@st.cache_data(ttl=60)
def fetch_all(query, params=None):
    with get_connection() as connection:
        return pd.read_sql(query, connection, params=params)


st.set_page_config(
    page_title="Agriculture and Harvesting Dashboard",
    layout="wide",
)

st.title("Agriculture and Harvesting Management System")

try:
    observations = fetch_all(
        """
        SELECT area_name, crop_name, year_number, yield_hg_ha,
               rainfall_mm_year, pesticide_tonnes, avg_temperature_c
        FROM vw_harvest_detail
        """
    )

    left, middle, right = st.columns(3)
    left.metric("Observations", f"{len(observations):,}")
    middle.metric(
        "Average yield",
        f"{observations['YIELD_HG_HA'].mean():,.2f}",
    )
    right.metric(
        "Distinct crops",
        observations["CROP_NAME"].nunique(),
    )

    crop = st.selectbox("Crop", ["All"] + sorted(observations["CROP_NAME"].dropna().unique()))
    area = st.selectbox("Area", ["All"] + sorted(observations["AREA_NAME"].dropna().unique()))

    filtered = observations.copy()
    bind_params = {}
    filtered_query = [
        "SELECT area_name, crop_name, year_number, yield_hg_ha,"
        " rainfall_mm_year, pesticide_tonnes, avg_temperature_c",
        "FROM vw_harvest_detail",
        "WHERE 1 = 1",
    ]
    if crop != "All":
        filtered_query.append("AND crop_name = :crop_name")
        bind_params["crop_name"] = crop
    if area != "All":
        filtered_query.append("AND area_name = :area_name")
        bind_params["area_name"] = area

    filtered = fetch_all(" ".join(filtered_query), bind_params)

    st.subheader("Yield trend")
    trend = (
        filtered.groupby("YEAR_NUMBER", as_index=False)["YIELD_HG_HA"]
        .mean()
        .sort_values("YEAR_NUMBER")
    )
    st.line_chart(trend.set_index("YEAR_NUMBER"))

    st.subheader("Crop yield rankings")
    rankings = (
        filtered.groupby("CROP_NAME", as_index=False)["YIELD_HG_HA"]
        .mean()
        .sort_values("YIELD_HG_HA", ascending=False)
    )
    st.bar_chart(rankings.set_index("CROP_NAME"))

    st.dataframe(filtered.head(500), use_container_width=True)
except Exception as error:
    st.error("Could not connect to Oracle or load data.")
    st.exception(error)
