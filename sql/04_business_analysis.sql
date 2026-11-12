-- ============================================================
-- DAILYPULSE MEDIA
-- BUSINESS ANALYSIS
--
-- ANALYSIS 01: EXECUTIVE HEALTH
--
-- Objective:
-- Establish the headline operating position of the subscription
-- business across subscriber growth, recurring revenue,
-- payment value and payment health.
-- ============================================================


-- ============================================================
-- 01A. LATEST EXECUTIVE SNAPSHOT
--
-- Compares the latest reporting month with the previous month.
-- ============================================================

WITH recurring_revenue AS (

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


executive_monthly AS (

    SELECT

        msm.month_start,

        msm.active_subscribers,
        msm.first_time_paid_subscribers,
        msm.subscription_records_ended,
        msm.reactivations,

        msm.payment_attempts,
        msm.successful_payments,
        msm.failed_payments,
        msm.payment_failure_rate_pct,

        msm.successful_payment_value,
        msm.individual_successful_payment_value,
        msm.organisation_successful_payment_value,

        rr.mrr,
        rr.arr_run_rate,
        rr.individual_mrr,
        rr.organisation_mrr

    FROM vw_monthly_subscription_metrics AS msm

    INNER JOIN recurring_revenue AS rr
        ON msm.month_start = rr.month_start
),


with_previous_month AS (

    SELECT

        *,

        LAG(active_subscribers) OVER (
            ORDER BY month_start
        ) AS previous_active_subscribers,

        LAG(mrr) OVER (
            ORDER BY month_start
        ) AS previous_mrr,

        LAG(successful_payment_value) OVER (
            ORDER BY month_start
        ) AS previous_payment_value

    FROM executive_monthly
)


SELECT

    month_start,

    active_subscribers,

    active_subscribers
        - previous_active_subscribers
        AS net_active_subscriber_change,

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


    first_time_paid_subscribers,
    subscription_records_ended,
    reactivations,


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


    successful_payment_value,

    ROUND(
        (
            (
                successful_payment_value
                - previous_payment_value
            )
            /
            NULLIF(
                previous_payment_value,
                0
            )
        ) * 100,
        2
    ) AS payment_value_growth_pct,


    payment_attempts,
    failed_payments,
    payment_failure_rate_pct


FROM with_previous_month

ORDER BY month_start DESC

LIMIT 1;



-- ============================================================
-- 01B. FULL PERIOD EXECUTIVE SUMMARY
--
-- Describes overall growth between the first and latest month.
-- ============================================================

WITH recurring_revenue AS (

    SELECT
        month_start,

        ROUND(
            SUM(normalized_mrr),
            2
        ) AS mrr

    FROM vw_recurring_revenue_fact

    GROUP BY month_start
),


monthly AS (

    SELECT

        msm.month_start,
        msm.active_subscribers,
        msm.first_time_paid_subscribers,
        msm.subscription_records_ended,
        msm.renewals,
        msm.reactivations,
        msm.payment_attempts,
        msm.failed_payments,
        msm.successful_payment_value,

        rr.mrr

    FROM vw_monthly_subscription_metrics AS msm

    INNER JOIN recurring_revenue AS rr
        ON msm.month_start = rr.month_start
),


period_bounds AS (

    SELECT
        MIN(month_start) AS first_month,
        MAX(month_start) AS latest_month
    FROM monthly
)


SELECT

    pb.first_month,
    pb.latest_month,


    (
        SELECT active_subscribers
        FROM monthly
        WHERE month_start = pb.first_month
    ) AS starting_active_subscribers,


    (
        SELECT active_subscribers
        FROM monthly
        WHERE month_start = pb.latest_month
    ) AS ending_active_subscribers,


    ROUND(
        (
            (
                (
                    SELECT active_subscribers
                    FROM monthly
                    WHERE month_start = pb.latest_month
                )
                -
                (
                    SELECT active_subscribers
                    FROM monthly
                    WHERE month_start = pb.first_month
                )
            )::numeric

            /

            NULLIF(
                (
                    SELECT active_subscribers
                    FROM monthly
                    WHERE month_start = pb.first_month
                ),
                0
            )
        ) * 100,
        2
    ) AS active_subscriber_growth_pct,


    (
        SELECT mrr
        FROM monthly
        WHERE month_start = pb.first_month
    ) AS starting_mrr,


    (
        SELECT mrr
        FROM monthly
        WHERE month_start = pb.latest_month
    ) AS ending_mrr,


    ROUND(
        (
            (
                (
                    SELECT mrr
                    FROM monthly
                    WHERE month_start = pb.latest_month
                )
                -
                (
                    SELECT mrr
                    FROM monthly
                    WHERE month_start = pb.first_month
                )
            )

            /

            NULLIF(
                (
                    SELECT mrr
                    FROM monthly
                    WHERE month_start = pb.first_month
                ),
                0
            )
        ) * 100,
        2
    ) AS mrr_growth_pct,


    SUM(first_time_paid_subscribers)
        AS total_first_time_paid_subscribers,

    SUM(subscription_records_ended)
        AS total_subscription_records_ended,

    SUM(renewals)
        AS total_renewals,

    SUM(reactivations)
        AS total_reactivations,


    ROUND(
        SUM(successful_payment_value),
        2
    ) AS total_successful_payment_value,


    ROUND(
        (
            SUM(failed_payments)::numeric
            /
            NULLIF(
                SUM(payment_attempts),
                0
            )
        ) * 100,
        2
    ) AS overall_payment_failure_rate_pct


FROM monthly

CROSS JOIN period_bounds AS pb

GROUP BY
    pb.first_month,
    pb.latest_month;



-- ============================================================
-- 01C. EXECUTIVE MONTHLY TREND
--
-- This will later feed the Executive Overview dashboard.
-- ============================================================

WITH recurring_revenue AS (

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
)


SELECT

    msm.month_start,

    msm.active_subscribers,

    msm.first_time_paid_subscribers,

    msm.subscription_records_ended,

    msm.reactivations,

    rr.mrr,

    rr.arr_run_rate,

    rr.individual_mrr,

    rr.organisation_mrr,

    msm.successful_payment_value,

    msm.payment_failure_rate_pct


FROM vw_monthly_subscription_metrics AS msm

INNER JOIN recurring_revenue AS rr
    ON msm.month_start = rr.month_start

ORDER BY msm.month_start;

-- ============================================================
-- ANALYSIS 02: ACQUISITION & CONVERSION
--
-- Objective:
-- Evaluate acquisition channels across funnel volume,
-- conversion quality, downstream subscriber status and
-- observed commercial value.
--
-- Attribution:
-- First-touch attribution.
-- Each customer is assigned to their earliest recorded channel.
-- ============================================================


-- ============================================================
-- 02A. ACQUISITION FUNNEL BY CHANNEL
-- ============================================================

SELECT

    channel,

    total_touchpoints,
    unique_touched_customers,

    first_touch_customers,
    first_touch_customer_share_pct,

    trial_customers,
    trial_rate_pct,

    converted_trial_customers,
    trial_conversion_rate_pct,

    paid_subscribers,
    paid_conversion_rate_pct,

    current_subscribers,
    current_share_of_paid_pct

FROM vw_acquisition_performance

ORDER BY
    paid_subscribers DESC,
    channel;



-- ============================================================
-- 02B. DOWNSTREAM COMMERCIAL QUALITY
--
-- observed_successful_payment_value =
-- historical successful payment value generated by customers
-- attributed to that first-touch channel.
--
-- It is NOT predicted lifetime value.
-- ============================================================

SELECT

    channel,

    first_touch_customers,
    paid_subscribers,
    current_subscribers,

    observed_successful_payment_value,

    avg_payment_value_per_paid_subscriber,

    channel_attributed_cost,

    cost_per_paid_subscriber,

    payment_value_to_cost_ratio,

    customers_with_payment_failure,

    reactivated_customers

FROM vw_acquisition_performance

ORDER BY
    observed_successful_payment_value DESC,
    channel;



-- ============================================================
-- 02C. CHANNEL CONTRIBUTION SHARE
--
-- Compare a channel's share of acquired paid subscribers
-- against its share of observed payment value.
--
-- A positive value_share_minus_paid_share_pp means the
-- channel contributes a larger share of value than its share
-- of paid subscribers.
-- ============================================================

WITH totals AS (

    SELECT

        SUM(paid_subscribers)
            AS total_paid_subscribers,

        SUM(current_subscribers)
            AS total_current_subscribers,

        SUM(observed_successful_payment_value)
            AS total_payment_value,

        SUM(channel_attributed_cost)
            AS total_attributed_cost

    FROM vw_acquisition_performance
),


channel_shares AS (

    SELECT

        ap.channel,

        ap.first_touch_customer_share_pct,

        ap.paid_subscribers,

        ap.current_subscribers,

        ap.observed_successful_payment_value,

        ap.channel_attributed_cost,


        ROUND(
            (
                ap.paid_subscribers::numeric
                /
                NULLIF(t.total_paid_subscribers, 0)
            ) * 100,
            2
        ) AS paid_subscriber_share_pct,


        ROUND(
            (
                ap.current_subscribers::numeric
                /
                NULLIF(t.total_current_subscribers, 0)
            ) * 100,
            2
        ) AS current_subscriber_share_pct,


        ROUND(
            (
                ap.observed_successful_payment_value
                /
                NULLIF(t.total_payment_value, 0)
            ) * 100,
            2
        ) AS payment_value_share_pct,


        ROUND(
            (
                ap.channel_attributed_cost
                /
                NULLIF(t.total_attributed_cost, 0)
            ) * 100,
            2
        ) AS attributed_cost_share_pct

    FROM vw_acquisition_performance AS ap

    CROSS JOIN totals AS t
)


SELECT

    *,

    ROUND(
        payment_value_share_pct
        - paid_subscriber_share_pct,
        2
    ) AS value_share_minus_paid_share_pp

FROM channel_shares

ORDER BY
    payment_value_share_pct DESC;



-- ============================================================
-- 02D. COST-BEARING CHANNEL EFFICIENCY
--
-- Focus only on channels for which the simulation contains
-- recorded marketing cost.
--
-- Zero-cost channels are excluded because a recorded cost of
-- zero should not automatically be interpreted as economically
-- free acquisition.
-- ============================================================

SELECT

    channel,

    channel_attributed_cost,

    first_touch_customers,

    paid_subscribers,

    paid_conversion_rate_pct,

    current_subscribers,

    observed_successful_payment_value,

    avg_payment_value_per_paid_subscriber,

    cost_per_paid_subscriber,

    payment_value_to_cost_ratio

FROM vw_acquisition_performance

WHERE channel_attributed_cost > 0

ORDER BY
    cost_per_paid_subscriber ASC,
    payment_value_to_cost_ratio DESC;

-- ============================================================
-- ANALYSIS 03: SUBSCRIBER GROWTH & RETENTION
--
-- Objective:
-- Understand how the active subscriber base changes over time,
-- quantify month-to-month retention/churn, and compare the
-- retention quality of acquisition cohorts.
-- ============================================================


-- ============================================================
-- 03A. MONTH-TO-MONTH SUBSCRIBER MOVEMENT
--
-- A subscriber is:
--
-- Retained = active at both previous and current month-end
-- Added    = active now, but not active previous month-end
-- Lost     = active previously, but not active now
--
-- Churn rate =
-- lost subscribers / previous month active subscribers
--
-- This is more reliable than treating every subscription end
-- record as customer churn because plan changes can end one
-- subscription record without losing the subscriber.
-- ============================================================

WITH active_members AS (

    SELECT DISTINCT
        month_start,
        subscriber_key

    FROM vw_recurring_revenue_fact
),


months AS (

    SELECT DISTINCT
        month_start,

        LAG(month_start) OVER (
            ORDER BY month_start
        ) AS previous_month

    FROM active_members
),


movement AS (

    SELECT

        m.month_start,
        m.previous_month,


        (
            SELECT COUNT(*)
            FROM active_members AS p
            WHERE p.month_start = m.previous_month
        ) AS previous_active_subscribers,


        (
            SELECT COUNT(*)
            FROM active_members AS c
            WHERE c.month_start = m.month_start
        ) AS current_active_subscribers,


        (
            SELECT COUNT(*)

            FROM active_members AS c

            INNER JOIN active_members AS p
                ON c.subscriber_key = p.subscriber_key

            WHERE c.month_start = m.month_start
              AND p.month_start = m.previous_month
        ) AS retained_subscribers


    FROM months AS m

    WHERE m.previous_month IS NOT NULL
)


SELECT

    mv.month_start,

    mv.previous_active_subscribers,
    mv.current_active_subscribers,

    mv.retained_subscribers,


    mv.current_active_subscribers
        - mv.retained_subscribers
        AS added_active_subscribers,


    mv.previous_active_subscribers
        - mv.retained_subscribers
        AS lost_active_subscribers,


    mv.current_active_subscribers
        - mv.previous_active_subscribers
        AS net_active_subscriber_change,


    ROUND(
        (
            mv.retained_subscribers::numeric
            /
            NULLIF(
                mv.previous_active_subscribers,
                0
            )
        ) * 100,
        2
    ) AS month_end_retention_rate_pct,


    ROUND(
        (
            (
                mv.previous_active_subscribers
                - mv.retained_subscribers
            )::numeric
            /
            NULLIF(
                mv.previous_active_subscribers,
                0
            )
        ) * 100,
        2
    ) AS month_end_churn_rate_pct,


    msm.first_time_paid_subscribers,
    msm.reactivations

FROM movement AS mv

LEFT JOIN vw_monthly_subscription_metrics AS msm
    ON mv.month_start = msm.month_start

ORDER BY mv.month_start;



-- ============================================================
-- 03B. COHORT RETENTION CURVE
--
-- Compare cohorts at the same age:
--
-- M0  = acquisition month
-- M1  = one month after acquisition
-- M3  = three months after acquisition
-- M6  = six months after acquisition
-- M12 = twelve months after acquisition
--
-- Comparing cohorts at equal ages is much fairer than comparing
-- their current active rates because older cohorts have had more
-- time to churn.
-- ============================================================

WITH cohort_monthly AS (

    SELECT

        cohort_month,
        months_since_acquisition,

        SUM(cohort_size)
            AS cohort_size,

        SUM(active_subscribers)
            AS active_subscribers

    FROM vw_subscription_cohorts

    GROUP BY
        cohort_month,
        months_since_acquisition
)


SELECT

    cohort_month,


    SUM(cohort_size) FILTER (
        WHERE months_since_acquisition = 0
    ) AS original_cohort_size,


    ROUND(
        (
            SUM(active_subscribers) FILTER (
                WHERE months_since_acquisition = 0
            )::numeric

            /

            NULLIF(
                SUM(cohort_size) FILTER (
                    WHERE months_since_acquisition = 0
                ),
                0
            )
        ) * 100,
        2
    ) AS m0_active_rate_pct,


    ROUND(
        (
            SUM(active_subscribers) FILTER (
                WHERE months_since_acquisition = 1
            )::numeric

            /

            NULLIF(
                SUM(cohort_size) FILTER (
                    WHERE months_since_acquisition = 1
                ),
                0
            )
        ) * 100,
        2
    ) AS m1_active_rate_pct,


    ROUND(
        (
            SUM(active_subscribers) FILTER (
                WHERE months_since_acquisition = 3
            )::numeric

            /

            NULLIF(
                SUM(cohort_size) FILTER (
                    WHERE months_since_acquisition = 3
                ),
                0
            )
        ) * 100,
        2
    ) AS m3_active_rate_pct,


    ROUND(
        (
            SUM(active_subscribers) FILTER (
                WHERE months_since_acquisition = 6
            )::numeric

            /

            NULLIF(
                SUM(cohort_size) FILTER (
                    WHERE months_since_acquisition = 6
                ),
                0
            )
        ) * 100,
        2
    ) AS m6_active_rate_pct,


    ROUND(
        (
            SUM(active_subscribers) FILTER (
                WHERE months_since_acquisition = 12
            )::numeric

            /

            NULLIF(
                SUM(cohort_size) FILTER (
                    WHERE months_since_acquisition = 12
                ),
                0
            )
        ) * 100,
        2
    ) AS m12_active_rate_pct


FROM cohort_monthly

GROUP BY cohort_month

ORDER BY cohort_month;



-- ============================================================
-- 03C. RETENTION QUALITY BY STARTING SEGMENT
--
-- Compare subscribers at equal lifecycle horizons according to:
-- subscriber type
-- initial product family
-- initial billing frequency
--
-- M3 and M6 are used because enough cohorts have matured to
-- these horizons for meaningful comparison.
-- ============================================================

SELECT

    subscriber_type,
    initial_product_family,
    initial_billing_frequency,


    SUM(cohort_size) FILTER (
        WHERE months_since_acquisition = 3
    ) AS m3_eligible_subscribers,


    ROUND(
        (
            SUM(active_subscribers) FILTER (
                WHERE months_since_acquisition = 3
            )::numeric

            /

            NULLIF(
                SUM(cohort_size) FILTER (
                    WHERE months_since_acquisition = 3
                ),
                0
            )
        ) * 100,
        2
    ) AS m3_active_rate_pct,


    SUM(cohort_size) FILTER (
        WHERE months_since_acquisition = 6
    ) AS m6_eligible_subscribers,


    ROUND(
        (
            SUM(active_subscribers) FILTER (
                WHERE months_since_acquisition = 6
            )::numeric

            /

            NULLIF(
                SUM(cohort_size) FILTER (
                    WHERE months_since_acquisition = 6
                ),
                0
            )
        ) * 100,
        2
    ) AS m6_active_rate_pct


FROM vw_subscription_cohorts

GROUP BY
    subscriber_type,
    initial_product_family,
    initial_billing_frequency

ORDER BY
    subscriber_type,
    m6_active_rate_pct DESC NULLS LAST,
    m3_active_rate_pct DESC NULLS LAST;



-- ============================================================
-- 03D. SUBSCRIPTION END-REASON COMPOSITION
--
-- Important:
-- Subscription records ending due to plan changes should not be
-- interpreted as lost subscribers.
-- ============================================================

SELECT

    month_start,

    subscription_records_ended,

    voluntary_cancellation_ends,

    non_renewal_ends,

    plan_change_ends,


    voluntary_cancellation_ends
        + non_renewal_ends
        AS commercially_lost_subscription_records,


    ROUND(
        (
            (
                voluntary_cancellation_ends
                + non_renewal_ends
            )::numeric
            /
            NULLIF(
                subscription_records_ended,
                0
            )
        ) * 100,
        2
    ) AS commercial_loss_share_of_ends_pct,


    ROUND(
        (
            plan_change_ends::numeric
            /
            NULLIF(
                subscription_records_ended,
                0
            )
        ) * 100,
        2
    ) AS plan_change_share_of_ends_pct


FROM vw_monthly_subscription_metrics

ORDER BY month_start;

-- ============================================================
-- ANALYSIS 04: PRODUCT & PLAN PERFORMANCE
--
-- Objective:
-- Understand which products, plans and billing frequencies
-- drive subscriber scale, recurring revenue, payment value
-- and plan migration behaviour.
-- ============================================================


-- ============================================================
-- 04A. CURRENT PRODUCT PORTFOLIO
--
-- Latest month-end snapshot by product.
-- ============================================================

WITH latest_month AS (

    SELECT MAX(month_start) AS month_start
    FROM vw_recurring_revenue_fact
),


current_product AS (

    SELECT

        rrf.product_family,
        rrf.product_name,

        COUNT(DISTINCT rrf.subscriber_key)
            AS active_subscribers,

        COUNT(DISTINCT rrf.subscription_id)
            AS active_subscription_records,

        ROUND(
            SUM(rrf.normalized_mrr),
            2
        ) AS mrr,

        ROUND(
            SUM(rrf.annualized_recurring_revenue),
            2
        ) AS arr_run_rate

    FROM vw_recurring_revenue_fact AS rrf

    CROSS JOIN latest_month AS lm

    WHERE rrf.month_start = lm.month_start

    GROUP BY
        rrf.product_family,
        rrf.product_name
),


historical_value AS (

    SELECT

        product_family,
        product_name,

        COUNT(*) FILTER (
            WHERE payment_status = 'successful'
        ) AS successful_payments,

        ROUND(
            SUM(successful_payment_value),
            2
        ) AS observed_successful_payment_value

    FROM vw_payment_fact

    GROUP BY
        product_family,
        product_name
)


SELECT

    cp.product_family,
    cp.product_name,

    cp.active_subscribers,
    cp.active_subscription_records,

    cp.mrr,
    cp.arr_run_rate,

    hv.successful_payments,
    hv.observed_successful_payment_value,

    ROUND(
        (
            cp.mrr
            /
            NULLIF(
                SUM(cp.mrr) OVER (),
                0
            )
        ) * 100,
        2
    ) AS mrr_share_pct,

    ROUND(
        (
            cp.active_subscribers::numeric
            /
            NULLIF(
                SUM(cp.active_subscribers) OVER (),
                0
            )
        ) * 100,
        2
    ) AS active_subscriber_share_pct

FROM current_product AS cp

LEFT JOIN historical_value AS hv
    ON cp.product_name = hv.product_name

ORDER BY
    cp.mrr DESC;



-- ============================================================
-- 04B. BILLING FREQUENCY PERFORMANCE
--
-- Compare scale, recurring value and payment health by
-- Daily / Weekly / Monthly / Annual billing.
-- ============================================================

WITH latest_month AS (

    SELECT MAX(month_start) AS month_start
    FROM vw_recurring_revenue_fact
),


current_frequency AS (

    SELECT

        billing_frequency,

        COUNT(DISTINCT subscriber_key)
            AS active_subscribers,

        ROUND(
            SUM(normalized_mrr),
            2
        ) AS mrr

    FROM vw_recurring_revenue_fact

    WHERE month_start = (
        SELECT month_start
        FROM latest_month
    )

    GROUP BY billing_frequency
),


payment_frequency AS (

    SELECT

        billing_frequency,

        COUNT(*) AS payment_attempts,

        SUM(successful_payment_flag)
            AS successful_payments,

        SUM(failed_payment_flag)
            AS failed_payments,

        ROUND(
            SUM(successful_payment_value),
            2
        ) AS observed_successful_payment_value

    FROM vw_payment_fact

    GROUP BY billing_frequency
)


SELECT

    cf.billing_frequency,

    cf.active_subscribers,

    cf.mrr,

    ROUND(
        (
            cf.mrr
            /
            NULLIF(
                SUM(cf.mrr) OVER (),
                0
            )
        ) * 100,
        2
    ) AS mrr_share_pct,

    pf.payment_attempts,
    pf.successful_payments,
    pf.failed_payments,

    ROUND(
        (
            pf.failed_payments::numeric
            /
            NULLIF(
                pf.payment_attempts,
                0
            )
        ) * 100,
        2
    ) AS payment_failure_rate_pct,

    pf.observed_successful_payment_value

FROM current_frequency AS cf

LEFT JOIN payment_frequency AS pf
    ON cf.billing_frequency = pf.billing_frequency

ORDER BY cf.mrr DESC;



-- ============================================================
-- 04C. PLAN-LEVEL PERFORMANCE
--
-- Current active scale and MRR at the most granular commercial
-- plan level.
-- ============================================================

WITH latest_month AS (

    SELECT MAX(month_start) AS month_start
    FROM vw_recurring_revenue_fact
),


current_plan AS (

    SELECT

        plan_id,
        plan_name,
        product_name,
        product_family,
        billing_frequency,

        COUNT(DISTINCT subscriber_key)
            AS active_subscribers,

        COUNT(DISTINCT subscription_id)
            AS active_subscription_records,

        ROUND(
            SUM(normalized_mrr),
            2
        ) AS mrr

    FROM vw_recurring_revenue_fact

    WHERE month_start = (
        SELECT month_start
        FROM latest_month
    )

    GROUP BY
        plan_id,
        plan_name,
        product_name,
        product_family,
        billing_frequency
),


plan_payment_value AS (

    SELECT

        plan_id,

        ROUND(
            SUM(successful_payment_value),
            2
        ) AS observed_successful_payment_value

    FROM vw_payment_fact

    GROUP BY plan_id
)


SELECT

    cp.plan_id,
    cp.plan_name,
    cp.product_name,
    cp.product_family,
    cp.billing_frequency,

    cp.active_subscribers,
    cp.active_subscription_records,

    cp.mrr,

    ROUND(
        (
            cp.mrr
            /
            NULLIF(
                SUM(cp.mrr) OVER (),
                0
            )
        ) * 100,
        2
    ) AS mrr_share_pct,

    ppv.observed_successful_payment_value

FROM current_plan AS cp

LEFT JOIN plan_payment_value AS ppv
    ON cp.plan_id = ppv.plan_id

ORDER BY
    cp.mrr DESC,
    cp.active_subscribers DESC;



-- ============================================================
-- 04D. PLAN MIGRATION PATHS
--
-- A plan_changed event sits on the old subscription and
-- related_subscription_id points to the successor subscription.
-- ============================================================

SELECT

    old_sf.plan_name
        AS from_plan,

    old_sf.product_name
        AS from_product,

    old_sf.billing_frequency
        AS from_billing_frequency,

    new_sf.plan_name
        AS to_plan,

    new_sf.product_name
        AS to_product,

    new_sf.billing_frequency
        AS to_billing_frequency,

    COUNT(*)
        AS migration_events

FROM subscription_events AS se

INNER JOIN vw_subscription_fact AS old_sf
    ON se.subscription_id = old_sf.subscription_id

INNER JOIN vw_subscription_fact AS new_sf
    ON se.related_subscription_id = new_sf.subscription_id

WHERE se.event_type = 'plan_changed'

GROUP BY
    old_sf.plan_name,
    old_sf.product_name,
    old_sf.billing_frequency,
    new_sf.plan_name,
    new_sf.product_name,
    new_sf.billing_frequency

ORDER BY
    migration_events DESC,
    from_plan,
    to_plan;



-- ============================================================
-- 04E. PRODUCT-FAMILY MIGRATION SUMMARY
--
-- Distinguish movement within the same product family from
-- movement between Digital News and ePaper.
-- ============================================================

SELECT

    old_sf.product_family
        AS from_product_family,

    new_sf.product_family
        AS to_product_family,

    COUNT(*)
        AS migration_events,

    ROUND(
        (
            COUNT(*)::numeric
            /
            SUM(COUNT(*)) OVER ()
        ) * 100,
        2
    ) AS migration_share_pct

FROM subscription_events AS se

INNER JOIN vw_subscription_fact AS old_sf
    ON se.subscription_id = old_sf.subscription_id

INNER JOIN vw_subscription_fact AS new_sf
    ON se.related_subscription_id = new_sf.subscription_id

WHERE se.event_type = 'plan_changed'

GROUP BY
    old_sf.product_family,
    new_sf.product_family

ORDER BY migration_events DESC;

-- ============================================================
-- ANALYSIS 05: REVENUE ECONOMICS
--
-- Objective:
-- Understand the relationship between successful payment value,
-- recurring revenue run-rate and subscriber mix.
--
-- Important:
-- Successful payment value = cash successfully charged.
-- MRR = normalized monthly value of active subscriptions.
-- ARR run-rate = current MRR annualized.
-- ============================================================


-- ============================================================
-- 05A. CASH COLLECTION VS RECURRING REVENUE
--
-- Compare monthly successful payment value with MRR.
-- These metrics are economically related but should not be
-- expected to match because annual plans can create large
-- upfront payments.
-- ============================================================

WITH recurring_revenue AS (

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


monthly_economics AS (

    SELECT
        msm.month_start,
        msm.active_subscribers,

        msm.successful_payment_value,
        msm.individual_successful_payment_value,
        msm.organisation_successful_payment_value,

        rr.mrr,
        rr.arr_run_rate,
        rr.individual_mrr,
        rr.organisation_mrr

    FROM vw_monthly_subscription_metrics AS msm

    INNER JOIN recurring_revenue AS rr
        ON msm.month_start = rr.month_start
),


with_previous AS (

    SELECT
        *,

        LAG(successful_payment_value) OVER (
            ORDER BY month_start
        ) AS previous_payment_value,

        LAG(mrr) OVER (
            ORDER BY month_start
        ) AS previous_mrr

    FROM monthly_economics
)


SELECT
    month_start,
    active_subscribers,

    successful_payment_value,
    mrr,
    arr_run_rate,

    ROUND(
        successful_payment_value - mrr,
        2
    ) AS payment_value_minus_mrr,

    ROUND(
        successful_payment_value
        /
        NULLIF(mrr, 0),
        2
    ) AS payment_value_to_mrr_ratio,

    ROUND(
        (
            successful_payment_value
            - previous_payment_value
        )
        /
        NULLIF(previous_payment_value, 0)
        * 100,
        2
    ) AS payment_value_growth_pct,

    ROUND(
        (
            mrr - previous_mrr
        )
        /
        NULLIF(previous_mrr, 0)
        * 100,
        2
    ) AS mrr_growth_pct,

    individual_successful_payment_value,
    organisation_successful_payment_value,

    individual_mrr,
    organisation_mrr

FROM with_previous

ORDER BY month_start;



-- ============================================================
-- 05B. INDIVIDUAL VS ORGANISATION REVENUE MIX
--
-- Compare segment contribution to both:
-- 1. cash successfully charged
-- 2. recurring revenue run-rate
-- ============================================================

WITH recurring_revenue AS (

    SELECT
        month_start,

        SUM(normalized_mrr)
            AS total_mrr,

        SUM(normalized_mrr) FILTER (
            WHERE subscriber_type = 'individual'
        ) AS individual_mrr,

        SUM(normalized_mrr) FILTER (
            WHERE subscriber_type = 'organisation'
        ) AS organisation_mrr

    FROM vw_recurring_revenue_fact

    GROUP BY month_start
)


SELECT

    msm.month_start,

    msm.successful_payment_value,

    ROUND(
        (
            msm.individual_successful_payment_value
            /
            NULLIF(msm.successful_payment_value, 0)
        ) * 100,
        2
    ) AS individual_payment_value_share_pct,

    ROUND(
        (
            msm.organisation_successful_payment_value
            /
            NULLIF(msm.successful_payment_value, 0)
        ) * 100,
        2
    ) AS organisation_payment_value_share_pct,

    ROUND(rr.total_mrr, 2) AS mrr,

    ROUND(
        (
            rr.individual_mrr
            /
            NULLIF(rr.total_mrr, 0)
        ) * 100,
        2
    ) AS individual_mrr_share_pct,

    ROUND(
        (
            rr.organisation_mrr
            /
            NULLIF(rr.total_mrr, 0)
        ) * 100,
        2
    ) AS organisation_mrr_share_pct

FROM vw_monthly_subscription_metrics AS msm

INNER JOIN recurring_revenue AS rr
    ON msm.month_start = rr.month_start

ORDER BY msm.month_start;



-- ============================================================
-- 05C. HIGHEST CASH-COLLECTION MONTHS AND THEIR DRIVERS
--
-- Identify the five months with the highest successful payment
-- value and decompose them by subscriber type and billing term.
-- ============================================================

WITH monthly_payment_mix AS (

    SELECT

        payment_month::date AS month_start,

        ROUND(
            SUM(successful_payment_value),
            2
        ) AS successful_payment_value,

        ROUND(
            SUM(successful_payment_value) FILTER (
                WHERE subscriber_type = 'individual'
            ),
            2
        ) AS individual_payment_value,

        ROUND(
            SUM(successful_payment_value) FILTER (
                WHERE subscriber_type = 'organisation'
            ),
            2
        ) AS organisation_payment_value,

        ROUND(
            SUM(successful_payment_value) FILTER (
                WHERE billing_frequency = 'Daily'
            ),
            2
        ) AS daily_payment_value,

        ROUND(
            SUM(successful_payment_value) FILTER (
                WHERE billing_frequency = 'Weekly'
            ),
            2
        ) AS weekly_payment_value,

        ROUND(
            SUM(successful_payment_value) FILTER (
                WHERE billing_frequency = 'Monthly'
            ),
            2
        ) AS monthly_payment_value,

        ROUND(
            SUM(successful_payment_value) FILTER (
                WHERE billing_frequency = 'Annual'
            ),
            2
        ) AS annual_payment_value

    FROM vw_payment_fact

    GROUP BY payment_month::date
)


SELECT
    *
FROM monthly_payment_mix

ORDER BY successful_payment_value DESC

LIMIT 5;



-- ============================================================
-- 05D. MONTH-TO-MONTH CASH VS MRR VOLATILITY
--
-- Compare the variability of monthly percentage changes rather
-- than raw revenue levels.
--
-- This removes much of the distortion caused by the strong
-- upward trend in MRR.
-- ============================================================

WITH recurring_revenue AS (

    SELECT
        month_start,

        SUM(normalized_mrr)
            AS mrr

    FROM vw_recurring_revenue_fact

    GROUP BY month_start
),


monthly AS (

    SELECT
        msm.month_start,
        msm.successful_payment_value,
        rr.mrr,

        LAG(msm.successful_payment_value) OVER (
            ORDER BY msm.month_start
        ) AS previous_payment_value,

        LAG(rr.mrr) OVER (
            ORDER BY msm.month_start
        ) AS previous_mrr

    FROM vw_monthly_subscription_metrics AS msm

    INNER JOIN recurring_revenue AS rr
        ON msm.month_start = rr.month_start
),


growth_rates AS (

    SELECT

        month_start,

        (
            (
                successful_payment_value
                - previous_payment_value
            )
            /
            NULLIF(previous_payment_value, 0)
        ) * 100 AS payment_value_growth_pct,

        (
            (
                mrr
                - previous_mrr
            )
            /
            NULLIF(previous_mrr, 0)
        ) * 100 AS mrr_growth_pct

    FROM monthly

    WHERE previous_payment_value IS NOT NULL
      AND previous_mrr IS NOT NULL
)


SELECT

    ROUND(
        AVG(payment_value_growth_pct),
        2
    ) AS avg_payment_value_growth_pct,

    ROUND(
        STDDEV_SAMP(payment_value_growth_pct),
        2
    ) AS payment_value_growth_volatility_pp,

    ROUND(
        AVG(mrr_growth_pct),
        2
    ) AS avg_mrr_growth_pct,

    ROUND(
        STDDEV_SAMP(mrr_growth_pct),
        2
    ) AS mrr_growth_volatility_pp

FROM growth_rates;



-- ============================================================
-- 05E. MRR GROWTH CONTRIBUTION BY SUBSCRIBER TYPE
--
-- Determine whether individual or organisation subscriptions
-- have contributed most to recurring-revenue growth.
-- ============================================================

WITH monthly_segment_mrr AS (

    SELECT

        month_start,
        subscriber_type,

        ROUND(
            SUM(normalized_mrr),
            2
        ) AS mrr

    FROM vw_recurring_revenue_fact

    GROUP BY
        month_start,
        subscriber_type
),


bounds AS (

    SELECT
        MIN(month_start) AS first_month,
        MAX(month_start) AS latest_month
    FROM monthly_segment_mrr
)


SELECT

    msm.subscriber_type,

    MAX(msm.mrr) FILTER (
        WHERE msm.month_start = b.first_month
    ) AS starting_mrr,

    MAX(msm.mrr) FILTER (
        WHERE msm.month_start = b.latest_month
    ) AS ending_mrr,

    ROUND(
        MAX(msm.mrr) FILTER (
            WHERE msm.month_start = b.latest_month
        )
        -
        MAX(msm.mrr) FILTER (
            WHERE msm.month_start = b.first_month
        ),
        2
    ) AS absolute_mrr_growth,

    ROUND(
        (
            (
                MAX(msm.mrr) FILTER (
                    WHERE msm.month_start = b.latest_month
                )
                -
                MAX(msm.mrr) FILTER (
                    WHERE msm.month_start = b.first_month
                )
            )
            /
            NULLIF(
                MAX(msm.mrr) FILTER (
                    WHERE msm.month_start = b.first_month
                ),
                0
            )
        ) * 100,
        2
    ) AS mrr_growth_pct

FROM monthly_segment_mrr AS msm

CROSS JOIN bounds AS b

GROUP BY
    msm.subscriber_type,
    b.first_month,
    b.latest_month

ORDER BY absolute_mrr_growth DESC;

-- ============================================================
-- ANALYSIS 06: ENTERPRISE PERFORMANCE
--
-- Objective:
-- Understand enterprise scale, recurring value concentration,
-- seat penetration and remaining organisation whitespace.
-- ============================================================


-- ============================================================
-- 06A. ENTERPRISE PORTFOLIO SNAPSHOT
--
-- One executive snapshot of:
-- organisation penetration,
-- active enterprise accounts,
-- seats,
-- MRR,
-- historical payment value,
-- and payment health.
-- ============================================================

WITH latest_month AS (

    SELECT MAX(month_start) AS month_start
    FROM vw_recurring_revenue_fact
),


current_org_mrr AS (

    SELECT
        sf.organisation_id,

        ROUND(
            SUM(rrf.normalized_mrr),
            2
        ) AS current_mrr

    FROM vw_recurring_revenue_fact AS rrf

    INNER JOIN vw_subscription_fact AS sf
        ON rrf.subscription_id = sf.subscription_id

    CROSS JOIN latest_month AS lm

    WHERE rrf.month_start = lm.month_start
      AND sf.organisation_id IS NOT NULL

    GROUP BY sf.organisation_id
)


SELECT

    COUNT(*) AS total_organisations,

    COUNT(*) FILTER (
        WHERE op.ever_subscribed = TRUE
    ) AS ever_subscribed_organisations,

    COUNT(*) FILTER (
        WHERE op.current_subscriber = TRUE
    ) AS current_subscribing_organisations,

    COUNT(*) FILTER (
        WHERE op.ever_subscribed = FALSE
    ) AS never_subscribed_organisations,

    ROUND(
        (
            COUNT(*) FILTER (
                WHERE op.ever_subscribed = TRUE
            )::numeric
            /
            NULLIF(COUNT(*), 0)
        ) * 100,
        2
    ) AS organisation_conversion_pct,

    SUM(
        CASE
            WHEN op.current_subscriber = TRUE
            THEN COALESCE(op.current_active_seats, 0)
            ELSE 0
        END
    ) AS current_active_seats,

    ROUND(
        SUM(COALESCE(com.current_mrr, 0)),
        2
    ) AS current_enterprise_mrr,

    ROUND(
        SUM(COALESCE(com.current_mrr, 0)) * 12,
        2
    ) AS enterprise_arr_run_rate,

    ROUND(
        SUM(op.observed_successful_payment_value),
        2
    ) AS historical_successful_payment_value,

    SUM(op.total_payment_attempts)
        AS total_payment_attempts,

    SUM(op.failed_payments)
        AS failed_payments,

    ROUND(
        (
            SUM(op.failed_payments)::numeric
            /
            NULLIF(
                SUM(op.total_payment_attempts),
                0
            )
        ) * 100,
        2
    ) AS enterprise_payment_failure_rate_pct

FROM vw_organisation_performance AS op

LEFT JOIN current_org_mrr AS com
    ON op.organisation_id = com.organisation_id;



-- ============================================================
-- 06B. CURRENT ENTERPRISE ACCOUNT RANKING
--
-- Rank active organisations by current MRR.
--
-- Includes cumulative share so we can see how quickly
-- recurring value becomes concentrated in the largest accounts.
-- ============================================================

WITH latest_month AS (

    SELECT MAX(month_start) AS month_start
    FROM vw_recurring_revenue_fact
),


current_org_mrr AS (

    SELECT
        sf.organisation_id,

        SUM(rrf.normalized_mrr)
            AS current_mrr

    FROM vw_recurring_revenue_fact AS rrf

    INNER JOIN vw_subscription_fact AS sf
        ON rrf.subscription_id = sf.subscription_id

    CROSS JOIN latest_month AS lm

    WHERE rrf.month_start = lm.month_start
      AND sf.organisation_id IS NOT NULL

    GROUP BY sf.organisation_id
),


ranked AS (

    SELECT

        op.organisation_id,
        op.organisation_name,
        op.organisation_type,
        op.industry,
        op.organisation_size,

        op.latest_plan_name,
        op.latest_billing_frequency,

        op.current_active_seats,
        op.current_seat_penetration_pct,

        com.current_mrr,

        op.observed_successful_payment_value,

        ROW_NUMBER() OVER (
            ORDER BY com.current_mrr DESC
        ) AS current_mrr_rank,

        (
            com.current_mrr
            /
            SUM(com.current_mrr) OVER ()
        ) * 100 AS current_mrr_share_pct

    FROM current_org_mrr AS com

    INNER JOIN vw_organisation_performance AS op
        ON com.organisation_id = op.organisation_id
)


SELECT

    current_mrr_rank,

    organisation_id,
    organisation_name,
    organisation_type,
    industry,
    organisation_size,

    latest_plan_name,
    latest_billing_frequency,

    current_active_seats,
    current_seat_penetration_pct,

    ROUND(current_mrr, 2)
        AS current_mrr,

    ROUND(current_mrr_share_pct, 2)
        AS current_mrr_share_pct,

    ROUND(
        SUM(current_mrr_share_pct) OVER (
            ORDER BY current_mrr_rank
        ),
        2
    ) AS cumulative_mrr_share_pct,

    observed_successful_payment_value

FROM ranked

ORDER BY current_mrr_rank

LIMIT 15;



-- ============================================================
-- 06C. ENTERPRISE MRR CONCENTRATION
--
-- Quantify the share of current enterprise MRR controlled by
-- the largest accounts.
-- ============================================================

WITH latest_month AS (

    SELECT MAX(month_start) AS month_start
    FROM vw_recurring_revenue_fact
),


current_org_mrr AS (

    SELECT
        sf.organisation_id,

        SUM(rrf.normalized_mrr)
            AS current_mrr

    FROM vw_recurring_revenue_fact AS rrf

    INNER JOIN vw_subscription_fact AS sf
        ON rrf.subscription_id = sf.subscription_id

    CROSS JOIN latest_month AS lm

    WHERE rrf.month_start = lm.month_start
      AND sf.organisation_id IS NOT NULL

    GROUP BY sf.organisation_id
),


ranked AS (

    SELECT

        organisation_id,
        current_mrr,

        ROW_NUMBER() OVER (
            ORDER BY current_mrr DESC
        ) AS mrr_rank

    FROM current_org_mrr
),


totals AS (

    SELECT
        SUM(current_mrr) AS total_enterprise_mrr
    FROM ranked
)


SELECT

    COUNT(*) AS current_enterprise_accounts,

    ROUND(
        t.total_enterprise_mrr,
        2
    ) AS total_enterprise_mrr,

    ROUND(
        (
            SUM(r.current_mrr) FILTER (
                WHERE r.mrr_rank = 1
            )
            /
            t.total_enterprise_mrr
        ) * 100,
        2
    ) AS top_1_mrr_share_pct,

    ROUND(
        (
            SUM(r.current_mrr) FILTER (
                WHERE r.mrr_rank <= 5
            )
            /
            t.total_enterprise_mrr
        ) * 100,
        2
    ) AS top_5_mrr_share_pct,

    ROUND(
        (
            SUM(r.current_mrr) FILTER (
                WHERE r.mrr_rank <= 10
            )
            /
            t.total_enterprise_mrr
        ) * 100,
        2
    ) AS top_10_mrr_share_pct,

    ROUND(
        (
            SUM(r.current_mrr) FILTER (
                WHERE r.mrr_rank <= 20
            )
            /
            t.total_enterprise_mrr
        ) * 100,
        2
    ) AS top_20_mrr_share_pct

FROM ranked AS r

CROSS JOIN totals AS t

GROUP BY t.total_enterprise_mrr;



-- ============================================================
-- 06D. SEAT PENETRATION BY ORGANISATION TYPE
--
-- Weighted seat penetration =
-- total subscribed seats / total employees or members represented
-- by current subscribing organisations.
--
-- This avoids giving a tiny organisation the same weighting as
-- a university with thousands of potential seats.
-- ============================================================

WITH latest_month AS (

    SELECT MAX(month_start) AS month_start
    FROM vw_recurring_revenue_fact
),


current_org_mrr AS (

    SELECT
        sf.organisation_id,

        SUM(rrf.normalized_mrr)
            AS current_mrr

    FROM vw_recurring_revenue_fact AS rrf

    INNER JOIN vw_subscription_fact AS sf
        ON rrf.subscription_id = sf.subscription_id

    CROSS JOIN latest_month AS lm

    WHERE rrf.month_start = lm.month_start
      AND sf.organisation_id IS NOT NULL

    GROUP BY sf.organisation_id
)


SELECT

    op.organisation_type,

    COUNT(*) FILTER (
        WHERE op.current_subscriber = TRUE
    ) AS current_subscribing_accounts,

    SUM(
        CASE
            WHEN op.current_subscriber = TRUE
            THEN op.organisation_size
            ELSE 0
        END
    ) AS represented_organisation_population,

    SUM(
        CASE
            WHEN op.current_subscriber = TRUE
            THEN COALESCE(op.current_active_seats, 0)
            ELSE 0
        END
    ) AS current_active_seats,

    ROUND(
        (
            SUM(
                CASE
                    WHEN op.current_subscriber = TRUE
                    THEN COALESCE(op.current_active_seats, 0)
                    ELSE 0
                END
            )::numeric
            /
            NULLIF(
                SUM(
                    CASE
                        WHEN op.current_subscriber = TRUE
                        THEN op.organisation_size
                        ELSE 0
                    END
                ),
                0
            )
        ) * 100,
        2
    ) AS weighted_seat_penetration_pct,

    ROUND(
        AVG(op.current_seat_penetration_pct) FILTER (
            WHERE op.current_subscriber = TRUE
        ),
        2
    ) AS avg_account_seat_penetration_pct,

    ROUND(
        SUM(COALESCE(com.current_mrr, 0)),
        2
    ) AS current_mrr

FROM vw_organisation_performance AS op

LEFT JOIN current_org_mrr AS com
    ON op.organisation_id = com.organisation_id

GROUP BY op.organisation_type

ORDER BY current_mrr DESC;



-- ============================================================
-- 06E. ENTERPRISE WHITESPACE BY ORGANISATION TYPE
--
-- Show how much of the organisation universe has:
-- - ever subscribed
-- - is currently subscribed
-- - has never subscribed
--
-- Organisation population is included as an opportunity signal,
-- NOT as a formal TAM estimate.
-- ============================================================

SELECT

    organisation_type,

    COUNT(*) AS total_organisations,

    COUNT(*) FILTER (
        WHERE ever_subscribed = TRUE
    ) AS ever_subscribed_organisations,

    COUNT(*) FILTER (
        WHERE current_subscriber = TRUE
    ) AS current_subscribing_organisations,

    COUNT(*) FILTER (
        WHERE ever_subscribed = FALSE
    ) AS never_subscribed_organisations,

    COUNT(*) FILTER (
        WHERE ever_subscribed = TRUE
          AND current_subscriber = FALSE
    ) AS former_subscribing_organisations,

    ROUND(
        (
            COUNT(*) FILTER (
                WHERE ever_subscribed = TRUE
            )::numeric
            /
            NULLIF(COUNT(*), 0)
        ) * 100,
        2
    ) AS ever_subscribed_penetration_pct,

    ROUND(
        (
            COUNT(*) FILTER (
                WHERE current_subscriber = TRUE
            )::numeric
            /
            NULLIF(COUNT(*), 0)
        ) * 100,
        2
    ) AS current_account_penetration_pct,

    SUM(organisation_size)
        AS total_organisation_population,

    SUM(organisation_size) FILTER (
        WHERE ever_subscribed = FALSE
    ) AS never_subscribed_organisation_population,

    SUM(organisation_size) FILTER (
        WHERE ever_subscribed = TRUE
          AND current_subscriber = FALSE
    ) AS former_subscriber_organisation_population

FROM vw_organisation_performance

GROUP BY organisation_type

ORDER BY total_organisations DESC;

-- ============================================================
-- ANALYSIS 07: PAYMENT HEALTH
--
-- Objective:
-- Understand payment success, failure concentration, failure
-- causes and recovery from past-due states.
--
-- Important:
-- A failed payment attempt is payment friction, not necessarily
-- lost revenue. A subscriber may subsequently recover.
-- ============================================================


-- ============================================================
-- 07A. MONTHLY PAYMENT HEALTH TREND
--
-- Tracks payment success/failure and the number of subscriptions
-- experiencing payment friction each month.
--
-- failed_attempt_value is NOT lost revenue; it is the value
-- attached to failed attempts before any later recovery.
-- ============================================================

SELECT

    payment_month::date AS month_start,

    COUNT(*) AS payment_attempts,

    SUM(successful_payment_flag)
        AS successful_payments,

    SUM(failed_payment_flag)
        AS failed_payments,

    ROUND(
        (
            SUM(failed_payment_flag)::numeric
            /
            NULLIF(COUNT(*), 0)
        ) * 100,
        2
    ) AS payment_failure_rate_pct,

    COUNT(DISTINCT subscription_id) FILTER (
        WHERE failed_payment_flag = 1
    ) AS subscriptions_with_payment_failure,

    ROUND(
        SUM(
            CASE
                WHEN failed_payment_flag = 1
                THEN amount
                ELSE 0
            END
        ),
        2
    ) AS failed_attempt_value,

    ROUND(
        SUM(successful_payment_value),
        2
    ) AS successful_payment_value

FROM vw_payment_fact

GROUP BY payment_month::date

ORDER BY month_start;



-- ============================================================
-- 07B. PAYMENT METHOD PERFORMANCE
--
-- Compare payment methods by volume, value and failure rate.
-- ============================================================

SELECT

    payment_method,

    COUNT(*) AS payment_attempts,

    SUM(successful_payment_flag)
        AS successful_payments,

    SUM(failed_payment_flag)
        AS failed_payments,

    ROUND(
        (
            SUM(failed_payment_flag)::numeric
            /
            NULLIF(COUNT(*), 0)
        ) * 100,
        2
    ) AS payment_failure_rate_pct,

    COUNT(DISTINCT subscription_id)
        AS subscriptions_using_method,

    COUNT(DISTINCT subscription_id) FILTER (
        WHERE failed_payment_flag = 1
    ) AS subscriptions_with_failure,

    ROUND(
        SUM(successful_payment_value),
        2
    ) AS successful_payment_value,

    ROUND(
        (
            SUM(successful_payment_value)
            /
            NULLIF(
                SUM(SUM(successful_payment_value)) OVER (),
                0
            )
        ) * 100,
        2
    ) AS successful_payment_value_share_pct

FROM vw_payment_fact

GROUP BY payment_method

ORDER BY successful_payment_value DESC;



-- ============================================================
-- 07C. PAYMENT FAILURE REASONS
--
-- Identify the most common causes of failed attempts.
--
-- failed_attempt_value is exposure at the point of failure,
-- not final revenue loss.
-- ============================================================

WITH failures AS (

    SELECT *
    FROM vw_payment_fact
    WHERE failed_payment_flag = 1
)


SELECT

    failure_reason,

    COUNT(*) AS failed_attempts,

    ROUND(
        (
            COUNT(*)::numeric
            /
            NULLIF(
                SUM(COUNT(*)) OVER (),
                0
            )
        ) * 100,
        2
    ) AS share_of_failed_attempts_pct,

    COUNT(DISTINCT subscription_id)
        AS affected_subscriptions,

    ROUND(
        SUM(amount),
        2
    ) AS failed_attempt_value,

    ROUND(
        AVG(amount),
        2
    ) AS avg_failed_attempt_value

FROM failures

GROUP BY failure_reason

ORDER BY failed_attempts DESC;



-- ============================================================
-- 07D. PAYMENT FRICTION BY COMMERCIAL SEGMENT
--
-- Compare subscriber type, product and billing frequency.
--
-- This helps distinguish whether friction is concentrated in
-- particular consumer products or payment commitments.
-- ============================================================

SELECT

    subscriber_type,
    product_name,
    billing_frequency,

    COUNT(*) AS payment_attempts,

    SUM(successful_payment_flag)
        AS successful_payments,

    SUM(failed_payment_flag)
        AS failed_payments,

    ROUND(
        (
            SUM(failed_payment_flag)::numeric
            /
            NULLIF(COUNT(*), 0)
        ) * 100,
        2
    ) AS payment_failure_rate_pct,

    COUNT(DISTINCT subscription_id)
        AS subscriptions_with_payment_activity,

    COUNT(DISTINCT subscription_id) FILTER (
        WHERE failed_payment_flag = 1
    ) AS subscriptions_with_payment_failure,

    ROUND(
        SUM(successful_payment_value),
        2
    ) AS successful_payment_value

FROM vw_payment_fact

GROUP BY
    subscriber_type,
    product_name,
    billing_frequency

ORDER BY
    payment_failure_rate_pct DESC,
    payment_attempts DESC;



-- ============================================================
-- 07E. PAST-DUE RECOVERY
--
-- Match each past_due_started event with the corresponding
-- past_due_resolved event for the same subscription.
--
-- The generated lifecycle contains discrete past-due episodes,
-- so row numbers identify corresponding start/resolution pairs.
-- ============================================================

WITH past_due_starts AS (

    SELECT

        subscription_id,
        event_at AS past_due_started_at,

        ROW_NUMBER() OVER (
            PARTITION BY subscription_id
            ORDER BY event_at
        ) AS episode_number

    FROM subscription_events

    WHERE event_type = 'past_due_started'
),


past_due_resolutions AS (

    SELECT

        subscription_id,
        event_at AS past_due_resolved_at,

        ROW_NUMBER() OVER (
            PARTITION BY subscription_id
            ORDER BY event_at
        ) AS episode_number

    FROM subscription_events

    WHERE event_type = 'past_due_resolved'
),


episodes AS (

    SELECT

        s.subscription_id,
        s.episode_number,
        s.past_due_started_at,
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

    COUNT(*) AS past_due_episodes,

    COUNT(*) FILTER (
        WHERE past_due_resolved_at IS NOT NULL
    ) AS resolved_episodes,

    COUNT(*) FILTER (
        WHERE past_due_resolved_at IS NULL
    ) AS unresolved_episodes,

    ROUND(
        (
            COUNT(*) FILTER (
                WHERE past_due_resolved_at IS NOT NULL
            )::numeric
            /
            NULLIF(COUNT(*), 0)
        ) * 100,
        2
    ) AS past_due_recovery_rate_pct,

    ROUND(
        AVG(days_to_resolution) FILTER (
            WHERE past_due_resolved_at IS NOT NULL
        )::numeric,
        2
    ) AS avg_days_to_resolution,

    ROUND(
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (
            ORDER BY days_to_resolution
        ) FILTER (
            WHERE past_due_resolved_at IS NOT NULL
        )::numeric,
        2
    ) AS median_days_to_resolution,

    ROUND(
        MIN(days_to_resolution) FILTER (
            WHERE past_due_resolved_at IS NOT NULL
        )::numeric,
        2
    ) AS fastest_resolution_days,

    ROUND(
        MAX(days_to_resolution) FILTER (
            WHERE past_due_resolved_at IS NOT NULL
        )::numeric,
        2
    ) AS slowest_resolution_days

FROM episodes;



-- ============================================================
-- 07F. PAST-DUE RECOVERY BY SUBSCRIBER TYPE
--
-- Determine whether payment recovery differs materially
-- between individual and organisation subscriptions.
-- ============================================================

WITH past_due_starts AS (

    SELECT

        subscription_id,
        event_at AS past_due_started_at,

        ROW_NUMBER() OVER (
            PARTITION BY subscription_id
            ORDER BY event_at
        ) AS episode_number

    FROM subscription_events

    WHERE event_type = 'past_due_started'
),


past_due_resolutions AS (

    SELECT

        subscription_id,
        event_at AS past_due_resolved_at,

        ROW_NUMBER() OVER (
            PARTITION BY subscription_id
            ORDER BY event_at
        ) AS episode_number

    FROM subscription_events

    WHERE event_type = 'past_due_resolved'
),


episodes AS (

    SELECT

        s.subscription_id,
        sf.subscriber_type,

        s.past_due_started_at,
        r.past_due_resolved_at,

        EXTRACT(
            EPOCH FROM (
                r.past_due_resolved_at
                - s.past_due_started_at
            )
        ) / 86400.0 AS days_to_resolution

    FROM past_due_starts AS s

    INNER JOIN vw_subscription_fact AS sf
        ON s.subscription_id = sf.subscription_id

    LEFT JOIN past_due_resolutions AS r
        ON s.subscription_id = r.subscription_id
       AND s.episode_number = r.episode_number
)


SELECT

    subscriber_type,

    COUNT(*) AS past_due_episodes,

    COUNT(*) FILTER (
        WHERE past_due_resolved_at IS NOT NULL
    ) AS resolved_episodes,

    ROUND(
        (
            COUNT(*) FILTER (
                WHERE past_due_resolved_at IS NOT NULL
            )::numeric
            /
            NULLIF(COUNT(*), 0)
        ) * 100,
        2
    ) AS recovery_rate_pct,

    ROUND(
        AVG(days_to_resolution) FILTER (
            WHERE past_due_resolved_at IS NOT NULL
        )::numeric,
        2
    ) AS avg_days_to_resolution,

    ROUND(
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (
            ORDER BY days_to_resolution
        ) FILTER (
            WHERE past_due_resolved_at IS NOT NULL
        )::numeric,
        2
    ) AS median_days_to_resolution

FROM episodes

GROUP BY subscriber_type

ORDER BY past_due_episodes DESC;

-- ============================================================
-- ANALYSIS 08: REACTIVATION & LIFECYCLE BEHAVIOUR
--
-- Objective:
-- Understand cancellation intent, actual subscriber exits,
-- reactivation behaviour and the commercial quality of
-- returning subscriptions.
-- ============================================================


-- ============================================================
-- 08A. MONTHLY LIFECYCLE PRESSURE
--
-- Tracks cancellation intent, commercial exits, reactivation
-- and plan migration alongside the active subscriber base.
--
-- Cancellation-request rate uses month-end active subscribers
-- only as a consistent scale denominator. It is not churn.
-- ============================================================

SELECT

    month_start,

    active_subscribers,

    cancellation_requests,

    voluntary_cancellation_ends,
    non_renewal_ends,

    voluntary_cancellation_ends
        + non_renewal_ends
        AS commercial_exit_records,

    reactivations,
    plan_changes,

    ROUND(
        (
            cancellation_requests::numeric
            /
            NULLIF(active_subscribers, 0)
        ) * 100,
        2
    ) AS cancellation_requests_per_100_active,

    ROUND(
        (
            (
                voluntary_cancellation_ends
                + non_renewal_ends
            )::numeric
            /
            NULLIF(active_subscribers, 0)
        ) * 100,
        2
    ) AS commercial_exits_per_100_active

FROM vw_monthly_subscription_metrics

ORDER BY month_start;



-- ============================================================
-- 08B. CANCELLATION REQUEST OUTCOMES
--
-- One row per subscription that recorded cancellation intent.
--
-- This tests whether a cancellation request ultimately became:
-- - voluntary cancellation
-- - another type of end
-- - or no observed subscription end
--
-- Cancellation intent is therefore not automatically churn.
-- ============================================================

WITH cancellation_requests AS (

    SELECT

        subscription_id,

        MIN(event_at)
            AS first_cancellation_requested_at

    FROM subscription_events

    WHERE event_type = 'cancellation_requested'

    GROUP BY subscription_id
),


outcomes AS (

    SELECT

        cr.subscription_id,
        cr.first_cancellation_requested_at,

        sf.end_reason,

        MIN(se.event_at) FILTER (
            WHERE se.event_type = 'subscription_ended'
              AND se.event_at >= cr.first_cancellation_requested_at
        ) AS later_subscription_end_at

    FROM cancellation_requests AS cr

    INNER JOIN vw_subscription_fact AS sf
        ON cr.subscription_id = sf.subscription_id

    LEFT JOIN subscription_events AS se
        ON cr.subscription_id = se.subscription_id

    GROUP BY
        cr.subscription_id,
        cr.first_cancellation_requested_at,
        sf.end_reason
)


SELECT

    COUNT(*) AS subscriptions_with_cancellation_request,

    COUNT(*) FILTER (
        WHERE later_subscription_end_at IS NOT NULL
          AND end_reason = 'voluntary_cancel'
    ) AS ultimately_voluntary_cancelled,

    COUNT(*) FILTER (
        WHERE later_subscription_end_at IS NOT NULL
          AND end_reason = 'non_renewal'
    ) AS ultimately_non_renewed,

    COUNT(*) FILTER (
        WHERE later_subscription_end_at IS NOT NULL
          AND end_reason = 'plan_change'
    ) AS ultimately_plan_changed,

    COUNT(*) FILTER (
        WHERE later_subscription_end_at IS NULL
    ) AS no_later_end_observed,

    ROUND(
        (
            COUNT(*) FILTER (
                WHERE later_subscription_end_at IS NOT NULL
                  AND end_reason = 'voluntary_cancel'
            )::numeric
            /
            NULLIF(COUNT(*), 0)
        ) * 100,
        2
    ) AS voluntary_cancel_conversion_pct,

    ROUND(
        (
            COUNT(*) FILTER (
                WHERE later_subscription_end_at IS NULL
            )::numeric
            /
            NULLIF(COUNT(*), 0)
        ) * 100,
        2
    ) AS cancellation_request_no_end_pct

FROM outcomes;



-- ============================================================
-- 08C. REACTIVATION TIMING & RELATIONSHIP CONTINUITY
--
-- A reactivated event sits on the NEW subscription.
-- related_subscription_id identifies the previous subscription.
--
-- This measures how long subscribers stay away and whether they
-- return to the same plan/product/billing relationship.
-- ============================================================

WITH reactivations AS (

    SELECT

        se.subscription_id
            AS new_subscription_id,

        se.related_subscription_id
            AS previous_subscription_id,

        se.event_at
            AS reactivated_at

    FROM subscription_events AS se

    WHERE se.event_type = 'reactivated'
),


reactivation_detail AS (

    SELECT

        r.new_subscription_id,
        r.previous_subscription_id,
        r.reactivated_at,

        CASE
            WHEN old_sf.subscriber_type = 'individual'
                THEN 'customer:' || old_sf.customer_id
            WHEN old_sf.subscriber_type = 'organisation'
                THEN 'organisation:' || old_sf.organisation_id
        END AS subscriber_key,

        old_sf.end_reason
            AS previous_end_reason,

        old_sf.plan_name
            AS previous_plan,

        old_sf.product_name
            AS previous_product,

        old_sf.billing_frequency
            AS previous_billing_frequency,

        new_sf.plan_name
            AS new_plan,

        new_sf.product_name
            AS new_product,

        new_sf.billing_frequency
            AS new_billing_frequency,

        MAX(old_events.event_at) FILTER (
            WHERE old_events.event_type = 'subscription_ended'
              AND old_events.event_at <= r.reactivated_at
        ) AS previous_subscription_ended_at

    FROM reactivations AS r

    INNER JOIN vw_subscription_fact AS old_sf
        ON r.previous_subscription_id = old_sf.subscription_id

    INNER JOIN vw_subscription_fact AS new_sf
        ON r.new_subscription_id = new_sf.subscription_id

    LEFT JOIN subscription_events AS old_events
        ON r.previous_subscription_id = old_events.subscription_id

    GROUP BY
        r.new_subscription_id,
        r.previous_subscription_id,
        r.reactivated_at,
        old_sf.subscriber_type,
        old_sf.customer_id,
        old_sf.organisation_id,
        old_sf.end_reason,
        old_sf.plan_name,
        old_sf.product_name,
        old_sf.billing_frequency,
        new_sf.plan_name,
        new_sf.product_name,
        new_sf.billing_frequency
),


with_timing AS (

    SELECT
        *,

        EXTRACT(
            EPOCH FROM (
                reactivated_at
                - previous_subscription_ended_at
            )
        ) / 86400.0 AS days_to_reactivation

    FROM reactivation_detail
)


SELECT

    COUNT(*) AS reactivation_events,

    COUNT(DISTINCT subscriber_key)
        AS reactivated_subscribers,

    ROUND(
        AVG(days_to_reactivation)::numeric,
        2
    ) AS avg_days_to_reactivation,

    ROUND(
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (
            ORDER BY days_to_reactivation
        )::numeric,
        2
    ) AS median_days_to_reactivation,

    ROUND(
        MIN(days_to_reactivation)::numeric,
        2
    ) AS fastest_reactivation_days,

    ROUND(
        MAX(days_to_reactivation)::numeric,
        2
    ) AS slowest_reactivation_days,

    COUNT(*) FILTER (
        WHERE previous_plan = new_plan
    ) AS same_plan_reactivations,

    COUNT(*) FILTER (
        WHERE previous_product = new_product
    ) AS same_product_reactivations,

    COUNT(*) FILTER (
        WHERE previous_billing_frequency = new_billing_frequency
    ) AS same_billing_frequency_reactivations,

    ROUND(
        (
            COUNT(*) FILTER (
                WHERE previous_plan = new_plan
            )::numeric
            /
            NULLIF(COUNT(*), 0)
        ) * 100,
        2
    ) AS same_plan_reactivation_pct,

    ROUND(
        (
            COUNT(*) FILTER (
                WHERE previous_product = new_product
            )::numeric
            /
            NULLIF(COUNT(*), 0)
        ) * 100,
        2
    ) AS same_product_reactivation_pct

FROM with_timing;


-- ============================================================
-- 08D. OBSERVED REACTIVATION RATE BY PRIOR EXIT REASON
--
-- Denominator:
-- all subscription records that commercially exited through
-- voluntary cancellation or non-renewal.
--
-- Numerator:
-- those previous subscriptions later referenced by a
-- reactivation event.
--
-- This is an observed historical reactivation rate, not a
-- time-adjusted probability of reactivation. Recent exits have
-- had less time to return.
-- ============================================================

WITH commercial_exits AS (

    SELECT

        subscription_id,
        end_reason

    FROM vw_subscription_fact

    WHERE end_reason IN (
        'voluntary_cancel',
        'non_renewal'
    )
),


reactivated_previous_subscriptions AS (

    SELECT DISTINCT
        related_subscription_id
            AS previous_subscription_id

    FROM subscription_events

    WHERE event_type = 'reactivated'
)


SELECT

    ce.end_reason,

    COUNT(*) AS commercial_exit_records,

    COUNT(*) FILTER (
        WHERE rps.previous_subscription_id IS NOT NULL
    ) AS subsequently_reactivated,

    ROUND(
        (
            COUNT(*) FILTER (
                WHERE rps.previous_subscription_id IS NOT NULL
            )::numeric
            /
            NULLIF(COUNT(*), 0)
        ) * 100,
        2
    ) AS observed_reactivation_rate_pct

FROM commercial_exits AS ce

LEFT JOIN reactivated_previous_subscriptions AS rps
    ON ce.subscription_id = rps.previous_subscription_id

GROUP BY ce.end_reason

ORDER BY commercial_exit_records DESC;



-- ============================================================
-- 08E. REACTIVATION PATHS
--
-- Shows exactly what subscribers return from and return into.
-- ============================================================

SELECT

    old_sf.end_reason
        AS previous_end_reason,

    old_sf.plan_name
        AS previous_plan,

    old_sf.product_name
        AS previous_product,

    old_sf.billing_frequency
        AS previous_billing_frequency,

    new_sf.plan_name
        AS new_plan,

    new_sf.product_name
        AS new_product,

    new_sf.billing_frequency
        AS new_billing_frequency,

    COUNT(*)
        AS reactivation_events

FROM subscription_events AS se

INNER JOIN vw_subscription_fact AS old_sf
    ON se.related_subscription_id = old_sf.subscription_id

INNER JOIN vw_subscription_fact AS new_sf
    ON se.subscription_id = new_sf.subscription_id

WHERE se.event_type = 'reactivated'

GROUP BY
    old_sf.end_reason,
    old_sf.plan_name,
    old_sf.product_name,
    old_sf.billing_frequency,
    new_sf.plan_name,
    new_sf.product_name,
    new_sf.billing_frequency

ORDER BY
    reactivation_events DESC,
    previous_plan,
    new_plan;



-- ============================================================
-- 08F. COMMERCIAL QUALITY OF REACTIVATED SUBSCRIPTIONS
--
-- Measures whether reactivated subscriptions are still active
-- at the latest month-end and how much value they have produced.
--
-- Important:
-- reactivations occurred at different dates, so this is an
-- observed portfolio snapshot rather than equal-age retention.
-- ============================================================

WITH reactivated_subscriptions AS (

    SELECT DISTINCT
        subscription_id

    FROM subscription_events

    WHERE event_type = 'reactivated'
),


latest_month AS (

    SELECT MAX(month_start) AS month_start
    FROM vw_recurring_revenue_fact
),


current_reactivated AS (

    SELECT

        rrf.subscription_id,
        rrf.normalized_mrr

    FROM vw_recurring_revenue_fact AS rrf

    CROSS JOIN latest_month AS lm

    WHERE rrf.month_start = lm.month_start
      AND rrf.subscription_id IN (
          SELECT subscription_id
          FROM reactivated_subscriptions
      )
),


reactivated_payment_value AS (

    SELECT

        pf.subscription_id,

        SUM(pf.successful_payment_value)
            AS successful_payment_value

    FROM vw_payment_fact AS pf

    WHERE pf.subscription_id IN (
        SELECT subscription_id
        FROM reactivated_subscriptions
    )

    GROUP BY pf.subscription_id
)


SELECT

    COUNT(*)
        AS total_reactivated_subscriptions,

    COUNT(cr.subscription_id)
        AS currently_active_reactivated_subscriptions,

    ROUND(
        (
            COUNT(cr.subscription_id)::numeric
            /
            NULLIF(COUNT(*), 0)
        ) * 100,
        2
    ) AS current_active_share_pct,

    ROUND(
        SUM(COALESCE(cr.normalized_mrr, 0)),
        2
    ) AS current_reactivated_mrr,

    ROUND(
        SUM(
            COALESCE(
                rpv.successful_payment_value,
                0
            )
        ),
        2
    ) AS reactivated_successful_payment_value,

    ROUND(
        AVG(
            COALESCE(
                rpv.successful_payment_value,
                0
            )
        ),
        2
    ) AS avg_payment_value_per_reactivated_subscription

FROM reactivated_subscriptions AS rs

LEFT JOIN current_reactivated AS cr
    ON rs.subscription_id = cr.subscription_id

LEFT JOIN reactivated_payment_value AS rpv
    ON rs.subscription_id = rpv.subscription_id;