import pandas as pd
import streamlit as st

from src.dashboard.charts import (
    PLOTLY_CONFIG,
    active_subscribers_chart,
    acquisition_paid_subscribers_chart,
    acquisition_value_index_chart,
    commercial_product_mix_chart,
    enterprise_opportunity_chart,
    mrr_chart,
    payment_failure_reason_chart,
    payment_failure_trend_chart,
    payment_method_health_chart,
    retention_cohort_heatmap,
    retention_horizon_chart,
)
from src.dashboard.components import (
    insight_card,
    kpi_card,
    page_header,
    section_header,
)
from src.dashboard.db import load_mart
from src.dashboard.formatting import (
    format_int,
    format_kes,
    format_pct,
    format_signed_pct,
)
from src.dashboard.styles import apply_global_styles

# ============================================================
# PAGE CONFIG
# ============================================================

st.set_page_config(
    page_title="DAILYPULSE MEDIA | Subscription Intelligence",
    page_icon="◼",
    layout="wide",
    initial_sidebar_state="expanded",
)

apply_global_styles()


# ============================================================
# SIDEBAR
# ============================================================

with st.sidebar:

    st.html(
        """
        <div class="dp-sidebar-brand">
            <div class="dp-sidebar-brand-name">
                DAILYPULSE MEDIA
            </div>

            <div class="dp-sidebar-brand-subtitle">
                SUBSCRIPTION INTELLIGENCE
            </div>
        </div>
        """
    )


page = st.sidebar.radio(
    "Navigation",
    [
        "Overview",
        "Acquisition & Conversion",
        "Subscribers & Retention",
        "Commercial & Enterprise",
        "Payment Health",
    ],
    label_visibility="collapsed",
)


with st.sidebar:

    st.html(
        """
        <div class="dp-sidebar-meta">
            Data through August 2026<br>
            Synthetic portfolio dataset
        </div>
        """
    )


# ============================================================
# OVERVIEW
# ============================================================

