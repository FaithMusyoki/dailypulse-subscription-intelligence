import streamlit as st


def apply_global_styles() -> None:
    """
    Apply the DAILYPULSE visual system across the Streamlit app.
    """

    st.markdown(
        """
        <style>

        @import url(
            'https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Manrope:wght@500;600;700&display=swap'
        );


        :root {
            --dp-background: #F6F8FB;
            --dp-surface: #FFFFFF;
            --dp-surface-soft: #F0F3F8;

            --dp-text: #101828;
            --dp-text-secondary: #667085;
            --dp-text-muted: #98A2B3;

            --dp-blue: #2563EB;
            --dp-blue-deep: #1D4ED8;
            --dp-blue-soft: #EFF6FF;

            --dp-positive: #067647;
            --dp-positive-soft: #ECFDF3;

            --dp-negative: #B42318;
            --dp-negative-soft: #FEF3F2;

            --dp-warning: #B54708;
            --dp-warning-soft: #FFFAEB;

            --dp-border: #E4E7EC;
        }


        /* ================================================== */
        /* GLOBAL APP                                         */
        /* ================================================== */

        html,
        body,
        [class*="css"] {
            font-family: "Inter", sans-serif;
        }


        .stApp {
            background: var(--dp-background);
            color: var(--dp-text);
        }


        .block-container {
            max-width: 1480px;

            padding-top: 1.4rem;
            padding-bottom: 4rem;

            padding-left: 2.4rem;
            padding-right: 2.4rem;
        }


        /* ================================================== */
        /* SIDEBAR                                            */
        /* ================================================== */

        [data-testid="stSidebar"] {
            background: #FFFFFF;
            border-right: 1px solid var(--dp-border);
        }


        [data-testid="stSidebar"] > div:first-child {
            padding-top: 1.5rem;
        }


        .dp-sidebar-brand {
            margin-bottom: 2rem;
        }


        .dp-sidebar-brand-name {
            font-family: "Manrope", sans-serif;

            font-size: 1.05rem;
            font-weight: 700;

            letter-spacing: -0.02em;

            color: var(--dp-text);
        }


        .dp-sidebar-brand-subtitle {
            margin-top: 0.25rem;

            font-size: 0.66rem;
            font-weight: 600;

            letter-spacing: 0.12em;

            color: var(--dp-text-muted);
        }


        .dp-sidebar-meta {
            margin-top: 2rem;

            padding-top: 1rem;

            border-top: 1px solid var(--dp-border);

            color: var(--dp-text-muted);

            font-size: 0.72rem;
            line-height: 1.6;
        }


        /* ================================================== */
        /* PAGE HEADER                                        */
        /* ================================================== */

        .dp-eyebrow {
            color: var(--dp-blue);

            font-size: 0.72rem;
            font-weight: 700;

            text-transform: uppercase;

            letter-spacing: 0.11em;

            margin-bottom: 0.55rem;
        }


        .dp-page-title {
            font-family: "Manrope", sans-serif;

            font-size: 2rem;
            line-height: 1.15;

            font-weight: 700;

            letter-spacing: -0.035em;

            color: var(--dp-text);

            margin: 0;
        }


        .dp-page-subtitle {
            max-width: 760px;

            margin-top: 0.65rem;
            margin-bottom: 2rem;

            color: var(--dp-text-secondary);

            font-size: 0.92rem;
            line-height: 1.55;
        }


        /* ================================================== */
        /* KPI CARDS                                          */
        /* ================================================== */

        .dp-kpi-card {
            background: var(--dp-surface);

            border: 1px solid var(--dp-border);

            border-radius: 16px;

            padding: 1.15rem 1.2rem 1rem 1.2rem;

            min-height: 124px;

            box-shadow:
                0 1px 2px rgba(16, 24, 40, 0.02);
        }


        .dp-kpi-label {
            color: var(--dp-text-secondary);

            font-size: 0.71rem;
            font-weight: 600;

            letter-spacing: 0.055em;

            text-transform: uppercase;

            margin-bottom: 0.8rem;
        }


        .dp-kpi-value {
            font-family: "Manrope", sans-serif;

            color: var(--dp-text);

            font-size: 1.72rem;
            line-height: 1.1;

            font-weight: 700;

            letter-spacing: -0.035em;
        }


        .dp-kpi-footer {
            margin-top: 0.72rem;

            font-size: 0.76rem;
            font-weight: 600;
        }


        .dp-positive {
            color: var(--dp-positive);
        }


        .dp-negative {
            color: var(--dp-negative);
        }


        .dp-neutral {
            color: var(--dp-text-secondary);
        }


        /* ================================================== */
        /* SECTION HEADERS                                    */
        /* ================================================== */

        .dp-section {
            margin-top: 2.2rem;
        }


        .dp-section-title {
            font-family: "Manrope", sans-serif;

            font-size: 1.05rem;
            font-weight: 700;

            letter-spacing: -0.018em;

            color: var(--dp-text);
        }


        .dp-section-description {
            margin-top: 0.3rem;
            margin-bottom: 1rem;

            color: var(--dp-text-secondary);

            font-size: 0.82rem;
        }


        /* ================================================== */
        /* EXECUTIVE INSIGHT                                  */
        /* ================================================== */

        .dp-insight {
            margin-top: 1.4rem;

            background: var(--dp-blue-soft);

            border: 1px solid #D9E6FF;

            border-radius: 14px;

            padding: 1rem 1.15rem;
        }


        .dp-insight-label {
            color: var(--dp-blue-deep);

            font-size: 0.67rem;
            font-weight: 700;

            text-transform: uppercase;

            letter-spacing: 0.09em;

            margin-bottom: 0.4rem;
        }


        .dp-insight-copy {
            color: #344054;

            font-size: 0.86rem;
            line-height: 1.55;
        }


        /* ================================================== */
        /* STREAMLIT ELEMENT CLEANUP                          */
        /* ================================================== */

        #MainMenu {
            visibility: hidden;
        }


        footer {
            visibility: hidden;
        }
        /* ================================================== */
        /* CHART CARDS                                        */
        /* ================================================== */

        .dp-chart-title {
            font-family: "Manrope", sans-serif;

            font-size: 0.95rem;
            font-weight: 700;

            letter-spacing: -0.015em;

            color: var(--dp-text);

            margin-bottom: 0.2rem;
        }


        .dp-chart-description {
            color: var(--dp-text-secondary);

            font-size: 0.76rem;

            margin-bottom: 0.2rem;
        }
        /* ================================================== */
        /* SUPPORTING ANALYSIS CARDS                          */
        /* ================================================== */

        .dp-support-title {
        font-family: "Manrope", sans-serif;
        font-size: 0.95rem;
        font-weight: 700;
        letter-spacing: -0.015em;
        color: var(--dp-text);
        margin-bottom: 0.2rem;
        }

        .dp-support-description {
        color: var(--dp-text-secondary);
        font-size: 0.76rem;
        margin-bottom: 1.15rem;
        }

        .dp-mini-grid {
        display: grid;
        grid-template-columns: repeat(4, 1fr);
        gap: 0.75rem;
        }

        .dp-mini-stat {
        min-width: 0;
        }

        .dp-mini-label {
        color: var(--dp-text-muted);
        font-size: 0.65rem;
        font-weight: 600;
        text-transform: uppercase;
        letter-spacing: 0.055em;
        margin-bottom: 0.35rem;
        }

        .dp-mini-value {
        font-family: "Manrope", sans-serif;
        font-size: 1.28rem;
        font-weight: 700;
        letter-spacing: -0.025em;
        color: var(--dp-text);
        }

        .dp-mini-positive {
        color: var(--dp-positive);
        }

        .dp-mini-negative {
        color: var(--dp-negative);
        }


        /* Revenue mix */

        .dp-mix-bar {
        display: flex;
        width: 100%;
        height: 10px;
        overflow: hidden;
        border-radius: 999px;
        background: #EAECF0;
        margin-top: 0.25rem;
        margin-bottom: 1rem;
        }

        .dp-mix-enterprise {
        height: 100%;
        background: var(--dp-blue);
        }

        .dp-mix-individual {
        height: 100%;
        background: #D0D5DD;
        }

        .dp-mix-detail {
        display: flex;
        justify-content: space-between;
        gap: 1rem;
        }

        .dp-mix-item {
        flex: 1;
        }

        .dp-mix-name {
        color: var(--dp-text-secondary);
        font-size: 0.7rem;
        font-weight: 600;
        margin-bottom: 0.25rem;
        }

        .dp-mix-value {
        font-family: "Manrope", sans-serif;
        color: var(--dp-text);
        font-size: 1.05rem;
        font-weight: 700;
        }

        .dp-mix-meta {
        color: var(--dp-text-muted);
        font-size: 0.68rem;
        margin-top: 0.2rem;
        }

        /* ================================================== */
        /* RESPONSIVE                                         */
        /* ================================================== */

        @media (max-width: 900px) {

            .block-container {
                padding-left: 1.2rem;
                padding-right: 1.2rem;
            }


            .dp-page-title {
                font-size: 1.7rem;
            }


            .dp-kpi-value {
                font-size: 1.55rem;
            }

        }

        </style>
        """,
        unsafe_allow_html=True,
    )

