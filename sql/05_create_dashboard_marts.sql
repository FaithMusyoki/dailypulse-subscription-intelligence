-- ============================================================
-- DAILYPULSE MEDIA
-- DASHBOARD DATA MARTS
--
-- Purpose:
-- Create stable, dashboard-ready datasets derived from the
-- validated analytical layer.
--
-- These marts are designed to power the Streamlit dashboard.
-- Business logic should live here rather than inside the UI.
-- ============================================================


-- ============================================================
-- MART 01: EXECUTIVE MONTHLY
--
-- Grain:
-- One row per reporting month.
--
-- Powers:
-- Executive Overview
--
-- Includes:
-- subscriber growth
-- retention / churn
-- acquisition
-- lifecycle
-- MRR / ARR
-- payment value
-- payment health
-- individual vs organisation mix
-- ============================================================

DROP VIEW IF EXISTS mart_executive_monthly;


CREATE VIEW mart_executive_monthly AS


WITH active_members AS (

    SELECT DISTINCT
        month_start,
        subscriber_key

    FROM vw_recurring_revenue_fact
),


month_list AS (

    SELECT DISTINCT
        month_start

    FROM active_members
),


months AS (

    SELECT

        month_start,

        LAG(month_start) OVER (
            ORDER BY month_start
        ) AS previous_month

    FROM month_list
),


subscriber_movement AS (

    SELECT

        m.month_start,
        m.previous_month,


        CASE
            WHEN m.previous_month IS NULL
                THEN NULL
            ELSE (
                SELECT COUNT(*)

                FROM active_members AS p

                WHERE p.month_start = m.previous_month
            )
        END AS previous_active_subscribers,


        (
            SELECT COUNT(*)

            FROM active_members AS c

            WHERE c.month_start = m.month_start
        ) AS current_active_subscribers,


        CASE
            WHEN m.previous_month IS NULL
                THEN NULL
            ELSE (
                SELECT COUNT(*)

                FROM active_members AS c

                INNER JOIN active_members AS p
                    ON c.subscriber_key = p.subscriber_key

                WHERE c.month_start = m.month_start
                  AND p.month_start = m.previous_month
            )
        END AS retained_subscribers

    FROM months AS m
),


recurring_revenue AS (

    SELECT

        month_start,

        ROUND(
            SUM(normalized_mrr),
            2
        ) AS mrr,

        ROUND(
            SUM(annualized_recurring_revenue),
            2
        ) AS arr_run_rate,

        ROUND(
            SUM(normalized_mrr) FILTER (
                WHERE subscriber_type = 'individual'
            ),
            2
        ) AS individual_mrr,

        ROUND(
            SUM(normalized_mrr) FILTER (
                WHERE subscriber_type = 'organisation'
            ),
            2
        ) AS organisation_mrr

    FROM vw_recurring_revenue_fact

    GROUP BY month_start
),


base AS (

    SELECT

        msm.month_start,
        msm.month_end,


        -- subscriber base
        msm.active_subscribers,

        sm.previous_active_subscribers,

        sm.retained_subscribers,

        CASE
            WHEN sm.previous_active_subscribers IS NULL
                THEN NULL
            ELSE msm.active_subscribers
                - sm.retained_subscribers
        END AS added_active_subscribers,

        CASE
            WHEN sm.previous_active_subscribers IS NULL
                THEN NULL
            ELSE sm.previous_active_subscribers
                - sm.retained_subscribers
        END AS lost_active_subscribers,

        CASE
            WHEN sm.previous_active_subscribers IS NULL
                THEN NULL
            ELSE msm.active_subscribers
                - sm.previous_active_subscribers
        END AS net_active_subscriber_change,


        -- acquisition / lifecycle
        msm.first_time_paid_subscribers,

        msm.first_time_individual_subscribers,

        msm.first_time_organisation_subscribers,

        msm.reactivations,

        msm.cancellation_requests,

        msm.voluntary_cancellation_ends,

        msm.non_renewal_ends,

        msm.plan_change_ends,

        msm.plan_changes,

        msm.renewals,


        -- recurring economics
        rr.mrr,
        rr.arr_run_rate,
        rr.individual_mrr,
        rr.organisation_mrr,


        -- cash collections
        msm.successful_payment_value,

        msm.individual_successful_payment_value,

        msm.organisation_successful_payment_value,


        -- payment health
        msm.payment_attempts,
        msm.successful_payments,
        msm.failed_payments,
        msm.payment_failure_rate_pct

    FROM vw_monthly_subscription_metrics AS msm

    INNER JOIN subscriber_movement AS sm
        ON msm.month_start = sm.month_start

    INNER JOIN recurring_revenue AS rr
        ON msm.month_start = rr.month_start
),


