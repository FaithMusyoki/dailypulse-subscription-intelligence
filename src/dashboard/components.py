import streamlit as st


def page_header(
    eyebrow: str,
    title: str,
    subtitle: str,
) -> None:
    """
    Render the page eyebrow, title and supporting description.
    """

    st.html(
        f"""
        <div class="dp-eyebrow">{eyebrow}</div>

        <h1 class="dp-page-title">{title}</h1>

        <div class="dp-page-subtitle">
            {subtitle}
        </div>
        """
    )


def kpi_card(
    label: str,
    value: str,
    footer: str,
    tone: str = "neutral",
) -> None:
    """
    Render a dashboard KPI card.

    tone:
        positive
        negative
        neutral
    """

    tone_class = {
        "positive": "dp-positive",
        "negative": "dp-negative",
        "neutral": "dp-neutral",
    }.get(
        tone,
        "dp-neutral",
    )

    st.html(
        f"""
        <div class="dp-kpi-card">
            <div class="dp-kpi-label">
                {label}
            </div>

            <div class="dp-kpi-value">
                {value}
            </div>

            <div class="dp-kpi-footer {tone_class}">
                {footer}
            </div>
        </div>
        """
    )


def section_header(
    title: str,
    description: str,
) -> None:
    """
    Render a consistent analytical section heading.
    """

    st.html(
        f"""
        <div class="dp-section">
            <div class="dp-section-title">
                {title}
            </div>

            <div class="dp-section-description">
                {description}
            </div>
        </div>
        """
    )


def insight_card(
    text: str,
) -> None:
    """
    Render the executive analytical signal.
    """

    st.html(
        f"""
        <div class="dp-insight">
            <div class="dp-insight-label">
                Executive signal
            </div>

            <div class="dp-insight-copy">
                {text}
            </div>
        </div>
        """
    )