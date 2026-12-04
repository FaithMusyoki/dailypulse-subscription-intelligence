# DAILYPULSE MEDIA 
## Analytics Methodology

## Purpose

This document defines the analytical rules used throughout the DAILYPULSE MEDIA Subscription Intelligence System.

The objective is to ensure that metrics shown in SQL analysis, dashboard marts and the Streamlit dashboard are interpreted consistently.

Particular attention is given to metrics that are often conflated in subscription businesses, including:

- active subscribers vs subscription records
- monthly recurring revenue vs cash collected
- subscription endings vs churn
- retention vs strict survival
- reactivation vs new acquisition
- recorded acquisition cost vs fully loaded CAC
- observed payment value vs ROAS
- enterprise account count vs seat-based commercial value

---

## 1. Reporting Period

The modeled subscription business contains activity from:

**March 2025 through August 2026**

This represents an 18-month reporting window.

Monthly reporting is anchored to calendar month-end.

Where a metric refers to the current or latest month, the final reporting month is:

**August 2026**

---

## 2. Subscriber Entity Definition

A subscriber represents a paying customer entity.

Two subscriber types exist:

- Individual
- Organisation

An individual subscriber is identified at customer level.

An organisation subscriber is identified at organisation level rather than individual user or seat level.

This distinction is important because one enterprise organisation may represent hundreds or thousands of licensed seats while still counting as one subscriber entity.

---

## 3. Subscription Records vs Subscribers

A subscription record represents one subscription lifecycle instance.

A subscriber may generate multiple subscription records over time through:

- plan changes
- reactivation
- cancellation followed by resubscription
- product migration

Therefore:

> Subscription records should not be interpreted as unique subscribers.

For example, the modeled environment contains:

- 3,333 subscription records
- 2,872 first-time paid subscriber entities

The difference reflects lifecycle activity and repeat subscription instances.

---

## 4. Active Subscribers

An active subscriber is a subscriber entity with an active subscription at the end of a reporting month.

The metric is calculated at month-end rather than using any activity during the month.

This prevents subscribers who started and ended within the same month from being counted as active at month-end.

The August 2026 active subscriber base is:

**1,697 subscribers**

---

## 5. Previous, Retained, Added and Lost Subscribers

Monthly subscriber movement is decomposed into four components.

### Previous Active Subscribers

Subscribers active at the end of the prior month.

### Retained Subscribers

Subscribers active at both:

- the prior month-end
- the current month-end

### Added Active Subscribers

Subscribers active at current month-end who were not active at the previous month-end.

This group can include:

- newly acquired paid subscribers
- reactivated subscribers

### Lost Active Subscribers

Subscribers active at the prior month-end but no longer active at the current month-end.

### Net Active Subscriber Change

Calculated as:

**Added Active Subscribers − Lost Active Subscribers**

This reconciles to:

**Current Active Subscribers − Previous Active Subscribers**

---

## 6. Month-End Retention Rate

Month-end retention measures the proportion of the prior month's active subscriber base that remains active at the current month-end.

Formula:

**Retained Subscribers ÷ Previous Active Subscribers × 100**

For August 2026:

- Previous active subscribers: 1,590
- Retained subscribers: 1,517

This produces a month-end retention rate of:

**95.41%**

---

## 7. Month-End Churn Rate

Month-end churn measures the proportion of the previous month-end active base that is no longer active at the current month-end.

Formula:

**Lost Active Subscribers ÷ Previous Active Subscribers × 100**

It is the complement of month-end retention:

**100% − Retention Rate**

For August 2026:

**4.59%**

This metric is based on subscriber entities, not raw subscription-ending events.

---

## 8. Subscription Endings

A subscription record may end for several reasons:

- voluntary cancellation
- non-renewal
- plan change

Not every subscription ending represents commercial churn.

### Voluntary Cancellation

The subscriber actively terminates the subscription.

### Non-Renewal

The subscription reaches the end of its term without renewal.

### Plan Change

The old subscription record ends because the subscriber moves to another plan.

Plan-change endings are therefore not automatically treated as customer loss.

For this reason, dashboard and business analysis distinguish:

- subscription records ended
- commercially lost subscription records
- subscriber churn

---

## 9. Commercial Exit Records

Commercial exits include subscription records ending through:

- voluntary cancellation
- non-renewal

Plan-change endings are excluded because the commercial relationship continues through another subscription.

This provides a better measure of true commercial pressure than total subscription endings alone.

---

## 10. Reactivation

A reactivation occurs when a previously inactive subscriber returns to a paid subscription after an earlier subscription ended.

Reactivation is not treated as first-time acquisition.

Across the full reporting period:

- 93 reactivation events were observed

The average time to reactivation was approximately:

**66 days**

Reactivated subscribers may return through:

- the same plan
- a different plan
- a different product
- a different billing frequency

Therefore reactivation represents lifecycle recovery rather than simple plan renewal.

---

## 11. First-Time Paid Subscribers

A first-time paid subscriber is counted when a subscriber entity begins its first paid subscription.

This measure is used to establish:

- acquisition cohorts
- paid subscriber counts
- first-time subscriber growth

Across the modeled reporting period:

**2,872 first-time paid subscriber entities**

This includes:

- 2,795 individuals
- 77 organisations

---

## 12. Cohort Definition

Subscriber cohorts are based on the month of first paid subscription.

For example:

A subscriber whose first paid subscription began in March 2025 belongs to the:

**March 2025 cohort**

Each cohort is then observed at later month-end checkpoints.

---

## 13. Retention Horizons

Retention horizons measure the proportion of eligible cohort subscribers active at specific lifecycle checkpoints.

The key horizons are:

- M0
- M1
- M3
- M6
- M12

### M0

Active at the end of the acquisition month.

### M1

Active one month after acquisition.

### M3

Active three months after acquisition.

### M6

Active six months after acquisition.

### M12

Active