with_previous AS (

    SELECT

        *,

        LAG(mrr) OVER (
            ORDER BY month_start
        ) AS previous_mrr,

        LAG(successful_payment_value) OVER (
            ORDER BY month_start
        ) AS previous_successful_payment_value

    FROM base
)


SELECT

    month_start,
    month_end,


    -- ========================================================
    -- Subscriber growth
    -- ========================================================

    active_subscribers,

    previous_active_subscribers,

    net_active_subscriber_change,

    ROUND(
        (
            (
                active_subscribers
                - previous_active_subscribers
            )::numeric
            /
            NULLIF(
                previous_active_subscribers,
                0
            )
        ) * 100,
        2
    ) AS active_subscriber_growth_pct,


    retained_subscribers,

    added_active_subscribers,

    lost_active_subscribers,


    ROUND(
        (
            retained_subscribers::numeric
            /
            NULLIF(
                previous_active_subscribers,
                0
            )
        ) * 100,
        2
    ) AS month_end_retention_rate_pct,


    ROUND(
        (
            lost_active_subscribers::numeric
            /
            NULLIF(
                previous_active_subscribers,
                0
            )
        ) * 100,
        2
    ) AS month_end_churn_rate_pct,


    -- ========================================================
    -- Acquisition / lifecycle
    -- ========================================================

    first_time_paid_subscribers,

    first_time_individual_subscribers,

    first_time_organisation_subscribers,

    reactivations,

    cancellation_requests,

    voluntary_cancellation_ends,

    non_renewal_ends,

    voluntary_cancellation_ends
        + non_renewal_ends
        AS commercial_exit_records,

    plan_change_ends,

    plan_changes,

    renewals,


    -- ========================================================
    -- Recurring revenue
    -- ========================================================

    mrr,

    ROUND(
        (
            (
                mrr
                - previous_mrr
            )
            /
            NULLIF(
                previous_mrr,
                0
            )
        ) * 100,
        2
    ) AS mrr_growth_pct,

    arr_run_rate,

    individual_mrr,

    organisation_mrr,


    ROUND(
        (
            individual_mrr
            /
            NULLIF(mrr, 0)
        ) * 100,
        2
    ) AS individual_mrr_share_pct,


    ROUND(
        (
            organisation_mrr
            /
            NULLIF(mrr, 0)
        ) * 100,
        2
    ) AS organisation_mrr_share_pct,


    -- ========================================================
    -- Cash collections
    -- ========================================================

    successful_payment_value,

    ROUND(
        (
            (
                successful_payment_value
                - previous_successful_payment_value
            )
            /
            NULLIF(
                previous_successful_payment_value,
                0
            )
        ) * 100,
        2
    ) AS payment_value_growth_pct,

    individual_successful_payment_value,

    organisation_successful_payment_value,


    ROUND(
        (
            individual_successful_payment_value
            /
            NULLIF(
                successful_payment_value,
                0
            )
        ) * 100,
        2
    ) AS individual_payment_value_share_pct,


    ROUND(
        (
            organisation_successful_payment_value
            /
            NULLIF(
                successful_payment_value,
                0
            )
        ) * 100,
        2
    ) AS organisation_payment_value_share_pct,


    -- ========================================================
    -- Payment health
    -- ========================================================

    payment_attempts,

    successful_payments,

    failed_payments,

    payment_failure_rate_pct


FROM with_previous

ORDER BY month_start;

-- ============================================================
-- MART 02: ACQUISITION CHANNEL
--
-- Grain:
-- One row per first-touch acquisition channel.
--
-- Powers:
-- Acquisition & Conversion dashboard.
--
-- Attribution:
-- First-touch attribution for customer outcomes.
--
-- Important:
-- channel_attributed_cost represents recorded/simulated
-- touchpoint cost, NOT fully loaded CAC.
-- payment_value_to_cost_ratio is NOT formal ROAS.
-- ============================================================

DROP VIEW IF EXISTS mart_acquisition_channel;


CREATE VIEW mart_acquisition_channel AS


-- ------------------------------------------------------------
-- All recorded channel activity
-- ------------------------------------------------------------

WITH channel_activity AS (

    SELECT

        channel,

        COUNT(*) AS touchpoints,

        COUNT(DISTINCT customer_id)
            AS unique_touched_customers,

        ROUND(
            SUM(COALESCE(attributed_cost, 0)),
            2
        ) AS channel_attributed_cost

    FROM marketing_touchpoints

    GROUP BY channel
),


