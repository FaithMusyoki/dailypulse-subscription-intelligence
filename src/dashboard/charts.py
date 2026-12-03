import plotly.graph_objects as go

from src.dashboard.formatting import (
    format_int,
    format_kes,
)


PLOTLY_CONFIG = {
    "displayModeBar": False,
    "responsive": True,
    "scrollZoom": False,
}


# ============================================================
# SHARED CHART SYSTEM
# ============================================================

def _base_layout(
    fig: go.Figure,
) -> go.Figure:
    """
    Shared DAILYPULSE MEDIA chart treatment.
    """

    fig.update_layout(
        height=285,

        margin=dict(
            l=74,
            r=26,
            t=10,
            b=46,
        ),

        paper_bgcolor="rgba(0,0,0,0)",
        plot_bgcolor="rgba(0,0,0,0)",

        showlegend=False,
        hovermode="x unified",

        font=dict(
            family="Inter, sans-serif",
            size=12,
            color="#667085",
        ),

        hoverlabel=dict(
            bgcolor="#FFFFFF",
            bordercolor="#E4E7EC",

            font=dict(
                family="Inter, sans-serif",
                size=12,
                color="#101828",
            ),
        ),
    )

    # --------------------------------------------------------
    # Shared reporting landmarks
    # --------------------------------------------------------

    fig.update_xaxes(
        showgrid=False,
        showline=False,
        ticks="",

        tickvals=[
            "2025-03-01",
            "2025-06-01",
            "2025-09-01",
            "2025-12-01",
            "2026-03-01",
            "2026-06-01",
            "2026-08-01",
        ],

        ticktext=[
            "Mar<br>2025",
            "Jun<br>2025",
            "Sep<br>2025",
            "Dec<br>2025",
            "Mar<br>2026",
            "Jun<br>2026",
            "Aug<br>2026",
        ],

        tickangle=0,

        tickfont=dict(
            size=10,
            color="#667085",
        ),

        automargin=True,
        fixedrange=True,
    )

    return fig


# ============================================================
# ACTIVE SUBSCRIBERS
# ============================================================

def active_subscribers_chart(executive):
    """
    Month-end active subscriber trajectory.
    """

    data = (
        executive
        .sort_values("month_start")
        .copy()
    )

    latest = data.iloc[-1]

    fig = go.Figure()

    # --------------------------------------------------------
    # Main trajectory
    # --------------------------------------------------------

    fig.add_trace(
        go.Scatter(
            x=data["month_start"],
            y=data["active_subscribers"],

            mode="lines",

            line=dict(
                color="#172033",
                width=2.5,
            ),

            fill="tozeroy",

            fillcolor="rgba(23, 32, 51, 0.020)",

            hovertemplate=(
                "<b>%{x|%B %Y}</b><br>"
                "Active subscribers: %{y:,.0f}"
                "<extra></extra>"
            ),
        )
    )

    # --------------------------------------------------------
    # Latest point
    # --------------------------------------------------------

    fig.add_trace(
        go.Scatter(
            x=[
                latest["month_start"]
            ],

            y=[
                latest["active_subscribers"]
            ],

            mode="markers",

            marker=dict(
                size=7,
                color="#172033",

                line=dict(
                    color="#FFFFFF",
                    width=2,
                ),
            ),

            hoverinfo="skip",
        )
    )

    # --------------------------------------------------------
    # Endpoint label
    # --------------------------------------------------------

    fig.add_annotation(
        x=latest["month_start"],
        y=latest["active_subscribers"],

        text=(
            f"<b>"
            f"{format_int(latest['active_subscribers'])}"
            f"</b>"
        ),

        showarrow=False,

        xanchor="right",
        yanchor="bottom",

        xshift=-4,
        yshift=14,

        bgcolor="rgba(255,255,255,0.82)",

        borderwidth=0,
        borderpad=2,

        font=dict(
            family="Inter, sans-serif",
            size=11,
            color="#101828",
        ),
    )

    # --------------------------------------------------------
    # Y axis
    # --------------------------------------------------------

    fig.update_yaxes(
        range=[
            0,
            2000,
        ],

        tickvals=[
            0,
            500,
            1000,
            1500,
            2000,
        ],

        ticktext=[
            "0",
            "500",
            "1,000",
            "1,500",
            "2,000",
        ],

        showgrid=True,

        gridcolor="#EDF0F3",
        gridwidth=1,

        zeroline=False,
        showline=False,

        ticks="",

        tickfont=dict(
            size=10,
            color="#667085",
        ),

        automargin=True,
        fixedrange=True,
    )

    return _base_layout(fig)