if page == "Overview":

    executive = load_mart(
        "mart_executive_monthly"
    )

    executive["month_start"] = pd.to_datetime(
        executive["month_start"]
    )

    executive = (
        executive
        .sort_values("month_start")
        .reset_index(drop=True)
    )

    latest = executive.iloc[-1]
    previous = executive.iloc[-2]


    # ========================================================
    # PAGE HEADER
    # ========================================================

    page_header(
        eyebrow="Executive overview",
        title="Subscription Intelligence",
        subtitle=(
            "A consolidated view of subscriber growth, "
            "recurring economics, retention and payment "
            "performance across the DAILYPULSE MEDIA portfolio."
        ),
    )


    # ========================================================
    # PRIMARY KPI ROW
    # ========================================================

    col1, col2, col3, col4 = st.columns(
        4,
        gap="medium",
    )


    with col1:

        subscriber_growth = float(
            latest["active_subscriber_growth_pct"]
        )

        kpi_card(
            label="Active subscribers",
            value=format_int(
                latest["active_subscribers"]
            ),
            footer=(
                f"{format_signed_pct(subscriber_growth)} "
                "vs prior month"
            ),
            tone=(
                "positive"
                if subscriber_growth >= 0
                else "negative"
            ),
        )


    with col2:

        mrr_growth = float(
            latest["mrr_growth_pct"]
        )

        kpi_card(
            label="Monthly recurring revenue",
            value=format_kes(
                latest["mrr"]
            ),
            footer=(
                f"{format_signed_pct(mrr_growth)} "
                "vs prior month"
            ),
            tone=(
                "positive"
                if mrr_growth >= 0
                else "negative"
            ),
        )


    with col3:

        kpi_card(
            label="ARR run-rate",
            value=format_kes(
                latest["arr_run_rate"]
            ),
            footer="Annualized recurring portfolio value",
            tone="neutral",
        )


    with col4:

        churn_change = (
            float(
                latest["month_end_churn_rate_pct"]
            )
            -
            float(
                previous["month_end_churn_rate_pct"]
            )
        )

        churn_direction = (
            "↓"
            if churn_change < 0
            else "↑"
        )

        churn_tone = (
            "positive"
            if churn_change < 0
            else "negative"
        )

        kpi_card(
            label="Month-end churn",
            value=format_pct(
                latest["month_end_churn_rate_pct"]
            ),
            footer=(
                f"{churn_direction} "
                f"{abs(churn_change):.2f}pp "
                "vs prior month"
            ),
            tone=churn_tone,
        )


    # ========================================================
    # SECONDARY KPI ROW
    # ========================================================

    st.write("")

    col5, col6, col7, col8 = st.columns(
        4,
        gap="medium",
    )


    # --------------------------------------------------------
    # Net subscriber change
    # --------------------------------------------------------

    with col5:

        net_change = int(
            latest["net_active_subscriber_change"]
        )

        kpi_card(
            label="Net subscriber change",
            value=f"{net_change:+,}",
            footer=(
                f"{format_int(latest['added_active_subscribers'])} added · "
                f"{format_int(latest['lost_active_subscribers'])} lost"
            ),
            tone=(
                "positive"
                if net_change >= 0
                else "negative"
            ),
        )


    # --------------------------------------------------------
    # Successful payment value
    # --------------------------------------------------------

    with col6:

        payment_growth = float(
            latest["payment_value_growth_pct"]
        )

        kpi_card(
            label="Successful payment value",
            value=format_kes(
                latest["successful_payment_value"]
            ),
            footer=(
                f"{format_signed_pct(payment_growth)} "
                "vs prior month"
            ),
            tone=(
                "positive"
                if payment_growth >= 0
                else "negative"
            ),
        )


    # --------------------------------------------------------
    # Month-end retention
    # --------------------------------------------------------

    with col7:

        kpi_card(
            label="Month-end retention",
            value=format_pct(
                latest["month_end_retention_rate_pct"]
            ),
            footer=(
                f"{format_int(latest['retained_subscribers'])} "
                "subscribers retained"
            ),
            tone="positive",
        )


    # --------------------------------------------------------
    # Enterprise MRR share
    # --------------------------------------------------------

    with col8:

        kpi_card(
            label="Enterprise MRR share",
            value=format_pct(
                latest["organisation_mrr_share_pct"]
            ),
            footer=(
                f"{format_kes(latest['organisation_mrr'])} "
                "enterprise MRR"
            ),
            tone="neutral",
        )


    # ========================================================
    # EXECUTIVE INSIGHT
    # ========================================================

    insight_card(
        (
            f"Recurring economics strengthened in "
            f"{latest['month_start'].strftime('%B %Y')}: "
            f"MRR grew "
            f"{format_signed_pct(latest['mrr_growth_pct'])} "
            f"while successful payment value moved "
            f"{format_signed_pct(latest['payment_value_growth_pct'])}. "
            "The divergence reinforces the distinction between "
            "underlying recurring value and monthly "
            "cash-collection timing."
        )
    )


    # ========================================================
    # NEXT SECTION PLACEHOLDER
    # ========================================================

    section_header(
    title="Growth & recurring value",
    description=(
        "Subscriber scale and recurring economics across "
        "the reporting period."
    ),
)


    growth_col, revenue_col = st.columns(
        2,
        gap="medium",
    )


    # ========================================================
    # ACTIVE SUBSCRIBER TRAJECTORY
    # ========================================================

    with growth_col:

        with st.container(
            border=True,
            key="overview_subscriber_growth",
        ):

            st.html(
                """
                <div class="dp-chart-title">
                    Active subscribers
                </div>

                <div class="dp-chart-description">
                    Month-end active subscriber base
                </div>
                """
            )

            st.plotly_chart(
                active_subscribers_chart(
                    executive
                ),
                width="stretch",
                theme=None,
                config=PLOTLY_CONFIG,
                key="overview_subscriber_chart",
            )


    # ========================================================
    # RECURRING REVENUE TRAJECTORY
    # ========================================================

    with revenue_col:

        with st.container(
            border=True,
            key="overview_mrr_growth",
        ):

            st.html(
                """
                <div class="dp-chart-title">
                    Monthly recurring revenue
                </div>

                <div class="dp-chart-description">
                    Normalized recurring value of the active portfolio
                </div>
                """
            )

            st.plotly_chart(
                mrr_chart(
                    executive
                ),
                width="stretch",
                theme=None,
                config=PLOTLY_CONFIG,
                key="overview_mrr_chart",
            )

    # ========================================================
    # SUPPORTING EXECUTIVE ANALYSIS
    # ========================================================

    movement_col, mix_col = st.columns(
        2,
        gap="medium",
    )


    # ========================================================
    # SUBSCRIBER MOVEMENT
    # ========================================================

    with movement_col:

        with st.container(
            border=True,
            key="overview_subscriber_movement",
        ):

            net_change = int(
                latest["net_active_subscriber_change"]
            )

            st.html(
                f"""
                <div class="dp-support-title">
                    Subscriber movement
                </div>

                <div class="dp-support-description">
                    How the active subscriber base changed in
                    {latest['month_start'].strftime('%B %Y')}
                </div>

                <div class="dp-mini-grid">

                    <div class="dp-mini-stat">
                        <div class="dp-mini-label">
                            Retained
                        </div>

                        <div class="dp-mini-value">
                            {format_int(latest['retained_subscribers'])}
                        </div>
                    </div>


                    <div class="dp-mini-stat">
                        <div class="dp-mini-label">
                            Added
                        </div>

                        <div class="dp-mini-value dp-mini-positive">
                            +{format_int(latest['added_active_subscribers'])}
                        </div>
                    </div>


                    <div class="dp-mini-stat">
                        <div class="dp-mini-label">
                            Lost
                        </div>

                        <div class="dp-mini-value dp-mini-negative">
                            -{format_int(latest['lost_active_subscribers'])}
                        </div>
                    </div>


                    <div class="dp-mini-stat">
                        <div class="dp-mini-label">
                            Net change
                        </div>

                        <div class="dp-mini-value dp-mini-positive">
                            {net_change:+,}
                        </div>
                    </div>

                </div>
                """
            )


    # ========================================================
    # RECURRING REVENUE MIX
    # ========================================================

    with mix_col:

        with st.container(
            border=True,
            key="overview_revenue_mix",
        ):

            enterprise_share = float(
                latest["organisation_mrr_share_pct"]
            )

            individual_share = float(
                latest["individual_mrr_share_pct"]
            )

            st.html(
                f"""
                <div class="dp-support-title">
                    Recurring revenue mix
                </div>

                <div class="dp-support-description">
                    Share of current MRR by subscriber segment
                </div>


                <div class="dp-mix-bar">

                    <div
                        class="dp-mix-enterprise"
                        style="width: {enterprise_share}%;">
                    </div>

                    <div
                        class="dp-mix-individual"
                        style="width: {individual_share}%;">
                    </div>

                </div>


                <div class="dp-mix-detail">

                    <div class="dp-mix-item">

                        <div class="dp-mix-name">
                            Enterprise
                        </div>

                        <div class="dp-mix-value">
                            {enterprise_share:.2f}%
                        </div>

                        <div class="dp-mix-meta">
                            {format_kes(latest['organisation_mrr'])}
                        </div>

                    </div>


                    <div class="dp-mix-item">

                        <div class="dp-mix-name">
                            Individual
                        </div>

                        <div class="dp-mix-value">
                            {individual_share:.2f}%
                        </div>

                        <div class="dp-mix-meta">
                            {format_kes(latest['individual_mrr'])}
                        </div>

                    </div>

                </div>
                """
            )

