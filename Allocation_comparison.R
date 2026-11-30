#Unequal allocation: does 2:1 or 3:1 split cost power at the same total N
source("simulate_trial.R")
source("estimate_power.R")
effect = 5
sd_out = 10

# simulated power for a given control-arm size and allocaiton ratio
sim_power_grid = function(n_control, ratio, n_sims=5000){
  sig= replicate(n_sims,
                 simulate_trial(n_control,effect,sd_out,ratio=ratio)$significant)
  mean(sig,na.rm=TRUE)
}
##approzimate theory: with arms n1, n2, the standard error depends on 
# 1/n1 + 1/n2, which matches equal arm trial with n_eff per arm,where
# n_eff is the harmonic mean of n1 and n2. (Approximate: t-tests degrees of freedom differ slightly.)
theory_power = function(n_control, ratio){
  n_treat= round(n_control*ratio)
  n_eff = 2*n_control*n_treat/(n_control+n_treat)
  power.t.test(n= n_eff, delta=effect, sd=sd_out)$power
}

set.seed(2026)

# 1. same Total patients (about 128), different splits
#1:1 will have the most power
N = 128
designs = data.frame(split=c("1:1","2:1","3:1"), ratio=c(1,2,3))
designs$n_control = round(N/(1+designs$ratio))
designs$n_treat = round(designs$n_control*designs$ratio)
designs$total = designs$n_control+designs$n_treat
designs$simulated = mapply(sim_power_grid, designs$n_control,designs$ratio)
designs$approx_theory = mapply(theory_power, designs$n_control, designs$ratio)
print(designs)

# 2. total patients needed for 80% power under each split
# 5% bigger for each
find_n_control = function(ratio){
  n=5
  while(theory_power(n,ratio)<.8){
    n = n+1
  }
  n
}
needed = data.frame(split= designs$split, ratio=designs$ratio)
needed$n_control = sapply(needed$ratio, find_n_control)
needed$n_treat = round(needed$n_control*needed$ratio)
needed$total = needed$n_control + needed$n_treat
print(needed)

# 3. type one error check
t1_base    <- estimate(10000, 64, 0, 10)
t1_dropout <- estimate(10000, 64, 0, 10, dropout = 0.2)
t1_ratio2  <- estimate(10000, 43, 0, 10, ratio = 2)

type1 <- data.frame(
  setting = c("64 per arm, no dropout", "64 per arm, 20% dropout", "2:1 allocation (43/86)"),
  trials  = 10000,
  false_positive_rate = c(t1_base$power, t1_dropout$power, t1_ratio2$power),
  lower = c(t1_base$lower, t1_dropout$lower, t1_ratio2$lower),
  upper = c(t1_base$upper, t1_dropout$upper, t1_ratio2$upper)
)

write.csv(type1, "results/type1_error.csv", row.names = FALSE)
write.csv(designs, "results/allocation_power.csv", row.names = FALSE)
write.csv(needed,  "results/allocation_needed.csv", row.names = FALSE)
writeLines(capture.output(sessionInfo()), "results/session_info.txt")