-- ------------------------------------------------------------
-- Assign each customer to their earliest recorded touchpoint
-- ------------------------------------------------------------

ranked_touchpoints AS (

    SELECT

        customer_id,
        channel,
        touchpoint_at,

        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY touchpoint_at, touchpoint_id
        ) AS touchpoint_rank

    FROM marketing_touchpoints
),


first_touch AS (

    SELECT
        customer_id,
        channel

    FROM ranked_touchpoints

    WHERE touchpoint_rank = 1
),


-- ------------------------------------------------------------
-- Trial outcomes by customer
-- ------------------------------------------------------------

trial_customer AS (

    SELECT

        customer_id,

        TRUE AS had_trial,

        BOOL_OR(
            converted_subscription_id IS NOT NULL
        ) AS converted_trial

    FROM trials

    GROUP BY customer_id
),


-- ------------------------------------------------------------
-- Paid customer population
-- ------------------------------------------------------------

paid_customer AS (

    SELECT DISTINCT
        customer_id

    FROM subscriptions

    WHERE customer_id IS NOT NULL
),


-- ------------------------------------------------------------
-- Current individual subscriber population
-- Latest month-end only
-- ------------------------------------------------------------

latest_month AS (

    SELECT MAX(month_start) AS month_start

    FROM vw_recurring_revenue_fact
),


current_customer AS (

    SELECT DISTINCT
        sf.customer_id

    FROM vw_recurring_revenue_fact AS rrf

    INNER JOIN vw_subscription_fact AS sf
        ON rrf.subscription_id = sf.subscription_id

    CROSS JOIN latest_month AS lm

    WHERE rrf.month_start = lm.month_start
      AND sf.customer_id IS NOT NULL
),


-- ------------------------------------------------------------
-- Customers who ever experienced payment failure
-- ------------------------------------------------------------

payment_failure_customer AS (

    SELECT DISTINCT
        sf.customer_id

    FROM vw_payment_fact AS pf

    INNER JOIN vw_subscription_fact AS sf
        ON pf.subscription_id = sf.subscription_id

    WHERE pf.failed_payment_flag = 1
      AND sf.customer_id IS NOT NULL
),


-- ------------------------------------------------------------
-- Reactivated customers
-- ------------------------------------------------------------

reactivated_customer AS (

    SELECT DISTINCT
        s.customer_id

    FROM subscription_events AS se

    INNER JOIN subscriptions AS s
        ON se.subscription_id = s.subscription_id

    WHERE se.event_type = 'reactivated'
      AND s.customer_id IS NOT NULL
),


-- ------------------------------------------------------------
-- Historical successful payment value by customer
-- ------------------------------------------------------------

customer_payment_value AS (

    SELECT

        sf.customer_id,

        SUM(pf.successful_payment_value)
            AS successful_payment_value

    FROM vw_payment_fact AS pf

    INNER JOIN vw_subscription_fact AS sf
        ON pf.subscription_id = sf.subscription_id

    WHERE sf.customer_id IS NOT NULL

    GROUP BY sf.customer_id
),


-- ------------------------------------------------------------
-- First-touch attributed downstream outcomes
-- ------------------------------------------------------------

channel_outcomes AS (

    SELECT

        ft.channel,

        COUNT(DISTINCT ft.customer_id)
            AS first_touch_customers,

        COUNT(DISTINCT ft.customer_id) FILTER (
            WHERE tc.had_trial = TRUE
        ) AS trial_customers,

        COUNT(DISTINCT ft.customer_id) FILTER (
            WHERE tc.converted_trial = TRUE
        ) AS converted_trial_customers,

        COUNT(DISTINCT ft.customer_id) FILTER (
            WHERE pc.customer_id IS NOT NULL
        ) AS paid_subscribers,

        COUNT(DISTINCT ft.customer_id) FILTER (
            WHERE cc.customer_id IS NOT NULL
        ) AS current_subscribers,

        COUNT(DISTINCT ft.customer_id) FILTER (
            WHERE pfc.customer_id IS NOT NULL
        ) AS customers_with_payment_failure,

        COUNT(DISTINCT ft.customer_id) FILTER (
            WHERE rc.customer_id IS NOT NULL
        ) AS reactivated_customers,

        ROUND(
            SUM(
                COALESCE(
                    cpv.successful_payment_value,
                    0
                )
            ),
            2
        ) AS observed_successful_payment_value

    FROM first_touch AS ft

    LEFT JOIN trial_customer AS tc
        ON ft.customer_id = tc.customer_id

    LEFT JOIN paid_customer AS pc
        ON ft.customer_id = pc.customer_id

    LEFT JOIN current_customer AS cc
        ON ft.customer_id = cc.customer_id

    LEFT JOIN payment_failure_customer AS pfc
        ON ft.customer_id = pfc.customer_id

    LEFT JOIN reactivated_customer AS rc
        ON ft.customer_id = rc.customer_id

    LEFT JOIN customer_payment_value AS cpv
        ON ft.customer_id = cpv.customer_id

    GROUP BY ft.channel
),