# ============================================================
# ACQUISITION & CONVERSION
# ============================================================

if page == "Acquisition & Conversion":

    acquisition = load_mart(
        "mart_acquisition_channel"
    )


    # ========================================================
    # PORTFOLIO TOTALS
    # ========================================================

    first_touch_customers = int(
        acquisition["first_touch_customers"].sum()
    )

    paid_subscribers = int(
        acquisition["paid_subscribers"].sum()
    )

    current_subscribers = int(
        acquisition["current_subscribers"].sum()
    )

    recorded_cost = float(
        acquisition["channel_attributed_cost"].sum()
    )

    observed_payment_value = float(
        acquisition[
            "observed_successful_payment_value"
        ].sum()
    )


    overall_paid_conversion = (
        paid_subscribers
        /
        first_touch_customers
        * 100
    )


    current_share_of_paid = (
        current_subscribers
        /
        paid_subscribers
        * 100
    )


    # ========================================================
    # PAGE HEADER
    # ========================================================

    page_header(
        eyebrow="Acquisition & conversion",
        title="Acquisition Intelligence",
        subtitle=(
            "Understand which acquisition channels generate "
            "subscriber scale, conversion and downstream "
            "commercial value."
        ),
    )


    # ========================================================
    # PRIMARY KPI ROW
    # ========================================================

    acq1, acq2, acq3 = st.columns(
        3,
        gap="medium",
    )


    with acq1:

        kpi_card(
            label="First-touch customers",
            value=format_int(
                first_touch_customers
            ),
            footer="Attributed across 10 acquisition channels",
            tone="neutral",
        )


    with acq2:

        kpi_card(
            label="Paid subscribers",
            value=format_int(
                paid_subscribers
            ),
            footer=(
                f"{overall_paid_conversion:.2f}% "
                "of first-touch customers"
            ),
            tone="positive",
        )


    with acq3:

        kpi_card(
            label="Current subscribers",
            value=format_int(
                current_subscribers
            ),
            footer=(
                f"{current_share_of_paid:.2f}% "
                "of acquired paid subscribers"
            ),
            tone="neutral",
        )


    # ========================================================
    # SECONDARY KPI ROW
    # ========================================================

    st.write("")

    acq4, acq5, acq6 = st.columns(
        3,
        gap="medium",
    )


    with acq4:

        kpi_card(
            label="Paid conversion rate",
            value=format_pct(
                overall_paid_conversion
            ),
            footer="First-touch customer → paid subscriber",
            tone="neutral",
        )


    with acq5:

        kpi_card(
            label="Recorded acquisition cost",
            value=format_kes(
                recorded_cost
            ),
            footer="Recorded touchpoint cost only",
            tone="neutral",
        )


    with acq6:

        kpi_card(
            label="Observed payment value",
            value=format_kes(
                observed_payment_value
            ),
            footer="Historical successful individual payments",
            tone="neutral",
        )


    # ========================================================
    # EXECUTIVE INSIGHT
    # ========================================================

    paid_social = acquisition.loc[
        acquisition["channel"] == "Paid Social"
    ].iloc[0]

    organic_search = acquisition.loc[
        acquisition["channel"] == "Organic Search"
    ].iloc[0]


    insight_card(
        (
            f"Organic Search is the largest acquisition engine, "
            f"contributing "
            f"{organic_search['paid_subscriber_share_pct']:.2f}% "
            f"of paid subscribers. Paid Social is the clearest "
            f"efficiency question: it represents "
            f"{paid_social['recorded_cost_share_pct']:.2f}% "
            f"of recorded acquisition cost but only "
            f"{paid_social['payment_value_share_pct']:.2f}% "
            f"of observed payment value."
        )
    )


    # ========================================================
    # CHANNEL SCALE & CONVERSION
    # ========================================================

    section_header(
        title="Channel scale & conversion",
        description=(
            "Paid subscribers generated by each first-touch "
            "acquisition channel. Labels show paid conversion rate."
        ),
    )


    with st.container(
        border=True,
        key="acquisition_scale",
    ):

        st.plotly_chart(
            acquisition_paid_subscribers_chart(
                acquisition
            ),
            width="stretch",
            theme=None,
            config=PLOTLY_CONFIG,
            key="acquisition_paid_subscribers_chart",
        )


    # ========================================================
    # COMMERCIAL QUALITY
    # ========================================================

    section_header(
        title="Commercial quality",
        description=(
            "Whether each channel contributes more or less "
            "payment value than its share of paid subscribers."
        ),
    )


    with st.container(
        border=True,
        key="acquisition_value_index",
    ):

        st.plotly_chart(
            acquisition_value_index_chart(
                acquisition
            ),
            width="stretch",
            theme=None,
            config=PLOTLY_CONFIG,
            key="acquisition_value_index_chart",
        )


    # ========================================================
    # CHANNEL DETAIL
    # ========================================================

    section_header(
        title="Channel detail",
        description=(
            "Underlying acquisition, subscriber and commercial "
            "metrics by channel."
        ),
    )


    channel_table = acquisition[
        [
            "channel",
            "first_touch_customers",
            "paid_subscribers",
            "paid_conversion_rate_pct",
            "current_subscribers",
            "current_share_of_paid_pct",
            "observed_successful_payment_value",
            "channel_attributed_cost",
            "recorded_cost_per_paid_subscriber",
            "value_over_under_index_pp",
        ]
    ].copy()


    channel_table = channel_table.rename(
        columns={
            "channel": "Channel",
            "first_touch_customers": "First-touch customers",
            "paid_subscribers": "Paid subscribers",
            "paid_conversion_rate_pct": "Paid conversion",
            "current_subscribers": "Current subscribers",
            "current_share_of_paid_pct": "Current share of paid",
            "observed_successful_payment_value": "Payment value",
            "channel_attributed_cost": "Recorded cost",
            "recorded_cost_per_paid_subscriber": "Cost / paid subscriber",
            "value_over_under_index_pp": "Value index",
        }
    )


    st.dataframe(
        channel_table,
        width="stretch",
        hide_index=True,

        column_config={
            "First-touch customers":
                st.column_config.NumberColumn(
                    format="%d",
                ),

            "Paid subscribers":
                st.column_config.NumberColumn(
                    format="%d",
                ),

            "Paid conversion":
                st.column_config.NumberColumn(
                    format="%.2f%%",
                ),

            "Current subscribers":
                st.column_config.NumberColumn(
                    format="%d",
                ),

            "Current share of paid":
                st.column_config.NumberColumn(
                    format="%.2f%%",
                ),

            "Payment value":
                st.column_config.NumberColumn(
                    format="KES %.0f",
                ),

            "Recorded cost":
                st.column_config.NumberColumn(
                    format="KES %.2f",
                ),

            "Cost / paid subscriber":
                st.column_config.NumberColumn(
                    format="KES %.2f",
                ),

            "Value index":
                st.column_config.NumberColumn(
                    format="%.2f pp",
                ),
        },
    )


    st.caption(
        "Recorded acquisition cost represents simulated "
        "touchpoint-level cost and should not be interpreted "
        "as fully loaded CAC."
    )