# ============================================================
# MONTHLY RECURRING REVENUE
# ============================================================

def mrr_chart(executive):
    """
    Month-end normalized recurring revenue trajectory.
    """

    data = (
        executive
        .sort_values("month_start")
        .copy()
    )

    latest = data.iloc[-1]

    fig = go.Figure()

    # --------------------------------------------------------
    # Main trajectory
    # --------------------------------------------------------

    fig.add_trace(
        go.Scatter(
            x=data["month_start"],
            y=data["mrr"],

            mode="lines",

            line=dict(
                color="#2563EB",
                width=2.5,
            ),

            fill="tozeroy",

            fillcolor="rgba(37, 99, 235, 0.030)",

            hovertemplate=(
                "<b>%{x|%B %Y}</b><br>"
                "MRR: KES %{y:,.0f}"
                "<extra></extra>"
            ),
        )
    )

    # --------------------------------------------------------
    # Latest point
    # --------------------------------------------------------

    fig.add_trace(
        go.Scatter(
            x=[
                latest["month_start"]
            ],

            y=[
                latest["mrr"]
            ],

            mode="markers",

            marker=dict(
                size=7,
                color="#2563EB",

                line=dict(
                    color="#FFFFFF",
                    width=2,
                ),
            ),

            hoverinfo="skip",
        )
    )

    # --------------------------------------------------------
    # Endpoint label
    # --------------------------------------------------------

    fig.add_annotation(
        x=latest["month_start"],
        y=latest["mrr"],

        text=(
            f"<b>"
            f"{format_kes(latest['mrr'])}"
            f"</b>"
        ),

        showarrow=False,

        xanchor="right",
        yanchor="bottom",

        xshift=-4,
        yshift=14,

        bgcolor="rgba(255,255,255,0.82)",

        borderwidth=0,
        borderpad=2,

        font=dict(
            family="Inter, sans-serif",
            size=11,
            color="#2563EB",
        ),
    )

    # --------------------------------------------------------
    # Y axis
    # --------------------------------------------------------

    fig.update_yaxes(
        range=[
            0,
            10_500_000,
        ],

        tickvals=[
            0,
            2_000_000,
            4_000_000,
            6_000_000,
            8_000_000,
            10_000_000,
        ],

        ticktext=[
            "KES 0",
            "KES 2M",
            "KES 4M",
            "KES 6M",
            "KES 8M",
            "KES 10M",
        ],

        showgrid=True,

        gridcolor="#EDF0F3",
        gridwidth=1,

        zeroline=False,
        showline=False,

        ticks="",

        tickfont=dict(
            size=10,
            color="#667085",
        ),

        automargin=True,
        fixedrange=True,
    )

    return _base_layout(fig)

# ============================================================
# ACQUISITION — PAID SUBSCRIBERS BY CHANNEL
# ============================================================

