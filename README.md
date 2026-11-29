# Clinical Trial Simulator
A Monte Carlo simulation in R that estimates the statistical power of a two-arm randomized clinical trial, and whows how sample size, dropout, and allocation ratio change the number of patients a trial needs. Results are validated against exact theory, and an interactive Shiny app explores the trade-offs.

## Results
* **Validation:** with 64 patients per arm, a true effect of 5, and SD of 10, simulated power was **.803** (5k trials) versus a theoretical **.801** from t.test
* **Sample size:** 80% power needs about 64 patients per arm (128 total)
* **Dropout:** with random dropout, only completers are analyzed, so enrollment must be inflated by 1/(1-dropout). For 20% dropout it's 80 per arm instead of 64.
* **Unequal allocation:** At a fixed total of about 128 patients, power falls from .8 (1:1) t0 .75 (2:1) and .67 (3:1). Reaching 80% power needs 144 patients at 2:1, and 172 at 3:1, 12% and 34% more respectively than 1:1 ratio.
* **Calibration:** with no true effect, the false-positive rate stayed near the nominal 5% (.051 at baseline, .047 with 20% dropout, .055
Power vs. sample size

## Question
How does sample size affect the statistical power of a two-arm randomized trial, and how many patients per arm are needed to detect a clinically meaningful effect with 80% power?

## Why this matters
A trial too small can miss a treatment that really works, wasting the investment. A trial too large exposes more patients than necessary and costs more. Biostatisticians at sponsors and contract research organizations estimate sample size and power before a trial starts, and simulation is one way to check those estimates.

## What is included
* Simulation of a two-arm trial with a continuous outcome
* Power estimation with a Monte Carlo standard error and confidence interval
* Random dropout (a fraction of patients leave before the outcome is measured)
* Unequal allocation (for example 2:1 or 3:1 treatment to control)
* Comparison against theory (`power.t.test()`) and a Type I error check
* An interactive Shiny app

## Method
1. **Simulate one trial.** Assign patients to control and treatment arms. Outcomes are normally distributed with SD = 10: mean 0 in control and mean equal to the true effect (5) in treatment.
2. **Apply dropout.** Each patient leaves with a fixed probability, independently of treatment and outcome. Only completers are analyzed.
3. **Analyze.** Run a two-sample t-test (equal variances) at alpha = 0.05.
4. **Repeat and summarize.** Power is the fraction of simulated trials that are significant. The Monte Carlo standard error is `sqrt(p(1 - p) / n_sims)`.
5. **Validate.** Compare with `power.t.test()`. For unequal arms, the theory uses the harmonic mean of the arm sizes, which is an approximation.

## Interactive app
'app.R' is a Shiny app with sliders for effect size, SD, dropout, allocation ratio, alpha, number, of simulations, and target power. It has three tabs: a power curve (line = theory, points = simulation), a table of the numbers behind the curve, and a plot of how required enrollment grows with dropout.

## Limitations
* Continuous, normally distributed outcome only; no binary or time-to-event outcomes.
* Equal variances in both arms, analyzed with a standard t-test.
* Dropout is completely random. Real dropout often depends on treatment or outcome, which can bias results and not just reduce sample size.
* The theory used for dropout (treating the trial as having `n x (1 - dropout)` patients per arm) and for unequal allocation (harmonic mean) is approximate.
* A fixed true effect and SD; real trials plan around uncertain values.
* No interim analyses or multiple endpoints.

## Possible extensions
* Binary outcomes (response rate) with chi-square or logistic regression
* Informative dropout that depends on treatment or outcome
* Interim analyses with alpha-spending
* Unequal variances (Welch's test)

## Repository structure

```
clinical-trial-simulator/
├── simulate_trial.R          # simulates one trial (dropout and allocation ratio)
├── estimate_power.R          # estimates power, validates against theory
├── allocation_comparison.R   # 1:1 vs 2:1 vs 3:1
├── app.R                     # Shiny app
├── results/                  # figures
├── reports/                  # written report
└── README.md
```
## Author
Chukwuemeka Acho, Statistics (B.S.), Texas A&M University