# ============================================================
# SUBSCRIBERS & RETENTION
# ============================================================

if page == "Subscribers & Retention":

    executive = load_mart(
        "mart_executive_monthly"
    )

    retention = load_mart(
        "mart_retention_cohort"
    )


    executive["month_start"] = pd.to_datetime(
        executive["month_start"]
    )

    retention["cohort_month"] = pd.to_datetime(
        retention["cohort_month"]
    )

    retention["observation_month"] = pd.to_datetime(
        retention["observation_month"]
    )


    executive = (
        executive
        .sort_values("month_start")
        .reset_index(drop=True)
    )

    # ========================================================
    # REPORTING MONTH SELECTOR
    # ========================================================

    reporting_months = (
        executive["month_start"]
        .drop_duplicates()
        .sort_values()
        .tolist()
    )


    # ========================================================
    # COHORT BASE
    # ========================================================

    original_paid_cohort = int(
        retention.loc[
            retention[
                "months_since_acquisition"
            ] == 0,
            "cohort_size",
        ].sum()
    )


    # ========================================================
    # PAGE HEADER
    # ========================================================

    page_header(
        eyebrow="Subscribers & retention",
        title="Subscriber Intelligence",
        subtitle=(
            "Understand how the subscriber base grows, "
            "retains and evolves across customer lifecycles."
        ),
    )
    filter_space, filter_col = st.columns(
        [3, 1],
        gap="medium",
    )


    with filter_col:

        selected_month = st.selectbox(
            "Reporting month",
            options=reporting_months,
            index=len(reporting_months) - 1,
            format_func=lambda value: value.strftime(
                "%B %Y"
            ),
            key="retention_reporting_month",
        )


    selected = executive.loc[
        executive["month_start"] == selected_month
    ].iloc[0]

    # ========================================================
    # KPI STRIP
    # ========================================================

    ret1, ret2, ret3, ret4, ret5 = st.columns(
        5,
        gap="medium",
    )


    with ret1:

        kpi_card(
            label="Active subscribers",
            value=format_int(
                selected["active_subscribers"]
            ),
            footer="Current month-end active base",
            tone="neutral",
        )


    with ret2:

        kpi_card(
            label="Month-end retention",
            value=format_pct(
                selected[
                    "month_end_retention_rate_pct"
                ]
            ),
            footer=(
                f"{format_int(selected['retained_subscribers'])} "
                "retained subscribers"
            ),
            tone="positive",
        )


    with ret3:

        kpi_card(
            label="Month-end churn",
            value=format_pct(
                selected[
                    "month_end_churn_rate_pct"
                ]
            ),
            footer=(
                f"{format_int(selected['lost_active_subscribers'])} "
                "lost subscribers"
            ),
            tone="positive",
        )


    with ret4:

        kpi_card(
            label="Reactivations",
            value=format_int(
                selected["reactivations"]
            ),
            footer="Returned subscribers this month",
            tone="positive",
        )


    with ret5:

        kpi_card(
            label="Paid cohort base",
            value=format_int(
                original_paid_cohort
            ),
            footer="First-time paid subscribers observed",
            tone="neutral",
        )


    # ========================================================
    # RETENTION METHODOLOGY SIGNAL
    # ========================================================

    insight_card(
        (
            "Retention horizons measure the percentage of each "
            "paid cohort active at specific lifecycle checkpoints. "
            "They are month-end active rates rather than strict "
            "survival rates: subscribers may reactivate later, "
            "and newer cohorts are excluded from horizons they "
            "have not yet reached."
        )
    )


    # ========================================================
    # RETENTION HORIZONS
    # ========================================================

    section_header(
        title="Retention horizons",
        description=(
            "Weighted month-end active rate at key subscriber "
            "lifecycle checkpoints."
        ),
    )


    with st.container(
        border=True,
        key="retention_horizon_container",
    ):

        st.plotly_chart(
            retention_horizon_chart(
                retention
            ),
            width="stretch",
            theme=None,
            config=PLOTLY_CONFIG,
            key="retention_horizon_chart",
        )


    st.caption(
        "M0 = acquisition month-end; M1 = one month after "
        "acquisition; M3, M6 and M12 follow the same lifecycle "
        "logic. Eligible subscriber counts decline at later "
        "horizons because newer cohorts have not aged far enough."
    )


    # ========================================================
    # COHORT HEATMAP
    # ========================================================

    section_header(
        title="Cohort retention",
        description=(
            "Month-end active rate by acquisition cohort and "
            "months since first paid subscription."
        ),
    )


    with st.container(
        border=True,
        key="retention_cohort_container",
    ):

        st.plotly_chart(
            retention_cohort_heatmap(
                retention
            ),
            width="stretch",
            theme=None,
            config=PLOTLY_CONFIG,
            key="retention_cohort_heatmap",
        )


    st.caption(
        "Cohort active rates may occasionally increase between "
        "later months because reactivated subscribers can return "
        "to the active base."
    )
