library(shiny)
library(ggplot2)
source("simulate_trial.R")

# n_control = patients enrolled in the control arm
sim_power = function(n_sims, n_control, effect, sd, alpha, dropout, ratio){
  sig = replicate(n_sims,
                  simulate_trial(n_control, effect, sd, alpha, dropout, ratio)$significant)
  mean(sig, na.rm = TRUE)
}

# Approximate theory: dropout shrinks both arms; unequal arms use the harmonic mean
theory_power = function(n_control, effect, sd, alpha, dropout, ratio){
  n_c = n_control * (1 - dropout)
  n_t = n_control * ratio * (1 - dropout)
  n_eff = 2 * n_c * n_t / (n_c + n_t)
  if (n_eff < 2) return(NA_real_)
  power.t.test(n = n_eff, delta = effect, sd = sd, sig.level = alpha)$power
}

# Smallest control-arm size whose theoretical power reaches the target
n_needed = function(effect, sd, alpha, dropout, ratio, target = .8){
  for (n in 2:500){
    p = theory_power(n, effect, sd, alpha, dropout, ratio)
    if (!is.na(p) && p >= target) return(n)
  }
  NA
}

ui = fluidPage(
  titlePanel("Clinical Trial Power Simulator"),
  sidebarLayout(
    sidebarPanel(
      sliderInput("effect", "True effect (treatment - control)", 0, 10, 5, step = .5),
      sliderInput("sd", "Outcome standard deviation", 1, 30, 10),
      sliderInput("dropout", "Dropout rate", 0, .5, 0, step = .05),
      selectInput("ratio", "Allocation (treatment:control)",
                  choices = c("1:1" = 1, "2:1" = 2, "3:1" = 3)),
      sliderInput("alpha", "Significance level (alpha)", .01, .1, .05, step = .01),
      sliderInput("target", "Target power", .5, .99, .8, step = .05),
      sliderInput("nsims", "Simulations per point", 200, 3000, 1000, step = 200),
      actionButton("run", "Run simulation")
    ),
    mainPanel(
      tabsetPanel(
        tabPanel("Power curve", plotOutput("curve"), textOutput("needed")),
        tabPanel("Table", tableOutput("tbl")),
        tabPanel("Dropout impact", plotOutput("dropplot"))
      )
    )
  )
)

server = function(input, output){
  # Everything is frozen at Run so all three tabs always agree
  results = eventReactive(input$run, {
    ratio     = as.numeric(input$ratio)
    totals    = seq(20, 300, by = 20)
    n_control = round(totals / (1 + ratio))
    n_treat   = round(n_control * ratio)
    total     = n_control + n_treat          # actual total after rounding
    
    withProgress(message = "Simulating...", value = 0, {
      sim = sapply(n_control, function(n){
        incProgress(1 / length(n_control))
        sim_power(input$nsims, n, input$effect, input$sd, input$alpha,
                  input$dropout, ratio)
      })
    })
    th = sapply(n_control, function(n)
      theory_power(n, input$effect, input$sd, input$alpha, input$dropout, ratio))
    
    list(df = data.frame(total = total, n_control = n_control, n_treat = n_treat,
                         simulated = sim, theory = th),
         ratio = ratio, effect = input$effect, sd = input$sd,
         alpha = input$alpha, dropout = input$dropout, target = input$target)
  }, ignoreNULL = FALSE)
  
  output$curve = renderPlot({
    res = results()
    ggplot(res$df, aes(x = total)) +
      geom_line(aes(y = theory), linewidth = 1) +
      geom_point(aes(y = simulated), size = 2.5) +
      geom_hline(yintercept = res$target, linetype = "dashed") +
      ylim(0, 1) +
      labs(x = "Total patients enrolled (both arms)", y = "Power",
           title = "Power vs total sample size",
           subtitle = sprintf("Allocation %d:1, dropout %d%% (line = theory, points = simulation)",
                              res$ratio, round(res$dropout * 100))) +
      theme_minimal(base_size = 14)
  })
  
  output$needed = renderText({
    res = results()
    n   = n_needed(res$effect, res$sd, res$alpha, res$dropout, res$ratio, res$target)
    pct = round(res$target * 100)
    if (is.na(n)) {
      sprintf("%d%% power is not reachable within 500 control patients for these settings.", pct)
    } else {
      n_t = round(n * res$ratio)
      sprintf("For %d%% power (theory): %d control + %d treatment = %d patients enrolled.",
              pct, n, n_t, n + n_t)
    }
  })
  
  output$dropplot = renderPlot({
    res   = results()
    rates = seq(0, 0.5, by = 0.05)
    need  = sapply(rates, function(d){
      n = n_needed(res$effect, res$sd, res$alpha, d, res$ratio, res$target)
      if (is.na(n)) NA else n + round(n * res$ratio)
    })
    ggplot(data.frame(dropout = rates, total = need), aes(x = dropout, y = total)) +
      geom_line(linewidth = 1) + geom_point(size = 2.5) +
      labs(x = "Dropout rate", y = "Total patients to enroll",
           title = "Enrollment needed vs. dropout (theory)") +
      theme_minimal(base_size = 14)
  })
  
  output$tbl = renderTable({
    df = results()$df
    data.frame("Total enrolled"  = df$total,
               "Control arm"     = df$n_control,
               "Treatment arm"   = df$n_treat,
               "Simulated power" = round(df$simulated, 3),
               "Theory power"    = round(df$theory, 3),
               check.names = FALSE)
  })
}

shinyApp(ui, server)
