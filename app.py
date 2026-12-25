
import streamlit as st
from pathlib import Path

st.set_page_config(
    page_title="Tomato Ads Analytics",
    page_icon="🍅",
    layout="wide"
)

st.title("🍅 Tomato Ads Analytics")
st.subheader("Advertising Campaign Performance & Incrementality Dashboard")

st.caption("Analysis Period: 6 April 2026 – 4 October 2026 | Currency: INR")

st.sidebar.title("Dashboard Navigation")
page = st.sidebar.radio(
    "Select Section",
    [
        "Executive Overview",
        "Campaign Performance",
        "City & Business Insights",
        "Incrementality Analysis"
    ]
)

st.sidebar.markdown("---")
st.sidebar.caption("Data source: Tomato Ads Analytics project datasets")

if page == "Executive Overview":
    st.header("Executive Overview")

    c1, c2, c3, c4 = st.columns(4)
    c1.metric("Total GMV", "₹44,08,75,709")
    c2.metric("Ad Spend", "₹77,74,394")
    c3.metric("Calculated ROAS", "3.79x")
    c4.metric("Boost CTR", "2.2937%")

    c5, c6, c7 = st.columns(3)
    c5.metric("Boost Restaurants", "411")
    c6.metric("Click Conversion", "6.3248%")
    c7.metric("Total Restaurants", "1,080")

    st.markdown("---")
    st.subheader("Business Performance Summary")
    st.write(
        "The analysis evaluates restaurant sales, advertising engagement, "
        "campaign performance, attribution, and incremental impact."
    )

    st.info(
        "Calculated ROAS is 3.79x compared with the sales-reported ROAS of 3.00x. "
        "This difference requires further investigation."
    )

elif page == "Campaign Performance":
    st.header("Campaign Performance")

    c1, c2, c3 = st.columns(3)
    c1.metric("Advertising Spend", "₹77,74,394.02")
    c2.metric("Boost CTR", "2.2937%")
    c3.metric("Click Conversion", "6.3248%")

    st.markdown("---")

    chart_files = [
        ("Weekly Active Campaign Restaurants",
         "report/step_7_2_active_campaigns.png"),
        ("Active vs Inactive GMV",
         "report/step_7_3_active_vs_inactive_gmv.png")
    ]

    for title, filename in chart_files:
        st.subheader(title)
        path = Path(filename)
        if path.exists():
            st.image(str(path), use_container_width=True)
        else:
            st.warning(f"Chart not found: {filename}")

elif page == "City & Business Insights":
    st.header("City & Business Insights")

    c1, c2, c3 = st.columns(3)
    c1.metric("Highest CTR City", "Ahmedabad")
    c2.metric("Highest CTR", "3.328%")
    c3.metric("Highest Conversion Cuisine", "Pizza")

    st.markdown("---")

    chart_files = [
        ("City-wise GMV", "report/step_7_4_city_wise_gmv.png"),
        ("Weekly GMV Trend", "report/step_7_1_weekly_gmv_trend.png")
    ]

    for title, filename in chart_files:
        st.subheader(title)
        path = Path(filename)
        if path.exists():
            st.image(str(path), use_container_width=True)
        else:
            st.warning(f"Chart not found: {filename}")

    st.markdown("---")
    st.subheader("Selected Business Findings")

    st.write("**Total GMV:** ₹44,08,75,709")
    st.write("**Highest-spending restaurant:** Che Street Food Kitchen 93")
    st.write("**Restaurant advertising adoption:** 411 restaurants")
    st.write("**AOV before Boost:** ₹584.62")
    st.write("**AOV after Boost:** ₹573.54")

elif page == "Incrementality Analysis":
    st.header("Incrementality Analysis")

    c1, c2, c3 = st.columns(3)
    c1.metric("Treatment Restaurants", "411")
    c2.metric("Potential Control Restaurants", "669")
    c3.metric("Total Restaurants", "1,080")

    st.markdown("---")
    st.subheader("Pre-Trend Test Results")

    c1, c2, c3 = st.columns(3)
    c1.metric("Interaction Coefficient", "62.0694")
    c2.metric("P-value", "0.1007")
    c3.metric("95% Confidence Interval", "-12.0404 to 136.1792")

    st.info(
        "The pre-trend test does not provide statistically significant evidence "
        "of a differential pre-trend at the 5% level. This does not prove that "
        "the parallel-trends assumption holds."
    )

    st.subheader("Pre and Post Campaign Comparison")
    path = Path("report/step_7_5_pre_post_comparison.png")
    if path.exists():
        st.image(str(path), use_container_width=True)
    else:
        st.warning("Pre/post comparison chart not found.")

    st.markdown("---")
    st.subheader("Interpretation")
    st.write(
        "Restaurants self-selected into campaigns. Therefore, the "
        "Difference-in-Differences findings should be interpreted with caution. "
        "Attributed ROAS is not equivalent to incremental ROAS."
    )

st.markdown("---")
st.caption(
    "Tomato Ads Analytics | SQL • Python • DuckDB • Statistical Analysis"
)
