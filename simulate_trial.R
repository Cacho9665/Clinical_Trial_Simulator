# Simulate ONE two-arm trial with a continuous outcome and return the result.
#   n_per_arm : patients ENROLLED in control arm
#   effect    : true mean difference (treatment - control), e.g. 5 mmHg
#   sd        : standard deviation of the outcome in both arms
#   alpha     : significance level
#   dropout   : probability each patient leaves before the outcome is measured
#               (0 = nobody drops out). Dropout is completely random here.
#   ratio     : treatment patients per control patient (1= equal, 2 = 2:1)
#simulation trial
simulate_trial = function(n_per_arm, effect, sd = 10, alpha = 0.05, dropout=0,ratio=1) {
  stopifnot(n_per_arm >= 2, sd > 0,ratio>0)
  
  # Assign patients to arm
  n_control = n_per_arm
  n_treat = round(n_per_arm*ratio)
  group <- c(rep("control", n_control), rep("treatment", n_treat))
  n_total = length(group)
  
  # Generate outcomes: mean is 0 treatment mean is 'effect'
  mu = ifelse(group=="treatment", effect,0)
  outcome = rnorm(n_total,mean=mu,sd=sd)
  
  #apply dropout
  completed = runif(n_total)>dropout
  group = group[completed]
  outcome = outcome[completed]
  
  #if not enough complete, skip trial
  if(sum(group=="control")<2 || sum(group == "treatment")<2){
    return(list(p_value=NA_real_, estimate=NA_real_,significant =NA))
  }
  # analyze completers: 2 sample t-test eq variances
  test =  t.test(outcome~group, var.equal=TRUE)
  
  ## estimate
  est = mean(outcome[group=="treatment"])-mean(outcome[group=="control"])
  list(
    p_value = test$p.value,
    estimate = est,
    significant = test$p.value <alpha
  )
}
  
  
  
  
  