combined AS (

    SELECT

        ca.channel,

        ca.touchpoints,
        ca.unique_touched_customers,
        ca.channel_attributed_cost,

        co.first_touch_customers,
        co.trial_customers,
        co.converted_trial_customers,
        co.paid_subscribers,
        co.current_subscribers,

        co.customers_with_payment_failure,
        co.reactivated_customers,

        co.observed_successful_payment_value

    FROM channel_activity AS ca

    INNER JOIN channel_outcomes AS co
        ON ca.channel = co.channel
)


SELECT

    channel,

    touchpoints,
    unique_touched_customers,

    first_touch_customers,


    -- ========================================================
    -- Funnel
    -- ========================================================

    trial_customers,

    ROUND(
        (
            trial_customers::numeric
            /
            NULLIF(first_touch_customers, 0)
        ) * 100,
        2
    ) AS trial_participation_rate_pct,


    converted_trial_customers,

    ROUND(
        (
            converted_trial_customers::numeric
            /
            NULLIF(trial_customers, 0)
        ) * 100,
        2
    ) AS trial_conversion_rate_pct,


    paid_subscribers,

    ROUND(
        (
            paid_subscribers::numeric
            /
            NULLIF(first_touch_customers, 0)
        ) * 100,
        2
    ) AS paid_conversion_rate_pct,


    current_subscribers,

    ROUND(
        (
            current_subscribers::numeric
            /
            NULLIF(paid_subscribers, 0)
        ) * 100,
        2
    ) AS current_share_of_paid_pct,


    -- ========================================================
    -- Commercial quality
    -- ========================================================

    observed_successful_payment_value,

    ROUND(
        observed_successful_payment_value
        /
        NULLIF(paid_subscribers, 0),
        2
    ) AS avg_payment_value_per_paid_subscriber,


    customers_with_payment_failure,

    reactivated_customers,


    -- ========================================================
    -- Acquisition cost indicators
    -- ========================================================

    channel_attributed_cost,

    CASE

        WHEN channel_attributed_cost > 0

        THEN ROUND(
            channel_attributed_cost
            /
            NULLIF(paid_subscribers, 0),
            2
        )

        ELSE NULL

END AS recorded_cost_per_paid_subscriber,


    CASE

        WHEN channel_attributed_cost > 0

        THEN ROUND(
            observed_successful_payment_value
            /
            channel_attributed_cost,
            2
        )

        ELSE NULL

    END AS payment_value_to_cost_ratio,


    -- ========================================================
    -- Portfolio contribution
    -- ========================================================

    ROUND(
        (
            paid_subscribers::numeric
            /
            NULLIF(
                SUM(paid_subscribers) OVER (),
                0
            )
        ) * 100,
        2
    ) AS paid_subscriber_share_pct,


    ROUND(
        (
            current_subscribers::numeric
            /
            NULLIF(
                SUM(current_subscribers) OVER (),
                0
            )
        ) * 100,
        2
    ) AS current_subscriber_share_pct,


    ROUND(
        (
            observed_successful_payment_value
            /
            NULLIF(
                SUM(observed_successful_payment_value) OVER (),
                0
            )
        ) * 100,
        2
    ) AS payment_value_share_pct,


    ROUND(
        (
            channel_attributed_cost
            /
            NULLIF(
                SUM(channel_attributed_cost) OVER (),
                0
            )
        ) * 100,
        2
    ) AS recorded_cost_share_pct,


    ROUND(
        (
            (
                observed_successful_payment_value
                /
                NULLIF(
                    SUM(observed_successful_payment_value)
                    OVER (),
                    0
                )
            )
            -
            (
                paid_subscribers::numeric
                /
                NULLIF(
                    SUM(paid_subscribers)
                    OVER (),
                    0
                )
            )
        ) * 100,
        2
    ) AS value_over_under_index_pp


FROM combined

ORDER BY paid_subscribers DESC;

-- ============================================================
-- MART 03: RETENTION COHORT
--
-- Grain:
-- One row per:
-- cohort month
-- x observation age
-- x subscriber type
-- x initial product family
-- x initial billing frequency
--
-- Powers:
-- Subscriber & Retention dashboard.
--
-- Important:
-- This measures month-end active rate, not strict survival
-- retention. Reactivated subscribers can become active again.
-- ============================================================