def acquisition_paid_subscribers_chart(acquisition):
    """
    Paid subscriber scale by acquisition channel.
    Conversion rate appears as an annotation on each bar.
    """

    data = (
        acquisition
        .sort_values(
            "paid_subscribers",
            ascending=True,
        )
        .copy()
    )

    fig = go.Figure()

    fig.add_trace(
        go.Bar(
            x=data["paid_subscribers"],
            y=data["channel"],

            orientation="h",

            marker=dict(
                color="#2563EB",
            ),

            customdata=data[
                [
                    "paid_conversion_rate_pct",
                    "current_subscribers",
                ]
            ],

            hovertemplate=(
                "<b>%{y}</b><br>"
                "Paid subscribers: %{x:,.0f}<br>"
                "Paid conversion: %{customdata[0]:.2f}%<br>"
                "Current subscribers: %{customdata[1]:,.0f}"
                "<extra></extra>"
            ),
        )
    )


    # Conversion-rate labels
    for _, row in data.iterrows():

        fig.add_annotation(
            x=row["paid_subscribers"],
            y=row["channel"],

            text=(
                f"{row['paid_conversion_rate_pct']:.1f}%"
            ),

            showarrow=False,

            xanchor="left",

            xshift=8,

            font=dict(
                family="Inter, sans-serif",
                size=10,
                color="#667085",
            ),
        )


    fig.update_layout(
        height=430,

        margin=dict(
            l=140,
            r=60,
            t=10,
            b=40,
        ),

        paper_bgcolor="rgba(0,0,0,0)",
        plot_bgcolor="rgba(0,0,0,0)",

        showlegend=False,

        font=dict(
            family="Inter, sans-serif",
            color="#667085",
        ),
    )


    fig.update_xaxes(
        range=[
            0,
            data["paid_subscribers"].max() * 1.20,
        ],

        showgrid=True,
        gridcolor="#EDF0F3",

        zeroline=False,
        showline=False,

        ticks="",

        tickfont=dict(
            size=10,
            color="#667085",
        ),

        fixedrange=True,
    )


    fig.update_yaxes(
        showgrid=False,
        showline=False,

        ticks="",

        tickfont=dict(
            size=10,
            color="#344054",
        ),

        fixedrange=True,
    )


    return fig


# ============================================================
# ACQUISITION — VALUE OVER / UNDER INDEX
# ============================================================

def acquisition_value_index_chart(acquisition):
    """
    Compare payment-value contribution against
    paid-subscriber contribution.

    Positive:
        channel contributes more payment value than
        subscriber share.

    Negative:
        channel contributes less payment value than
        subscriber share.
    """

    data = (
        acquisition
        .sort_values(
            "value_over_under_index_pp",
            ascending=True,
        )
        .copy()
    )

    bar_colors = [
        "#B42318"
        if value < 0
        else "#067647"
        for value in data["value_over_under_index_pp"]
    ]


    fig = go.Figure()

    fig.add_trace(
        go.Bar(
            x=data["value_over_under_index_pp"],
            y=data["channel"],

            orientation="h",

            marker=dict(
                color=bar_colors,
            ),

            customdata=data[
                [
                    "paid_subscriber_share_pct",
                    "payment_value_share_pct",
                ]
            ],

            hovertemplate=(
                "<b>%{y}</b><br>"
                "Subscriber share: %{customdata[0]:.2f}%<br>"
                "Payment value share: %{customdata[1]:.2f}%<br>"
                "Value index: %{x:+.2f}pp"
                "<extra></extra>"
            ),
        )
    )


    fig.add_vline(
        x=0,

        line_width=1,
        line_color="#98A2B3",
    )


    fig.update_layout(
        height=430,

        margin=dict(
            l=140,
            r=30,
            t=10,
            b=40,
        ),

        paper_bgcolor="rgba(0,0,0,0)",
        plot_bgcolor="rgba(0,0,0,0)",

        showlegend=False,

        font=dict(
            family="Inter, sans-serif",
            color="#667085",
        ),
    )


    fig.update_xaxes(
        showgrid=True,
        gridcolor="#EDF0F3",

        zeroline=False,
        showline=False,

        ticksuffix="pp",

        ticks="",

        tickfont=dict(
            size=10,
            color="#667085",
        ),

        fixedrange=True,
    )


    fig.update_yaxes(
        showgrid=False,
        showline=False,

        ticks="",

        tickfont=dict(
            size=10,
            color="#344054",
        ),

        fixedrange=True,
    )


    return fig
