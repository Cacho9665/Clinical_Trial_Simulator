#clinical Trial simulator: estimating power
source("simulate_trial.R")
library(ggplot2)

#estimate power, fraction of simulated trials that hit significance
estimate = function(n_sims = 5000, n_per_arm, effect, sd=10, alpha=.05, dropout=0){
  sig=replicate(n_sims,
                simulate_trial(n_per_arm, effect, sd, alpha, dropout)$significant)
  sig=sig[!is.na(sig)] #dropping skipped trials
  n_used = length(sig)
  p_hat=mean(sig) #simulated power
  SE=sqrt(p_hat*(1-p_hat)/n_used) #Monte Carlo SE
  list(power=p_hat,SE=SE,
       lower=p_hat-1.96*SE,upper=p_hat+1.96*SE, n_used=n_used)#clinical Trial simulator: estimating power
source("simulate_trial.R")
library(ggplot2)

#estimate power, fraction of simulated trials that hit significance
estimate = function(n_sims = 5000, n_per_arm, effect, sd=10, alpha=.05, dropout=0, ratio=1){
  sig=replicate(n_sims,
                simulate_trial(n_per_arm, effect, sd, alpha, dropout, ratio)$significant)
  sig=sig[!is.na(sig)] #dropping skipped trials
  n_used = length(sig)
  p_hat=mean(sig) #simulated power
  SE=sqrt(p_hat*(1-p_hat)/n_used) #Monte Carlo SE
  list(power=p_hat,SE=SE,
       lower=p_hat-1.96*SE,upper=p_hat+1.96*SE, n_used=n_used)
}
# No dropout
## sim vs theory
set.seed(2026)
base = estimate(5000,64,5,10)
theory = power.t.test(n=64,delta=5,sd=10,sig.level=.05)$power

cat(sprintf("No dropout | Simulated %.3f (95%% CI %.3f to %.3f) | theory %.3f\n",
            base$power, base$lower, base$upper, theory))
# dropout effects on power at 64 enrolled per arm?
## theory ish: only (1-dropout) of patients are analyzed so
## trial behaves like one with n=64(1-dropout) per arm
## This is an approzimation, because the number of completers varies from trial to trial.
rates = c(0,.1,.2,.3)
dropout_table = data.frame(
  dropout = rates,
  simulated = sapply(rates,function(d) estimate(5000,64,5,10,dropout=d)$power),
  approx_theory = sapply(rates,function(d)
    power.t.test(n=64*(1-d),delta=5,sd=10)$power)
)
print(dropout_table)
# extra to compensate: 64/(1-2)=80 per arm
droput_fix = estimate(5000,n_per_arm=80, effect = 5, sd=10, dropout=.2)
cat(sprintf("80 enrolled, 20%% dropout: simulated power %.3f\n", fix$power))
# power curve: how does power change w/sample size, with and without dropouts?
grid = seq(10,120,by=10)
rates2 = c(0,.2)
power_curve = do.call(rbind,lapply(rates2,function(d){
  data.frame(
    dropout = paste0(d*100, "% dropout"),
    n_per_arm=grid, 
    simulated = sapply(grid,function(n) estimate(5000,n,5,10, dropout=d)$power),
    theory = sapply(grid, function(n) power.t.test(n=n*(1-d),delta=5,sd=10)$power)
  )
}))

p=ggplot(curve, aes(x=n_per_arm, color=dropout))+
  geom_line(aes(y=theory), linewidth=1)+
  geom_point(aes(y=simulated),size=2.5)+
  geom_hline(yintercept = .8,linetype="dashed")+
  labs(x="Patients per arm", y="Power",
       title= "Power vs sample size (line=theory,points=simulation)",
       subtitle="True effect=5, SD=10, alpha=.05"
       )+
  theme_minimal()

dir.create("results",showWarnings=F)
ggsave("results/power_curve.png", p, width = 7, height = 4.5, dpi = 300)
write.csv(dropout_table, "results/dropout_table.csv", row.names = FALSE)
## how much to reach significant power of 80%
res = power.t.test(power = 0.80, delta = 5, sd = 10, sig.level = 0.05)
res$n            # about 63.8, not a whole number
ceiling(res$n)   # round UP to 64, since you can't enroll part of a patient

n_grid    <- 58:70
sim_power_grid <- sapply(n_grid, function(n) estimate(5000, n, 5, 10)$power)
n_grid[which(sim_power_grid >= 0.80)[1]]


}
# No dropout
## sim vs theory
set.seed(2026)
base = estimate(5000,64,5,10)
theory = power.t.test(n=64,delta=5,sd=10,sig.level=.05)$power

cat(sprintf("No dropout | Simulated %.3f (95%% CI %.3f to %.3f) | theory %.3f\n",
            base$power, base$lower, base$upper, theory))
# dropout effects on power at 64 enrolled per arm?
## theory ish: only (1-dropout) of patients are analyzed so
## trial behaves like one with n=64(1-dropout) per arm
## This is an approzimation, because the number of completers varies from trial to trial.
rates = c(0,.1,.2,.3)
dropout_table = data.frame(
  dropout = rates,
  simulated = sapply(rates,function(d) estimate(5000,64,5,10,dropout=d)$power),
  approx_theory = sapply(rates,function(d)
    power.t.test(n=64*(1-d),delta=5,sd=10)$power)
)
print(dropout_table)
# extra to compensate: 64/(1-2)=80 per arm
droput_fix = estimate(5000,n_per_arm=80, effect = 5, sd=10, dropout=.2)
cat(sprintf("80 enrolled, 20%% dropout: simulated power %.3f\n", fix$power))
# power curve: how does power change w/sample size, with and without dropouts?
grid = seq(10,120,by=10)
rates2 = c(0,.2)
power_curve = do.call(rbind,lapply(rates2,function(d){
  data.frame(
    dropout = paste0(d*100, "% dropout"),
    n_per_arm=grid, 
    simulated = sapply(grid,function(n) estimate(5000,n,5,10, dropout=d)$power),
    theory = sapply(grid, function(n) power.t.test(n=n*(1-d),delta=5,sd=10)$power)
  )
}))

p=ggplot(curve, aes(x=n_per_arm, color=dropout))+
  geom_line(aes(y=theory), linewidth=1)+
  geom_point(aes(y=simulated),size=2.5)+
  geom_hline(yintercept = .8,linetype="dashed")+
  labs(x="Patients per arm", y="Power",
       title= "Power vs sample size (line=theory,points=simulation)",
       subtitle="True effect=5, SD=10, alpha=.05"
       )+
  theme_minimal()

dir.create("results",showWarnings=F)
ggsave("results/power_curve.png", p, width = 7, height = 4.5, dpi = 300)
## how much to reach significant power of 80%
res = power.t.test(power = 0.80, delta = 5, sd = 10, sig.level = 0.05)
res$n            # about 63.8, not a whole number
ceiling(res$n)   # round UP to 64, since you can't enroll part of a patient

n_grid    <- 58:70
sim_power_grid <- sapply(n_grid, function(n) estimate(5000, n, 5, 10)$power)
n_grid[which(sim_power >= 0.80)[1]]