DROP VIEW IF EXISTS mart_retention_cohort;


CREATE VIEW mart_retention_cohort AS


WITH base AS (

    SELECT

        cohort_month,

        months_since_acquisition,

        subscriber_type,

        initial_product_family,

        initial_billing_frequency,

        SUM(cohort_size)
            AS cohort_size,

        SUM(active_subscribers)
            AS active_subscribers

    FROM vw_subscription_cohorts

    GROUP BY
        cohort_month,
        months_since_acquisition,
        subscriber_type,
        initial_product_family,
        initial_billing_frequency
)


SELECT

    cohort_month,


    (
        cohort_month
        + make_interval(
            months => months_since_acquisition
        )
    )::date AS observation_month,


    months_since_acquisition,


    CASE
        WHEN months_since_acquisition = 0
            THEN 'M0'
        ELSE 'M' || months_since_acquisition
    END AS cohort_age,


    subscriber_type,

    initial_product_family,

    initial_billing_frequency,


    cohort_size,

    active_subscribers,


    ROUND(
        (
            active_subscribers::numeric
            /
            NULLIF(cohort_size, 0)
        ) * 100,
        2
    ) AS month_end_active_rate_pct,


    CASE
        WHEN months_since_acquisition
            IN (0, 1, 3, 6, 12)
        THEN TRUE
        ELSE FALSE
    END AS key_retention_horizon


FROM base

ORDER BY
    cohort_month,
    months_since_acquisition,
    subscriber_type,
    initial_product_family,
    initial_billing_frequency;

-- ============================================================
-- MART 04: COMMERCIAL PORTFOLIO
--
-- Grain:
-- One row per commercial plan.
--
-- Powers:
-- Product & Commercial Performance dashboard.
--
-- Includes:
-- current active scale
-- MRR / ARR
-- historical payment value
-- payment health
-- plan migration activity
--
-- All 18 configured plans are retained, including plans with
-- no current active subscribers.
-- ============================================================

DROP VIEW IF EXISTS mart_commercial_portfolio;


CREATE VIEW mart_commercial_portfolio AS


-- ------------------------------------------------------------
-- Full configured plan catalogue
-- ------------------------------------------------------------

WITH plan_catalogue AS (

    SELECT

        pl.plan_id,
        pl.plan_name,
        pl.product_id,

        pr.product_name,
        pr.product_family,

        pl.billing_frequency,
        pl.unit_price,
        pl.currency,
        pl.is_active AS plan_is_active

    FROM plans AS pl

    INNER JOIN products AS pr
        ON pl.product_id = pr.product_id
),


-- ------------------------------------------------------------
-- Latest reporting month
-- ------------------------------------------------------------

latest_month AS (

    SELECT MAX(month_start) AS month_start
    FROM vw_recurring_revenue_fact
),


-- ------------------------------------------------------------
-- Current portfolio position
-- ------------------------------------------------------------

current_plan AS (

    SELECT

        plan_id,

        COUNT(DISTINCT subscriber_key)
            AS active_subscribers,

        COUNT(DISTINCT subscription_id)
            AS active_subscription_records,

        ROUND(
            SUM(normalized_mrr),
            2
        ) AS current_mrr,

        ROUND(
            SUM(annualized_recurring_revenue),
            2
        ) AS current_arr_run_rate

    FROM vw_recurring_revenue_fact

    WHERE month_start = (
        SELECT month_start
        FROM latest_month
    )

    GROUP BY plan_id
),


-- ------------------------------------------------------------
-- Historical payment economics
-- ------------------------------------------------------------

payment_performance AS (

    SELECT

        plan_id,

        COUNT(*) AS payment_attempts,

        SUM(successful_payment_flag)
            AS successful_payments,

        SUM(failed_payment_flag)
            AS failed_payments,

        COUNT(DISTINCT subscription_id) FILTER (
            WHERE failed_payment_flag = 1
        ) AS subscriptions_with_payment_failure,

        ROUND(
            SUM(successful_payment_value),
            2
        ) AS observed_successful_payment_value

    FROM vw_payment_fact

    GROUP BY plan_id
),


-- ------------------------------------------------------------
-- Outbound plan migrations
-- ------------------------------------------------------------

migration_out AS (

    SELECT

        old_sf.plan_id,

        COUNT(*) AS outbound_plan_changes

    FROM subscription_events AS se

    INNER JOIN vw_subscription_fact AS old_sf
        ON se.subscription_id = old_sf.subscription_id

    WHERE se.event_type = 'plan_changed'

    GROUP BY old_sf.plan_id
),