# ============================================================
# RETENTION — HORIZON CURVE
# ============================================================

def retention_horizon_chart(retention):
    """
    Weighted month-end active rate at key lifecycle horizons.
    """

    horizons = [
        0,
        1,
        3,
        6,
        12,
    ]

    data = (
        retention[
            retention["months_since_acquisition"].isin(
                horizons
            )
        ]
        .groupby(
            "months_since_acquisition",
            as_index=False,
        )
        .agg(
            eligible_subscribers=(
                "cohort_size",
                "sum",
            ),
            active_subscribers=(
                "active_subscribers",
                "sum",
            ),
        )
    )

    data["active_rate_pct"] = (
        data["active_subscribers"]
        /
        data["eligible_subscribers"]
        * 100
    )

    data["horizon"] = (
        "M"
        +
        data["months_since_acquisition"]
        .astype(str)
    )

    fig = go.Figure()

    fig.add_trace(
        go.Scatter(
            x=data["horizon"],
            y=data["active_rate_pct"],

            mode="lines+markers",

            line=dict(
                color="#2563EB",
                width=2.5,
            ),

            marker=dict(
                size=8,
                color="#2563EB",

                line=dict(
                    color="#FFFFFF",
                    width=2,
                ),
            ),

            customdata=data[
                [
                    "eligible_subscribers",
                    "active_subscribers",
                ]
            ],

            hovertemplate=(
                "<b>%{x}</b><br>"
                "Active rate: %{y:.2f}%<br>"
                "Eligible subscribers: "
                "%{customdata[0]:,.0f}<br>"
                "Active subscribers: "
                "%{customdata[1]:,.0f}"
                "<extra></extra>"
            ),
        )
    )

    for _, row in data.iterrows():

        fig.add_annotation(
            x=row["horizon"],
            y=row["active_rate_pct"],

            text=(
                f"<b>"
                f"{row['active_rate_pct']:.1f}%"
                f"</b>"
            ),

            showarrow=False,

            yshift=16,

            font=dict(
                family="Inter, sans-serif",
                size=11,
                color="#101828",
            ),
        )

    fig.update_layout(
        height=330,

        margin=dict(
            l=60,
            r=30,
            t=30,
            b=40,
        ),

        paper_bgcolor="rgba(0,0,0,0)",
        plot_bgcolor="rgba(0,0,0,0)",

        showlegend=False,

        font=dict(
            family="Inter, sans-serif",
            color="#667085",
        ),
    )

    fig.update_xaxes(
        showgrid=False,
        showline=False,

        ticks="",

        tickfont=dict(
            size=11,
            color="#667085",
        ),

        fixedrange=True,
    )

    fig.update_yaxes(
        range=[
            0,
            100,
        ],

        tickvals=[
            0,
            25,
            50,
            75,
            100,
        ],

        ticktext=[
            "0%",
            "25%",
            "50%",
            "75%",
            "100%",
        ],

        showgrid=True,
        gridcolor="#EDF0F3",

        zeroline=False,
        showline=False,

        ticks="",

        tickfont=dict(
            size=10,
            color="#667085",
        ),

        fixedrange=True,
    )

    return fig


# ============================================================
# RETENTION — COHORT HEATMAP
# ============================================================