# ============================================================
# COMMERCIAL & ENTERPRISE
# ============================================================

if page == "Commercial & Enterprise":

    commercial = load_mart(
        "mart_commercial_portfolio"
    )

    enterprise = load_mart(
        "mart_enterprise_accounts"
    )

    executive = load_mart(
    "mart_executive_monthly"
    )

    executive["month_start"] = pd.to_datetime(
        executive["month_start"]
    )

    executive = (
        executive
        .sort_values("month_start")
        .reset_index(drop=True)
    )


    # ========================================================
    # ENTERPRISE TOTALS
    # ========================================================

    current_enterprise = enterprise[
        enterprise["current_subscriber"] == True
    ].copy()


    current_enterprise_accounts = int(
        current_enterprise.shape[0]
    )

    current_active_seats = int(
        current_enterprise[
            "current_active_seats"
        ].sum()
    )

    enterprise_mrr = float(
        current_enterprise[
            "current_mrr"
        ].sum()
    )

    enterprise_arr = float(
        current_enterprise[
            "current_arr_run_rate"
        ].sum()
    )

    historical_enterprise_value = float(
        enterprise[
            "observed_successful_payment_value"
        ].sum()
    )


    # ========================================================
    # PRODUCT SIGNALS
    # ========================================================

    product_summary = (
        commercial
        .groupby(
            "product_name",
            as_index=False,
        )
        .agg(
            active_subscribers=(
                "active_subscribers",
                "sum",
            ),
            current_mrr=(
                "current_mrr",
                "sum",
            ),
        )
    )

    total_active_subscribers = (
        product_summary[
            "active_subscribers"
        ].sum()
    )

    total_mrr = (
        product_summary[
            "current_mrr"
        ].sum()
    )

    product_summary[
        "subscriber_share_pct"
    ] = (
        product_summary[
            "active_subscribers"
        ]
        /
        total_active_subscribers
        * 100
    )

    product_summary[
        "mrr_share_pct"
    ] = (
        product_summary[
            "current_mrr"
        ]
        /
        total_mrr
        * 100
    )


    corporate_epaper = product_summary.loc[
        product_summary[
            "product_name"
        ] == "Corporate ePaper"
    ].iloc[0]


    # ========================================================
    # PAGE HEADER
    # ========================================================

    page_header(
        eyebrow="Commercial & enterprise",
        title="Commercial Intelligence",
        subtitle=(
            "Understand where recurring value is concentrated, "
            "how products monetize and where enterprise "
            "expansion opportunities exist."
        ),
    )
    
    # ========================================================
    # REPORTING MONTH
    # ========================================================

    reporting_months = (
        executive["month_start"]
        .drop_duplicates()
        .sort_values()
        .tolist()
    )


    filter_space, filter_col = st.columns(
        [3, 1],
        gap="medium",
    )


    with filter_col:

        selected_month = st.selectbox(
            "Reporting month",
            options=reporting_months,
            index=len(reporting_months) - 1,
            format_func=lambda value: value.strftime(
                "%B %Y"
            ),
            key="commercial_reporting_month",
        )


    selected_month_data = executive.loc[
        executive["month_start"] == selected_month
    ].iloc[0]

    # ========================================================
    # KPI STRIP
    # ========================================================

    com1, com2, com3, com4, com5 = st.columns(
        5,
        gap="medium",
    )


    with com1:

        kpi_card(
            label="Enterprise accounts",
            value=format_int(
                current_enterprise_accounts
            ),
            footer="Currently subscribing organisations",
            tone="neutral",
        )


    with com2:

        kpi_card(
            label="Active enterprise seats",
            value=format_int(
                current_active_seats
            ),
            footer="Seats across active enterprise accounts",
            tone="neutral",
        )


    with com3:

        kpi_card(
            label="Enterprise MRR",
            value=format_kes(
                selected_month_data[
                    "organisation_mrr"
                ]
            ),
            footer=(
                "Recurring value · "
                f"{selected_month.strftime('%b %Y')}"
            ),
            tone="positive",
        )


    with com4:

        selected_enterprise_arr = (
            float(
                selected_month_data[
                    "organisation_mrr"
                ]
            )
            * 12
        )

        kpi_card(
            label="Enterprise ARR",
            value=format_kes(
                selected_enterprise_arr
            ),
            footer=(
                "Annualized run-rate · "
                f"{selected_month.strftime('%b %Y')}"
            ),
            tone="neutral",
        )


    with com5:

        kpi_card(
            label="Historical payment value",
            value=format_kes(
                historical_enterprise_value
            ),
            footer="Successful enterprise payments observed",
            tone="neutral",
        )


    # ========================================================
    # EXECUTIVE SIGNAL
    # ========================================================

    insight_card(
        (
            f"Corporate ePaper represents only "
            f"{corporate_epaper['subscriber_share_pct']:.2f}% "
            f"of active subscribers but contributes "
            f"{corporate_epaper['mrr_share_pct']:.2f}% "
            f"of current MRR. Enterprise economics therefore "
            f"dominate recurring value despite representing "
            f"a relatively small share of subscriber entities."
        )
    )


    # ========================================================
    # PRODUCT ECONOMICS
    # ========================================================

    section_header(
        title="Product economics",
        description=(
            "Compare each product's share of active subscribers "
            "with its contribution to recurring revenue."
        ),
    )


    with st.container(
        border=True,
        key="commercial_product_economics",
    ):

        st.plotly_chart(
            commercial_product_mix_chart(
                commercial
            ),
            width="stretch",
            theme=None,
            config=PLOTLY_CONFIG,
            key="commercial_product_mix_chart",
        )


    # ========================================================
    # ENTERPRISE OPPORTUNITY
    # ========================================================

    section_header(
        title="Enterprise opportunity",
        description=(
            "Current organisation portfolio segmented by "
            "recommended commercial action."
        ),
    )


    with st.container(
        border=True,
        key="enterprise_opportunity",
    ):

        st.plotly_chart(
            enterprise_opportunity_chart(
                enterprise
            ),
            width="stretch",
            theme=None,
            config=PLOTLY_CONFIG,
            key="enterprise_opportunity_chart",
        )


    # ========================================================
    # TOP ENTERPRISE ACCOUNTS
    # ========================================================

    section_header(
        title="Top enterprise accounts",
        description=(
            "Highest-value current accounts ranked by "
            "monthly recurring revenue."
        ),
    )


    top_enterprise = (
        current_enterprise
        .sort_values(
            "current_mrr",
            ascending=False,
        )
        .head(15)
        [
            [
                "current_mrr_rank",
                "organisation_name",
                "organisation_type",
                "industry",
                "organisation_size",
                "current_active_seats",
                "current_seat_penetration_pct",
                "current_mrr",
                "current_mrr_share_pct",
                "enterprise_opportunity_type",
            ]
        ]
        .copy()
    )


    top_enterprise = top_enterprise.rename(
        columns={
            "current_mrr_rank": "Rank",
            "organisation_name": "Organisation",
            "organisation_type": "Type",
            "industry": "Industry",
            "organisation_size": "Organisation size",
            "current_active_seats": "Active seats",
            "current_seat_penetration_pct": "Seat penetration",
            "current_mrr": "MRR",
            "current_mrr_share_pct": "MRR share",
            "enterprise_opportunity_type": "Opportunity",
        }
    )
    top_enterprise["MRR"] = (
    top_enterprise["MRR"]
    .apply(
        lambda value: f"KES {value:,.0f}"
    )
)


    st.dataframe(
        top_enterprise,
        width="stretch",
        hide_index=True,

        column_config={
            "Rank":
                st.column_config.NumberColumn(
                    format="%d",
                ),

            "Organisation size":
                st.column_config.NumberColumn(
                    format="%d",
                ),

            "Active seats":
                st.column_config.NumberColumn(
                    format="%d",
                ),

            "Seat penetration":
                st.column_config.NumberColumn(
                    format="%.2f%%",
                ),


            "MRR share":
                st.column_config.NumberColumn(
                    format="%.2f%%",
                ),
        },
    )