-- ------------------------------------------------------------
-- Inbound plan migrations
-- ------------------------------------------------------------

migration_in AS (

    SELECT

        new_sf.plan_id,

        COUNT(*) AS inbound_plan_changes

    FROM subscription_events AS se

    INNER JOIN vw_subscription_fact AS new_sf
        ON se.related_subscription_id = new_sf.subscription_id

    WHERE se.event_type = 'plan_changed'

    GROUP BY new_sf.plan_id
),


combined AS (

    SELECT

        pc.plan_id,
        pc.plan_name,
        pc.product_id,
        pc.product_name,
        pc.product_family,
        pc.billing_frequency,
        pc.unit_price,
        pc.currency,
        pc.plan_is_active,

        COALESCE(cp.active_subscribers, 0)
            AS active_subscribers,

        COALESCE(cp.active_subscription_records, 0)
            AS active_subscription_records,

        COALESCE(cp.current_mrr, 0)
            AS current_mrr,

        COALESCE(cp.current_arr_run_rate, 0)
            AS current_arr_run_rate,

        COALESCE(pp.payment_attempts, 0)
            AS payment_attempts,

        COALESCE(pp.successful_payments, 0)
            AS successful_payments,

        COALESCE(pp.failed_payments, 0)
            AS failed_payments,

        COALESCE(pp.subscriptions_with_payment_failure, 0)
            AS subscriptions_with_payment_failure,

        COALESCE(pp.observed_successful_payment_value, 0)
            AS observed_successful_payment_value,

        COALESCE(mo.outbound_plan_changes, 0)
            AS outbound_plan_changes,

        COALESCE(mi.inbound_plan_changes, 0)
            AS inbound_plan_changes

    FROM plan_catalogue AS pc

    LEFT JOIN current_plan AS cp
        ON pc.plan_id = cp.plan_id

    LEFT JOIN payment_performance AS pp
        ON pc.plan_id = pp.plan_id

    LEFT JOIN migration_out AS mo
        ON pc.plan_id = mo.plan_id

    LEFT JOIN migration_in AS mi
        ON pc.plan_id = mi.plan_id
)


SELECT

    plan_id,
    plan_name,
    product_id,
    product_name,
    product_family,
    billing_frequency,

    unit_price,
    currency,
    plan_is_active,


    -- ========================================================
    -- Current portfolio
    -- ========================================================

    active_subscribers,

    active_subscription_records,

    current_mrr,

    current_arr_run_rate,


    ROUND(
        (
            active_subscribers::numeric
            /
            NULLIF(
                SUM(active_subscribers) OVER (),
                0
            )
        ) * 100,
        2
    ) AS active_subscriber_share_pct,


    ROUND(
        (
            current_mrr
            /
            NULLIF(
                SUM(current_mrr) OVER (),
                0
            )
        ) * 100,
        2
    ) AS mrr_share_pct,


    CASE
        WHEN active_subscribers > 0
        THEN ROUND(
            current_mrr
            /
            active_subscribers,
            2
        )
        ELSE NULL
    END AS mrr_per_active_subscriber,


    -- ========================================================
    -- Historical payment economics
    -- ========================================================

    payment_attempts,

    successful_payments,

    failed_payments,

    subscriptions_with_payment_failure,


    CASE
        WHEN payment_attempts > 0
        THEN ROUND(
            (
                failed_payments::numeric
                /
                payment_attempts
            ) * 100,
            2
        )
        ELSE NULL
    END AS payment_failure_rate_pct,


    observed_successful_payment_value,


    ROUND(
        (
            observed_successful_payment_value
            /
            NULLIF(
                SUM(observed_successful_payment_value)
                OVER (),
                0
            )
        ) * 100,
        2
    ) AS payment_value_share_pct,


    -- ========================================================
    -- Plan migration
    -- ========================================================

    inbound_plan_changes,

    outbound_plan_changes,

    inbound_plan_changes
        - outbound_plan_changes
        AS net_plan_migration

FROM combined

ORDER BY
    current_mrr DESC,
    active_subscribers DESC,
    plan_id;

-- ============================================================
-- MART 05: ENTERPRISE ACCOUNTS
--
-- Grain:
-- One row per organisation.
--
-- Powers:
-- Enterprise Performance dashboard.
--
-- Includes:
-- account status
-- subscription history
-- current seats
-- penetration
-- current MRR
-- historical payment value
-- payment health
-- enterprise growth opportunity
-- ============================================================

DROP VIEW IF EXISTS mart_enterprise_accounts;


CREATE VIEW mart_enterprise_accounts AS


-- ------------------------------------------------------------
-- Latest reporting month
-- ------------------------------------------------------------

