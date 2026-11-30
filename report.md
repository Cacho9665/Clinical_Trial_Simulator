# Estimating Power and Sample Size for a Two-Arm Clinical Trial by Simulation
Chukwuemeka Acho, Texas A&M University
## Summary
I built a Monte Carlo simulator in R to estimate the power of a two-arm randomized trial with a continuous outcome and to study how dropout and unequal allocation change the require sample size. The simulator agrees closely with exact theory (.803 simulated power vs .801 theoretical power at 64 patients per arm), keeping the false-positive rate near the usual 5%, and shows that enrolling extra patients to offset dropout is straightforward (scalled by 1/(1-dropout)), while unequal allocation carries a real cost: about 12% more patients at 2:1 and about 34% more at 3:1 to preserve 80% power.

## 1. Introduction
Before a trial begins, a sponsor needs to know how many patients to enroll. Too little patients leave the trial underpowered so real treatment effects may go undetected. Too many exposes patients unnecessarily and raises the cost. Sample size formulas answer this for clean designs, but they become approximate once the design includes dropout or unequal group sizes. Simulation handles those cases directly and also provides a check on the formulas.
How do sample size, dropout, and allocation ratio affect the power of a two-arm randomized trial and how many patients must be enrolled to reach 80% power?

## 2. Methods
**Data-generating model.** Each patient is assigned to control or treatment. Outcomes are normal with SD = 10. The control mean is 0 and the treatment mean equals the true effect, set to 5 (a standardized effect of 0.5).

**Dropout.** Each patient leaves before the outcome is measured with a fixed probability, independent of treatment and outcome. Only completers are analyzed. Trials with fewer than two completers in an arm are skipped.

**Allocation.** The treatment arm has `ratio` times as many patients as the control arm (1 for equal allocation, 2 for 2:1, 3 for 3:1).

**Analysis.** A two-sample t-test with equal variances at alpha = 0.05.

**Power estimation.** For each setting I simulated 5,000 trials. Power is the fraction of trials with p < 0.05, with a Monte Carlo standard error of `sqrt(p(1 - p) / n_sims)`, about 0.006 near 80%.

**Theory for comparison.** `power.t.test()` gives exact power for equal arms without dropout. For dropout I approximated the trial as having `n x (1 - dropout)` patients per arm. For unequal arms, the standard error of the difference depends on 1/n1 + 1/n2, which matches an equal-arm trial with the harmonic mean of the two sizes; this is also approximate because the degrees of freedom differ slightly.

## 3. Results
### 3.1 Agreement with theory
at 64 patients per arm, simulated power was .803 against a theoretical .801. Across sample sizes from 10 to 120 per arm, the simulated points followed the theoretical curve closely (figure 1). Theory gives 63.8 patients per arm for 80% power, which rounds to 64. In the simulation, pwoer first reach 80% at 65, which is within the Monte Carlo noise of theoretical value.

### 3.2 Effect of dropout
Dropout reduces the number of analyzed patients, so power falls at any given enrollment (Table 1). To keep 64 completers per arm with 20% dropout, 64/(1-.2) = 80 patients must be enrolled per arm.

| Dropout | Simulated power at 64 enrolled per arm | Approximate theory |
|---|---|---|
| 0% | [.81] | [.80] |
| 10% | [.76] | [.76] |
| 20% | [.71] | [.71] |
| 30% | [.64] | [.65] |
*Table 1. Power at 64 enrolled per arm by dropout rate (5,000 simulated trials each).*

### 3.3 Effect of unequal allocation
For a fixed total of about 128 patients, power declined as the split became more lopsided (Table 2). The simulated values agreed with the harmonic-mean approximation to within about .01

| Split | Control / Treatment | Total | Simulated power | Approximate theory |
|---|---|---|---|---|
| 1:1 | 64 / 64 | 128 | 0.803 | 0.801 |
| 2:1 | 43 / 86 | 129 | 0.749 | 0.756 |
| 3:1 | 32 / 96 | 128 | 0.670 | 0.679 |

*Table 2. Power at a fixed total of about 128 patients (5,000 simulated trials each).*

The total needed to reach 80% power rose with the imbalance (Table 3).

| Split | Control / Treatment | Total needed | Increase over 1:1 |
|---|---|---|---|
| 1:1 | 64 / 64 | 128 | none |
| 2:1 | 48 / 96 | 144 | about 12% |
| 3:1 | 43 / 129 | 172 | about 34% |

*Table 3. Patients needed for 80% power (theory).*

The reason is that the uncertainty in the estimated effect depends on 1/n1 + 1/n2, which for a fixed total is smallest when the arms are equal. For example, 64/64 gives .0313 while 43/86 gives .0349.

### 3.4 Type 1 error

With the true effect set to 0, a calibrated test should reject about 5% of the time. The simulator did (Table 4); all three intervals include 0.05.

| Setting | Trials | False-positive rate | 95% interval |
|---|---|---|---|
| 64 per arm, no dropout | 10,000 | 0.051 | 0.047 to 0.055 |
| 64 per arm, 20% dropout | 10,000 | 0.047 | 0.042 to 0.051 |
| 2:1 allocation (43/86) | 10,000 | 0.053 | 0.048 to 0.057 |

*Table 4. False-positive rate with no true effect.*

Random dropout and unequal allocation therefore did not inflate false positives, which is expected because the t-test is exact for normal data.

## 4. Discussion
Three practical points to follow. First, the simulator reproduces exact theory where theory exists, which gives confidence in its answers where theory is only approximate. Second, dropout can be handled by dividing the required number of completers by (1-dropout), and simulation confirms this restores the target power under random dropout. Third, unequal allocation is a trade-off, not a free choice: a 2:1 split costs roughly 12% more patients and a 3:1 split roughly 34% more. A sponsor might accept that cost to give more patients access to a new treatment or to collect more safety data on it, but the cost should be chosen knowingly

An interactive Shiny app accompanies the simulator so that these trade-offs can be explored across effect sizes, standard deviations, dropout rates, and allocation ratios.

## 5. Limitations
* The outcome is continuous and normal, and both arms share one variance. Binary and time to event outcomes are not covered.
* Dropout is completely random. Real dropout often depends on treatment or outcome, which can bias the estimated effect and not just shrink the sample, so dropout results here are likely optimistic.
* The theory used for dropout and unequal allocation is approximate, which explains the small gaps in Tables 1 and 2.
* The effect size and SD are treated as known. In practice they are uncertain and the sample size should be checked across a range of plausible values.
* There are no interim analyses, multiple endpoints, or adjustments for them.

## 6. Conclusion
A simulation based approach reproduces exact power calculations, extends them to dropout and unequal allocation, and makes the cost of design choices concrete: about 64 completers per arm are needed for 80% power in the base case, enrollment must be inflated by 1/(1-dropout) when patients leave, and unequal allocation requires more patients. Natural next steps are binary outcomes, informative dropout, and interim analyses.

## Reproducibility
All simulations use set.seed(2026). code, the shiny app, and figures are in project repository.