def retention_cohort_heatmap(retention):
    """
    Weighted cohort month-end active rate through M12.
    """

    data = retention[
        retention["months_since_acquisition"].between(
            0,
            12,
        )
    ].copy()

    data = (
        data
        .groupby(
            [
                "cohort_month",
                "months_since_acquisition",
            ],
            as_index=False,
        )
        .agg(
            cohort_size=(
                "cohort_size",
                "sum",
            ),
            active_subscribers=(
                "active_subscribers",
                "sum",
            ),
        )
    )

    data["active_rate_pct"] = (
        data["active_subscribers"]
        /
        data["cohort_size"]
        * 100
    )

    pivot = data.pivot(
        index="cohort_month",
        columns="months_since_acquisition",
        values="active_rate_pct",
    )

    pivot = pivot.sort_index()

    x_labels = [
        f"M{month}"
        for month in pivot.columns
    ]

    y_labels = [
        month.strftime("%b %Y")
        for month in pivot.index
    ]

    fig = go.Figure(
        data=go.Heatmap(
            z=pivot.values,

            x=x_labels,
            y=y_labels,

            zmin=0,
            zmax=100,

            colorscale=[
                [0.00, "#F8FAFC"],
                [0.25, "#DBEAFE"],
                [0.50, "#93C5FD"],
                [0.75, "#3B82F6"],
                [1.00, "#1D4ED8"],
            ],

            xgap=2,
            ygap=2,

            colorbar=dict(
                title="Active rate",
                ticksuffix="%",
                thickness=12,
                len=0.75,
            ),

            hovertemplate=(
                "<b>%{y} cohort</b><br>"
                "%{x}<br>"
                "Active rate: %{z:.2f}%"
                "<extra></extra>"
            ),
        )
    )

    fig.update_layout(
        height=560,

        margin=dict(
            l=90,
            r=80,
            t=20,
            b=40,
        ),

        paper_bgcolor="rgba(0,0,0,0)",
        plot_bgcolor="rgba(0,0,0,0)",

        font=dict(
            family="Inter, sans-serif",
            color="#667085",
        ),
    )

    fig.update_xaxes(
        side="top",

        showgrid=False,
        ticks="",

        tickfont=dict(
            size=10,
            color="#667085",
        ),

        fixedrange=True,
    )

    fig.update_yaxes(
        autorange="reversed",

        showgrid=False,
        ticks="",

        tickfont=dict(
            size=10,
            color="#667085",
        ),

        fixedrange=True,
    )

    return fig   

# ============================================================
# COMMERCIAL — PRODUCT ECONOMICS
# ============================================================