WITH latest_month AS (

    SELECT MAX(month_start) AS month_start
    FROM vw_recurring_revenue_fact
),


-- ------------------------------------------------------------
-- Current recurring economics by organisation
-- ------------------------------------------------------------

current_mrr AS (

    SELECT

        sf.organisation_id,

        ROUND(
            SUM(rrf.normalized_mrr),
            2
        ) AS current_mrr,

        ROUND(
            SUM(rrf.annualized_recurring_revenue),
            2
        ) AS current_arr_run_rate

    FROM vw_recurring_revenue_fact AS rrf

    INNER JOIN vw_subscription_fact AS sf
        ON rrf.subscription_id = sf.subscription_id

    CROSS JOIN latest_month AS lm

    WHERE rrf.month_start = lm.month_start
      AND sf.organisation_id IS NOT NULL

    GROUP BY sf.organisation_id
),


-- ------------------------------------------------------------
-- Current enterprise MRR ranking
-- ------------------------------------------------------------

ranked AS (

    SELECT

        organisation_id,
        current_mrr,

        ROW_NUMBER() OVER (
            ORDER BY current_mrr DESC
        ) AS current_mrr_rank,

        (
            current_mrr
            /
            NULLIF(
                SUM(current_mrr) OVER (),
                0
            )
        ) * 100 AS current_mrr_share_pct

    FROM current_mrr
),


-- ------------------------------------------------------------
-- Combine with validated organisation-performance view
-- ------------------------------------------------------------

combined AS (

    SELECT

        op.organisation_id,
        op.organisation_name,
        op.organisation_type,
        op.industry,
        op.organisation_size,
        op.account_status,

        op.ever_subscribed,
        op.current_subscriber,

        op.total_subscription_records,

        op.latest_plan_name,
        op.latest_billing_frequency,

        op.current_active_seats,
        op.current_seat_penetration_pct,

        op.total_payment_attempts,
        op.successful_payments,
        op.failed_payments,

        op.observed_successful_payment_value,

        COALESCE(cm.current_mrr, 0)
            AS current_mrr,

        COALESCE(cm.current_arr_run_rate, 0)
            AS current_arr_run_rate,

        r.current_mrr_rank,
        r.current_mrr_share_pct

    FROM vw_organisation_performance AS op

    LEFT JOIN current_mrr AS cm
        ON op.organisation_id = cm.organisation_id

    LEFT JOIN ranked AS r
        ON op.organisation_id = r.organisation_id
)


SELECT

    organisation_id,
    organisation_name,
    organisation_type,
    industry,
    organisation_size,
    account_status,


    -- ========================================================
    -- Relationship status
    -- ========================================================

    ever_subscribed,
    current_subscriber,


    CASE

        WHEN current_subscriber = TRUE
            THEN 'Current'

        WHEN ever_subscribed = TRUE
            AND current_subscriber = FALSE
            THEN 'Former'

        ELSE 'Never Subscribed'

    END AS relationship_status,


    total_subscription_records,

    latest_plan_name,
    latest_billing_frequency,


    -- ========================================================
    -- Seat economics
    -- ========================================================

    current_active_seats,

    current_seat_penetration_pct,


    CASE
        WHEN current_subscriber = TRUE
        THEN GREATEST(
            organisation_size
            - COALESCE(current_active_seats, 0),
            0
        )
        ELSE NULL
    END AS estimated_unpenetrated_population,


    -- ========================================================
    -- Current recurring economics
    -- ========================================================

    current_mrr,

    current_arr_run_rate,

    current_mrr_rank,

    ROUND(
        current_mrr_share_pct,
        2
    ) AS current_mrr_share_pct,


    -- ========================================================
    -- Historical payment economics
    -- ========================================================

    total_payment_attempts,
    successful_payments,
    failed_payments,


    CASE

        WHEN total_payment_attempts > 0

        THEN ROUND(
            (
                failed_payments::numeric
                /
                total_payment_attempts
            ) * 100,
            2
        )

        ELSE NULL

    END AS payment_failure_rate_pct,


    observed_successful_payment_value,


    -- ========================================================
    -- Opportunity classification
    -- ========================================================

    CASE

        WHEN current_subscriber = TRUE
             AND current_seat_penetration_pct < 10
            THEN 'High Expansion Opportunity'

        WHEN current_subscriber = TRUE
             AND current_seat_penetration_pct < 20
            THEN 'Expansion Opportunity'

        WHEN current_subscriber = TRUE
            THEN 'Protect / Retain'

        WHEN ever_subscribed = TRUE
            THEN 'Win Back'

        ELSE 'Acquire'

    END AS enterprise_opportunity_type


