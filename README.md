# Clinical Trial Simulator
A Monte Carlo simulation in R that estimates the statistical power of a two-arm randomized clinical trial and checks the result against the theoretical answer.
**Status:** In progress. The core simulator and power estimation are complete. Dropout, binary outcomes, a Type 1 error check, and an interactive app are planned (see Roadmap).
## Question
How does sample size affect the statistical power of a two-arm randomized trial, and how many patients per arm are needed to detect a clinically meaningful effect with 80% power?
### Why this matters
A trial too small can miss a treatment that really works, wasting the investment. A trial too large exposes more patients than necessary and costs more. Biostatisticians at sponsors and contract research organizations estimate sample size and power before a trial starts, and simulation is one way to check those estimates.
### Key Terms
* **Arm:** a group of participants who receive the same treatment (treatment and control group here)
* **Effect:** the true difference in mean outcome between arms.
* **Power:** the probability a trial detects the effect when it is real.
* **Alpha:** the probability of declaring an effect when none exists (.05)

## What is built so far
* **simulate_trial.R:** simulates one two-arm trial and returns the p-value, estimated effect, and whether the result was significant.
* **estimate_power.R:** repeats the simulation 5,000 times to estimate power with a Monte Carlo confidence interval, compares it to power.t.test() and plots a power curve across sample sizes.
### Method
1. **Simulate one trial.** Assign n patients to each arm. Draw outcomes from a normal distribution with SD = [10], mean 0 in the control arm and mean equal to the true effect ([5]) in the treatment arm.
2. **Analyze it.** Run a two-sample t-test with equal variances at alpha = 0.05 and record whether p < 0.05.
3. **Repeat.** Run 5,000 simulated trials. Power is the fraction that came out significant. The Monte Carlo standard error is sqrt(p(1 - p) / 5000).
4. **Validate.** Compare the simulated power with power.t.test(), which gives the exact theoretical value for this design.
## Results
| Quantity | Value |
| --- | --- |
| Patients per arm | 64 |
| Simulated power | 0.803 (95% CI [0.792, 0.814]) |
| Theoretical power (power.t.test) | 0.801 |
| Smallest n per arm reaching 80% power (simulation) | 63-65 |
| Smallest n per arm reaching 80% power (theory) | 64 |

<img width="807" height="583" alt="power_v_ppa" src="https://github.com/user-attachments/assets/513f8832-5790-408a-9985-8fdeebba9cc0" />

### Limitations
* Continuous, normally distributed outcome only.
* Assumes equal variance and equal group sizes in the two arms.
* No dropout or missing data yet, so power is likely overestimated for real trials.
* A single fixed effect size and SD per run; real effects are uncertain.

### Roadmap
- [ ] Simulate dropout and measure its effect on power
- [ ] Add a binary outcome (response rate) with chi-square or logistic regression
- [ ] Type I error check (true effect = 0 should reject about 5% of the time)
- [ ] Unequal allocation (for example 2:1)
- [ ] Interactive Shiny app and short written report