def commercial_product_mix_chart(commercial):
    """
    Compare active subscriber share with MRR share by product.
    """

    data = (
        commercial
        .groupby(
            [
                "product_name",
                "product_family",
            ],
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

    total_subscribers = data[
        "active_subscribers"
    ].sum()

    total_mrr = data[
        "current_mrr"
    ].sum()

    data["active_subscriber_share_pct"] = (
        data["active_subscribers"]
        /
        total_subscribers
        * 100
    )

    data["mrr_share_pct"] = (
        data["current_mrr"]
        /
        total_mrr
        * 100
    )

    data = data.sort_values(
        "mrr_share_pct",
        ascending=True,
    )

    fig = go.Figure()

    fig.add_trace(
        go.Bar(
            y=data["product_name"],
            x=data[
                "active_subscriber_share_pct"
            ],

            orientation="h",

            name="Subscriber share",

            marker=dict(
                color="#D0D5DD",
            ),

            hovertemplate=(
                "<b>%{y}</b><br>"
                "Subscriber share: %{x:.2f}%"
                "<extra></extra>"
            ),
        )
    )

    fig.add_trace(
        go.Bar(
            y=data["product_name"],
            x=data["mrr_share_pct"],

            orientation="h",

            name="MRR share",

            marker=dict(
                color="#2563EB",
            ),

            hovertemplate=(
                "<b>%{y}</b><br>"
                "MRR share: %{x:.2f}%"
                "<extra></extra>"
            ),
        )
    )

    fig.update_layout(
        height=350,

        margin=dict(
            l=140,
            r=30,
            t=20,
            b=40,
        ),

        barmode="group",

        paper_bgcolor="rgba(0,0,0,0)",
        plot_bgcolor="rgba(0,0,0,0)",

        legend=dict(
            orientation="h",
            yanchor="bottom",
            y=1.02,
            xanchor="left",
            x=0,

            font=dict(
                family="Inter, sans-serif",
                size=10,
                color="#667085",
            ),
        ),

        font=dict(
            family="Inter, sans-serif",
            color="#667085",
        ),
    )

    fig.update_xaxes(
        range=[
            0,
            100,
        ],

        tickvals=[
            0,
            20,
            40,
            60,
            80,
            100,
        ],

        ticktext=[
            "0%",
            "20%",
            "40%",
            "60%",
            "80%",
            "100%",
        ],

        showgrid=True,
        gridcolor="#EDF0F3",

        zeroline=False,
        showline=False,

        ticks="",

        tickfont=dict(
            size=10,
            color="#667085",
        ),

        fixedrange=True,
    )

    fig.update_yaxes(
        showgrid=False,
        showline=False,

        ticks="",

        tickfont=dict(
            size=10,
            color="#344054",
        ),

        fixedrange=True,
    )

    return fig


# ============================================================
# ENTERPRISE — OPPORTUNITY MIX
# ============================================================

def enterprise_opportunity_chart(enterprise):
    """
    Enterprise accounts grouped by commercial opportunity.
    """

    order = [
        "Acquire",
        "Win Back",
        "High Expansion Opportunity",
        "Expansion Opportunity",
        "Protect / Retain",
    ]

    data = (
        enterprise[
            "enterprise_opportunity_type"
        ]
        .value_counts()
        .reindex(
            order,
            fill_value=0,
        )
        .reset_index()
    )

    data.columns = [
        "opportunity",
        "organisations",
    ]

    colors = {
        "Acquire": "#98A2B3",
        "Win Back": "#B54708",
        "High Expansion Opportunity": "#2563EB",
        "Expansion Opportunity": "#53B1FD",
        "Protect / Retain": "#067647",
    }

    fig = go.Figure()

    fig.add_trace(
        go.Bar(
            x=data["organisations"],
            y=data["opportunity"],

            orientation="h",

            marker=dict(
                color=[
                    colors[value]
                    for value in data["opportunity"]
                ],
            ),

            hovertemplate=(
                "<b>%{y}</b><br>"
                "Organisations: %{x:,.0f}"
                "<extra></extra>"
            ),
        )
    )

    for _, row in data.iterrows():

        fig.add_annotation(
            x=row["organisations"],
            y=row["opportunity"],

            text=(
                f"<b>"
                f"{int(row['organisations'])}"
                f"</b>"
            ),

            showarrow=False,

            xanchor="left",
            xshift=8,

            font=dict(
                family="Inter, sans-serif",
                size=10,
                color="#344054",
            ),
        )

    fig.update_layout(
        height=300,

        margin=dict(
            l=195,
            r=55,
            t=10,
            b=30,
        ),

        paper_bgcolor="rgba(0,0,0,0)",
        plot_bgcolor="rgba(0,0,0,0)",

        showlegend=False,

        font=dict(
            family="Inter, sans-serif",
            color="#667085",
        ),
    )

    fig.update_xaxes(
        range=[
            0,
            max(
                data["organisations"].max()
                * 1.20,
                1,
            ),
        ],

        showgrid=True,
        gridcolor="#EDF0F3",

        zeroline=False,
        showline=False,

        ticks="",

        tickfont=dict(
            size=10,
            color="#667085",
        ),

        fixedrange=True,
    )

    fig.update_yaxes(
        showgrid=False,
        showline=False,

        ticks="",

        tickfont=dict(
            size=10,
            color="#344054",
        ),

        fixedrange=True,
    )

    return fig
# ============================================================
# PAYMENT HEALTH — MONTHLY FAILURE TREND
# ============================================================

def payment_failure_trend_chart(
    payments,
    selected_month,
):
    """
    Monthly payment failure rate across the reporting period.
    """

    monthly = (
        payments
        .groupby(
            "payment_month",
            as_index=False,
        )
        .agg(
            payment_attempts=(
                "payment_id",
                "count",
            ),
            failed_payments=(
                "failed_payment_flag",
                "sum",
            ),
        )
        .sort_values("payment_month")
    )

    monthly["failure_rate_pct"] = (
        monthly["failed_payments"]
        /
        monthly["payment_attempts"]
        * 100
    )

    selected_row = monthly.loc[
        monthly["payment_month"] == selected_month
    ]

    max_rate = max(
        float(
            monthly[
                "failure_rate_pct"
            ].max()
        ) * 1.20,
        5.0,
    )


    fig = go.Figure()


    # --------------------------------------------------------
    # Full-period trend
    # --------------------------------------------------------

    fig.add_trace(
        go.Scatter(
            x=monthly["payment_month"],
            y=monthly["failure_rate_pct"],

            mode="lines",

            line=dict(
                color="#2563EB",
                width=2.5,
            ),

            customdata=monthly[
                [
                    "payment_attempts",
                    "failed_payments",
                ]
            ],

            hovertemplate=(
                "<b>%{x|%B %Y}</b><br>"
                "Failure rate: %{y:.2f}%<br>"
                "Attempts: %{customdata[0]:,.0f}<br>"
                "Failed: %{customdata[1]:,.0f}"
                "<extra></extra>"
            ),
        )
    )


    # --------------------------------------------------------
    # Selected month
    # --------------------------------------------------------

    if not selected_row.empty:

        selected = selected_row.iloc[0]

        fig.add_trace(
            go.Scatter(
                x=[
                    selected["payment_month"]
                ],

                y=[
                    selected["failure_rate_pct"]
                ],

                mode="markers",

                marker=dict(
                    size=10,
                    color="#2563EB",

                    line=dict(
                        color="#FFFFFF",
                        width=2,
                    ),
                ),

                hoverinfo="skip",

                showlegend=False,
            )
        )

        fig.add_annotation(
            x=selected["payment_month"],
            y=selected["failure_rate_pct"],

            text=(
                f"<b>"
                f"{selected['failure_rate_pct']:.2f}%"
                f"</b>"
            ),

            showarrow=False,

            yshift=17,

            font=dict(
                family="Inter, sans-serif",
                size=11,
                color="#101828",
            ),
        )


    fig.update_layout(
        height=330,

        margin=dict(
            l=60,
            r=30,
            t=25,
            b=45,
        ),

        paper_bgcolor="rgba(0,0,0,0)",
        plot_bgcolor="rgba(0,0,0,0)",

        showlegend=False,

        font=dict(
            family="Inter, sans-serif",
            color="#667085",
        ),
    )


    fig.update_xaxes(
        showgrid=False,
        showline=False,

        ticks="",

        dtick="M3",

        tickformat="%b\n%Y",

        tickfont=dict(
            size=10,
            color="#667085",
        ),

        fixedrange=True,
    )


    fig.update_yaxes(
        range=[
            0,
            max_rate,
        ],

        ticksuffix="%",

        showgrid=True,
        gridcolor="#EDF0F3",

        zeroline=False,
        showline=False,

        ticks="",

        tickfont=dict(
            size=10,
            color="#667085",
        ),

        fixedrange=True,
    )


    return fig


# ============================================================
# PAYMENT HEALTH — METHOD COMPARISON
# ============================================================

def payment_method_health_chart(payments):
    """
    Failure rate by payment method for the selected period.
    """

    data = (
        payments
        .groupby(
            "payment_method",
            as_index=False,
        )
        .agg(
            payment_attempts=(
                "payment_id",
                "count",
            ),
            failed_payments=(
                "failed_payment_flag",
                "sum",
            ),
            successful_payment_value=(
                "successful_payment_value",
                "sum",
            ),
        )
    )

    data["failure_rate_pct"] = (
        data["failed_payments"]
        /
        data["payment_attempts"]
        * 100
    )

    data = data.sort_values(
        "failure_rate_pct",
        ascending=True,
    )


    fig = go.Figure()

    fig.add_trace(
        go.Bar(
            x=data["failure_rate_pct"],
            y=data["payment_method"],

            orientation="h",

            marker=dict(
                color="#2563EB",
            ),

            text=[
                f"{value:.2f}%"
                for value in data[
                    "failure_rate_pct"
                ]
            ],

            textposition="outside",

            customdata=data[
                [
                    "payment_attempts",
                    "failed_payments",
                    "successful_payment_value",
                ]
            ],

            hovertemplate=(
                "<b>%{y}</b><br>"
                "Failure rate: %{x:.2f}%<br>"
                "Attempts: %{customdata[0]:,.0f}<br>"
                "Failed: %{customdata[1]:,.0f}<br>"
                "Successful value: "
                "KES %{customdata[2]:,.0f}"
                "<extra></extra>"
            ),
        )
    )


    max_rate = max(
        float(
            data[
                "failure_rate_pct"
            ].max()
        ) * 1.30,
        1.0,
    )


    fig.update_layout(
        height=280,

        margin=dict(
            l=120,
            r=70,
            t=10,
            b=40,
        ),

        paper_bgcolor="rgba(0,0,0,0)",
        plot_bgcolor="rgba(0,0,0,0)",

        showlegend=False,

        font=dict(
            family="Inter, sans-serif",
            color="#667085",
        ),
    )


    fig.update_xaxes(
        range=[
            0,
            max_rate,
        ],

        ticksuffix="%",

        showgrid=True,
        gridcolor="#EDF0F3",

        zeroline=False,
        showline=False,

        ticks="",

        tickfont=dict(
            size=10,
            color="#667085",
        ),

        fixedrange=True,
    )


    fig.update_yaxes(
        showgrid=False,
        showline=False,

        ticks="",

        tickfont=dict(
            size=10,
            color="#344054",
        ),

        fixedrange=True,
    )


    return fig


# ============================================================
# PAYMENT HEALTH — FAILURE REASONS
# ============================================================

def payment_failure_reason_chart(payments):
    """
    Failed payment attempts by failure reason.
    """

    failed = payments.loc[
        payments["failed_payment_flag"] == 1
    ].copy()


    data = (
        failed
        .groupby(
            "failure_reason",
            as_index=False,
        )
        .agg(
            failed_attempts=(
                "payment_id",
                "count",
            ),
            failed_attempt_value=(
                "failed_attempt_value",
                "sum",
            ),
        )
        .sort_values(
            "failed_attempts",
            ascending=True,
        )
    )


    fig = go.Figure()

    fig.add_trace(
        go.Bar(
            x=data["failed_attempts"],
            y=data["failure_reason"],

            orientation="h",

            marker=dict(
                color="#B42318",
            ),

            text=data[
                "failed_attempts"
            ],

            textposition="outside",

            customdata=data[
                "failed_attempt_value"
            ],

            hovertemplate=(
                "<b>%{y}</b><br>"
                "Failed attempts: %{x:,.0f}<br>"
                "Failed attempt value: "
                "KES %{customdata:,.0f}"
                "<extra></extra>"
            ),
        )
    )


    fig.update_layout(
        height=330,

        margin=dict(
            l=150,
            r=60,
            t=10,
            b=40,
        ),

        paper_bgcolor="rgba(0,0,0,0)",
        plot_bgcolor="rgba(0,0,0,0)",

        showlegend=False,

        font=dict(
            family="Inter, sans-serif",
            color="#667085",
        ),
    )


    fig.update_xaxes(
        showgrid=True,
        gridcolor="#EDF0F3",

        zeroline=False,
        showline=False,

        ticks="",

        tickfont=dict(
            size=10,
            color="#667085",
        ),

        fixedrange=True,
    )


    fig.update_yaxes(
        showgrid=False,
        showline=False,

        ticks="",

        tickfont=dict(
            size=10,
            color="#344054",
        ),

        fixedrange=True,
    )


    return fig    