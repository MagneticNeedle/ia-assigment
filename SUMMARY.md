# Marketing Campaign Effectiveness — 1-page summary

**Data:** Bank marketing — 2 999 customers, 11.0% subscribed.  Held-out test: 600 rows / 66 positives, stratified, untouched until §5.

## Approach
- Load + clean (`unknown` → NaN, `pdays=999` → "never contacted"; `default` dropped — 20% missing, ~0 observed positives).
- EDA before any model — five business-relevant insights below.
- Six engineered features, each validated against response rate (`was_previously_contacted`, `recent_contact_bucket`, `contact_intensity`, `age_bucket`, `loan_burden`, `macro_regime_low_rate`).
- Four models (Dummy, LR, RF, XGBoost) with 5-fold stratified CV for selection; first honest evaluation on the held-out test set.
- A separate leak-contrast cell (XGBoost with `duration` re-included) to *prove* why `duration` must be excluded.

## Key insights (EDA + model agreement)
1. **Prior-success customers convert at 65% — 5.9× the 11% base rate.** Single most actionable rule, no model required.
2. **Contact fatigue is sharp:** response is 12% on calls #1–3, drops to ~6% on call #4 and beyond.
3. **Channel matters:** cellular converts at 14.0%, telephone at 4.6% — a 2.5× gap.
4. **Macro regime dominates the model:** `nr.employed` is ~10× the next feature in XGBoost gain; low `euribor3m` periods convert at ~2× the high-rate periods.
5. **Age is bimodal:** under-30 and 60+ over-respond; the 30–60 middle is the trough.

## Model performance (held-out test, n=600, 11% positive)

| Model | PR-AUC | ROC-AUC | F1 @ 0.5 | Note |
|---|---:|---:|---:|---|
| Dummy (stratified) | 0.112 | 0.510 | 0.137 | floor |
| LogisticRegression | 0.342 | 0.684 | 0.345 | competitive linear baseline |
| RandomForest | 0.342 | 0.705 | 0.256 | high-precision, low-recall |
| **XGBoost** | **0.373** | **0.719** | **0.379** | **chosen model** |
| XGBoost + `duration` (LEAKY — do not deploy) | 0.603 (CV) | — | — | inflated +37% — proof of leak |

**Operational lift** (XGBoost, ranking only): top-20% of customers captures **52% of responders** (2.6× random); Precision@5% = 53%; Precision@20% = 28%.

## Business recommendations
1. **Cap contact attempts at 3 per customer** → eliminates ~25% of all dials, response rate on calls #4+ is only 6% vs 12% on #1–3. (§6.3)
2. **Default to cellular wherever the channel is on file** → cellular's 2.5× higher conversion is the easiest one-week win. (§6.3)
3. **Rank the next-week call list by the model and work top 20% first** → 2.6× responders for the same call budget. (§5.3 / 6.3)

## Deployment failure modes (if shipped tomorrow)
1. **Selection bias** — model only sees already-contacted customers; mitigate with a permanent 5% random-holdout cell.
2. **Concept drift** — `nr.employed` is the top feature; macro shifts ⇒ stale model. Mitigate: monthly retrain, drift monitor (PSI > 0.2), weekly Precision@K dashboard.
3. **`duration` leak risk** — re-inflates PR-AUC by +37% if reintroduced. Mitigate: feature contract + CI test that fails when `duration` is in the training frame.
4. **Threshold drift / class collapse** — wrong cutoff under drift → predicts all-no. Mitigate: alert if positive-prediction-rate deviates >50% from the tuned-threshold expectation.
5. **Small-sample fragility** — 2 399 training rows ⇒ ±0.05 PR-AUC swing on reseed. Mitigate: refit on the full 41k + shadow-mode for ≥ 4 weeks before any decision is made on the model's calls.