FROM combined

ORDER BY
    current_mrr DESC,
    organisation_name;

-- ============================================================
-- MART 06: PAYMENT HEALTH
--
-- Grain:
-- One row per payment attempt.
--
-- Powers:
-- Payment Health dashboard.
--
-- Includes:
-- payment outcome
-- payment method
-- failure reason
-- commercial segment
-- product / plan / billing frequency
-- failed-attempt value
-- past-due episode initiation
-- recovery status
-- time to recovery
--
-- Important:
-- failed_attempt_value is NOT automatically lost revenue.
-- A failed payment may subsequently recover.
-- ============================================================

DROP VIEW IF EXISTS mart_payment_health;


CREATE VIEW mart_payment_health AS


-- ------------------------------------------------------------
-- Past-due episode starts
--
-- triggering_payment_id identifies the failed payment that
-- initiated the past-due episode.
-- ------------------------------------------------------------

WITH past_due_starts AS (

    SELECT

        subscription_id,

        triggering_payment_id
            AS failed_payment_id,

        event_at
            AS past_due_started_at,

        ROW_NUMBER() OVER (
            PARTITION BY subscription_id
            ORDER BY event_at
        ) AS episode_number

    FROM subscription_events

    WHERE event_type = 'past_due_started'
),


-- ------------------------------------------------------------
-- Past-due resolutions
-- ------------------------------------------------------------

past_due_resolutions AS (

    SELECT

        subscription_id,

        triggering_payment_id
            AS resolution_payment_id,

        event_at
            AS past_due_resolved_at,

        ROW_NUMBER() OVER (
            PARTITION BY subscription_id
            ORDER BY event_at
        ) AS episode_number

    FROM subscription_events

    WHERE event_type = 'past_due_resolved'
),


-- ------------------------------------------------------------
-- Pair start and resolution events
-- ------------------------------------------------------------

past_due_episodes AS (

    SELECT

        s.subscription_id,
        s.failed_payment_id,
        s.past_due_started_at,

        r.resolution_payment_id,
        r.past_due_resolved_at,

        EXTRACT(
            EPOCH FROM (
                r.past_due_resolved_at
                - s.past_due_started_at
            )
        ) / 86400.0 AS days_to_resolution

    FROM past_due_starts AS s

    LEFT JOIN past_due_resolutions AS r
        ON s.subscription_id = r.subscription_id
       AND s.episode_number = r.episode_number
)


SELECT

    -- ========================================================
    -- Payment attempt identity
    -- ========================================================

    pf.payment_id,
    pf.subscription_id,

    pf.payment_attempted_at,

    pf.payment_month::date
        AS payment_month,


    -- ========================================================
    -- Subscriber / commercial context
    -- ========================================================

    sf.subscriber_type,

    sf.customer_id,
    sf.organisation_id,


    CASE

        WHEN sf.subscriber_type = 'organisation'
            THEN 'Enterprise'

        ELSE 'Individual'

    END AS commercial_segment,


    sf.product_family,
    sf.product_name,

    sf.plan_id,
    sf.plan_name,

    sf.billing_frequency,


    -- ========================================================
    -- Payment economics
    -- ========================================================

    pf.amount,
    pf.currency,

    pf.payment_method,
    pf.payment_status,
    pf.failure_reason,

    pf.successful_payment_flag,
    pf.failed_payment_flag,

    pf.successful_payment_value,


    CASE

        WHEN pf.failed_payment_flag = 1
            THEN pf.amount

        ELSE 0

    END AS failed_attempt_value,


    -- ========================================================
    -- Past-due recovery
    -- ========================================================

    CASE

        WHEN pde.failed_payment_id IS NOT NULL
            THEN TRUE

        ELSE FALSE

    END AS started_past_due_episode,


    pde.past_due_started_at,

    pde.past_due_resolved_at,


    CASE

        WHEN pde.failed_payment_id IS NULL
            THEN NULL

        WHEN pde.past_due_resolved_at IS NOT NULL
            THEN TRUE

        ELSE FALSE

    END AS past_due_recovered,


    CASE

        WHEN pde.past_due_resolved_at IS NOT NULL

        THEN ROUND(
            pde.days_to_resolution::numeric,
            2
        )

        ELSE NULL

    END AS days_to_past_due_resolution


FROM vw_payment_fact AS pf

INNER JOIN vw_subscription_fact AS sf
    ON pf.subscription_id = sf.subscription_id

LEFT JOIN past_due_episodes AS pde
    ON pf.payment_id = pde.failed_payment_id

ORDER BY
    pf.payment_attempted_at,
    pf.payment_id;