# ============================================================
# PAYMENT HEALTH
# ============================================================

if page == "Payment Health":

    payments = load_mart(
        "mart_payment_health"
    )


    # ========================================================
    # DATE PREPARATION
    # ========================================================

    payments[
        "payment_attempted_at"
    ] = pd.to_datetime(
        payments[
            "payment_attempted_at"
        ]
    )

    payments[
        "payment_month"
    ] = pd.to_datetime(
        payments[
            "payment_month"
        ]
    )


    # ========================================================
    # BOOLEAN / FLAG CLEANUP
    # ========================================================

    payments[
        "successful_payment_flag"
    ] = (
        payments[
            "successful_payment_flag"
        ]
        .fillna(0)
        .astype(int)
    )

    payments[
        "failed_payment_flag"
    ] = (
        payments[
            "failed_payment_flag"
        ]
        .fillna(0)
        .astype(int)
    )

    payments[
        "started_past_due_episode"
    ] = (
        payments[
            "started_past_due_episode"
        ]
        .fillna(False)
        .astype(bool)
    )

    payments[
        "past_due_recovered"
    ] = (
        payments[
            "past_due_recovered"
        ]
        .fillna(False)
        .astype(bool)
    )


    # ========================================================
    # PAGE HEADER
    # ========================================================

    page_header(
        eyebrow="Payment health",
        title="Payment Intelligence",
        subtitle=(
            "Monitor payment reliability, failure patterns "
            "and recovery performance across the "
            "subscription portfolio."
        ),
    )


    # ========================================================
    # REPORTING MONTH
    # ========================================================

    reporting_months = (
        payments["payment_month"]
        .drop_duplicates()
        .sort_values()
        .tolist()
    )


    filter_space, filter_col = st.columns(
        [3, 1],
        gap="medium",
    )


    with filter_col:

        selected_month = st.selectbox(
            "Reporting month",
            options=reporting_months,
            index=len(reporting_months) - 1,
            format_func=lambda value: value.strftime(
                "%B %Y"
            ),
            key="payment_reporting_month",
        )


    selected_payments = payments.loc[
        payments[
            "payment_month"
        ] == selected_month
    ].copy()


    # ========================================================
    # MONTHLY KPI CALCULATIONS
    # ========================================================

    payment_attempts = int(
        selected_payments.shape[0]
    )

    successful_payments = int(
        selected_payments[
            "successful_payment_flag"
        ].sum()
    )

    failed_payments = int(
        selected_payments[
            "failed_payment_flag"
        ].sum()
    )


    payment_failure_rate = (
        failed_payments
        /
        payment_attempts
        * 100
        if payment_attempts
        else 0
    )


    successful_payment_value = float(
        selected_payments[
            "successful_payment_value"
        ].sum()
    )


    failed_attempt_value = float(
        selected_payments[
            "failed_attempt_value"
        ].sum()
    )


    affected_subscriptions = int(
        selected_payments.loc[
            selected_payments[
                "failed_payment_flag"
            ] == 1,
            "subscription_id",
        ]
        .nunique()
    )


    # ========================================================
    # PAST-DUE RECOVERY
    # ========================================================

    selected_past_due = selected_payments.loc[
        selected_payments[
            "started_past_due_episode"
        ]
    ].copy()


    past_due_episodes = int(
        selected_past_due.shape[0]
    )


    recovered_episodes = int(
        selected_past_due[
            "past_due_recovered"
        ].sum()
    )


    recovery_rate = (
        recovered_episodes
        /
        past_due_episodes
        * 100
        if past_due_episodes
        else 0
    )


    resolved_past_due = selected_past_due.loc[
        selected_past_due[
            "past_due_recovered"
        ]
    ]


    median_recovery_days = (
        float(
            resolved_past_due[
                "days_to_past_due_resolution"
            ].median()
        )
        if not resolved_past_due.empty
        else 0
    )


    # ========================================================
    # FAILURE REASON SIGNAL
    # ========================================================

    selected_failed = selected_payments.loc[
        selected_payments[
            "failed_payment_flag"
        ] == 1
    ].copy()


    if not selected_failed.empty:

        top_failure_reason = (
            selected_failed[
                "failure_reason"
            ]
            .value_counts()
            .index[0]
        )

        top_failure_count = int(
            selected_failed[
                "failure_reason"
            ]
            .value_counts()
            .iloc[0]
        )

        top_failure_share = (
            top_failure_count
            /
            failed_payments
            * 100
        )

    else:

        top_failure_reason = "No failures"
        top_failure_count = 0
        top_failure_share = 0


    # ========================================================
    # KPI STRIP
    # ========================================================

    pay1, pay2, pay3, pay4, pay5 = st.columns(
        5,
        gap="medium",
    )


    with pay1:

        kpi_card(
            label="Payment attempts",
            value=format_int(
                payment_attempts
            ),
            footer=(
                f"Recorded in "
                f"{selected_month.strftime('%b %Y')}"
            ),
            tone="neutral",
        )


    with pay2:

        kpi_card(
            label="Successful payments",
            value=format_int(
                successful_payments
            ),
            footer=(
                f"{(
                    successful_payments
                    / payment_attempts
                    * 100
                    if payment_attempts
                    else 0
                ):.2f}% success rate"
            ),
            tone="positive",
        )


    with pay3:

        kpi_card(
            label="Failed payments",
            value=format_int(
                failed_payments
            ),
            footer=(
                f"{format_int(affected_subscriptions)} "
                "subscriptions affected"
            ),
            tone=(
                "negative"
                if failed_payments > 0
                else "positive"
            ),
        )


    with pay4:

        kpi_card(
            label="Failure rate",
            value=format_pct(
                payment_failure_rate
            ),
            footer=(
                f"{selected_month.strftime('%B %Y')}"
            ),
            tone=(
                "negative"
                if payment_failure_rate >= 4
                else "neutral"
            ),
        )


    with pay5:

        kpi_card(
            label="Successful payment value",
            value=format_kes(
                successful_payment_value
            ),
            footer="Successfully collected value",
            tone="neutral",
        )


    # ========================================================
    # EXECUTIVE SIGNAL
    # ========================================================

    insight_card(
        (
            f"In {selected_month.strftime('%B %Y')}, "
            f"{failed_payments:,} of "
            f"{payment_attempts:,} payment attempts failed "
            f"({payment_failure_rate:.2f}%). "
            f"The leading failure reason was "
            f"{top_failure_reason.replace('_', ' ')}, "
            f"representing {top_failure_share:.2f}% "
            f"of failed attempts."
        )
    )


    # ========================================================
    # MONTHLY PAYMENT HEALTH
    # ========================================================

    section_header(
        title="Payment reliability",
        description=(
            "Monthly payment failure rate across the full "
            "reporting period. The selected month is highlighted."
        ),
    )


    with st.container(
        border=True,
        key="payment_failure_trend_container",
    ):

        st.plotly_chart(
            payment_failure_trend_chart(
                payments,
                selected_month,
            ),
            width="stretch",
            theme=None,
            config=PLOTLY_CONFIG,
            key="payment_failure_trend_chart",
        )


    # ========================================================
    # PAYMENT METHOD + FAILURE REASONS
    # ========================================================

    method_col, reason_col = st.columns(
        2,
        gap="medium",
    )


    with method_col:

        section_header(
            title="Payment methods",
            description=(
                "Failure rate by payment method for the "
                "selected reporting month."
            ),
        )

        with st.container(
            border=True,
            key="payment_method_container",
        ):

            st.plotly_chart(
                payment_method_health_chart(
                    selected_payments
                ),
                width="stretch",
                theme=None,
                config=PLOTLY_CONFIG,
                key="payment_method_health_chart",
            )


    with reason_col:

        section_header(
            title="Failure reasons",
            description=(
                "Primary reasons payment attempts failed "
                "during the selected month."
            ),
        )

        with st.container(
            border=True,
            key="payment_failure_reason_container",
        ):

            st.plotly_chart(
                payment_failure_reason_chart(
                    selected_payments
                ),
                width="stretch",
                theme=None,
                config=PLOTLY_CONFIG,
                key="payment_failure_reason_chart",
            )


    # ========================================================
    # FRICTION + RECOVERY
    # ========================================================

    section_header(
        title="Payment recovery",
        description=(
            "How payment friction translated into past-due "
            "episodes and subsequent recovery."
        ),
    )


    friction_col, recovery_col = st.columns(
        2,
        gap="medium",
    )


    with friction_col:

        with st.container(
            border=True,
            key="payment_friction_summary",
        ):

            st.html(
                f"""
                <div class="dp-support-title">
                    Payment friction
                </div>

                <div class="dp-support-description">
                    Failed-payment exposure in
                    {selected_month.strftime('%B %Y')}
                </div>

                <div class="dp-mini-grid">

                    <div class="dp-mini-stat">
                        <div class="dp-mini-label">
                            Failures
                        </div>

                        <div class="dp-mini-value dp-mini-negative">
                            {failed_payments:,}
                        </div>
                    </div>

                    <div class="dp-mini-stat">
                        <div class="dp-mini-label">
                            Affected subs
                        </div>

                        <div class="dp-mini-value">
                            {affected_subscriptions:,}
                        </div>
                    </div>

                    <div class="dp-mini-stat">
                        <div class="dp-mini-label">
                            Failed value
                        </div>

                        <div class="dp-mini-value">
                            {format_kes(failed_attempt_value)}
                        </div>
                    </div>

                    <div class="dp-mini-stat">
                        <div class="dp-mini-label">
                            Top reason
                        </div>

                        <div
                            class="dp-mini-value"
                            style="font-size: 0.95rem;"
                        >
                            {
                                top_failure_reason
                                .replace("_", " ")
                                .title()
                            }
                        </div>
                    </div>

                </div>
                """
            )


    with recovery_col:

        with st.container(
            border=True,
            key="payment_recovery_summary",
        ):

            st.html(
                f"""
                <div class="dp-support-title">
                    Past-due recovery
                </div>

                <div class="dp-support-description">
                    Recovery of past-due episodes initiated in
                    {selected_month.strftime('%B %Y')}
                </div>

                <div class="dp-mini-grid">

                    <div class="dp-mini-stat">
                        <div class="dp-mini-label">
                            Episodes
                        </div>

                        <div class="dp-mini-value">
                            {past_due_episodes:,}
                        </div>
                    </div>

                    <div class="dp-mini-stat">
                        <div class="dp-mini-label">
                            Recovered
                        </div>

                        <div class="dp-mini-value dp-mini-positive">
                            {recovered_episodes:,}
                        </div>
                    </div>

                    <div class="dp-mini-stat">
                        <div class="dp-mini-label">
                            Recovery rate
                        </div>

                        <div class="dp-mini-value dp-mini-positive">
                            {recovery_rate:.2f}%
                        </div>
                    </div>

                    <div class="dp-mini-stat">
                        <div class="dp-mini-label">
                            Median recovery
                        </div>

                        <div class="dp-mini-value">
                            {median_recovery_days:.2f}d
                        </div>
                    </div>

                </div>
                """
            )    
# ============================================================
# PLACEHOLDER PAGES
# ============================================================

if page not in {
    "Overview",
    "Acquisition & Conversion",
    "Subscribers & Retention",
    "Commercial & Enterprise",
    "Payment Health",
}:

    page_header(
        eyebrow="DAILYPULSE",
        title=page,
        subtitle=(
            "This module will be built after the Executive "
            "Overview visual system is finalized."
        ),
    )