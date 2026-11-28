# 8. Assumed mortality attribution (Supplementary Table S11 and Figure S4) --
# Prerequisites and source data
#   R/01_inputs_and_selection.R reads data/studies.csv and
#     data/wpp2024_population_2018_age18plus_thousands.csv.
#   R/02_meta_analysis.R fits the primary rates and defines interval().
#   R/03_daly.R builds primary_burden using those rates,
#     data/who_n17_regional_age_counts.csv, and
#     local_inputs/gbd2021_standard_life_table.csv (prepared from IHME data).
# This file uses those primary draws to calculate attribution scenarios.

summarize_mortality_attribution <- function(burden) {
  deaths <- rowSums(burden$deaths)
  yll <- rowSums(burden$YLL)
  acute_yld <- rowSums(burden$YLD)
  assumed_percent <- c(5, 10, 25, 33, 50, 75, 100)

  summarize_scenario <- function(deaths, yll, daly) {
    c(setNames(interval(deaths), c("deaths_mean", "deaths_lower95", "deaths_upper95")),
      setNames(interval(yll), c("YLL_mean", "YLL_lower95", "YLL_upper95")),
      setNames(interval(daly), c("DALY_mean", "DALY_lower95", "DALY_upper95")))
  }
  rows <- lapply(assumed_percent, function(percent) {
    fraction <- percent / 100
    # One fraction applies across ages and regions. Acute YLDs stay paired.
    assigned_deaths <- deaths * fraction
    scaled_yll <- yll * fraction
    summarize_scenario(assigned_deaths, scaled_yll, scaled_yll + acute_yld)
  })
  reference <- summarize_scenario(deaths, yll, rowSums(burden$DALY))
  stopifnot("The 100% scenario must reproduce the primary estimates and intervals" =
    isTRUE(all.equal(rows[[length(rows)]], reference, tolerance = 1e-10)))

  data.frame(assumed_percent, do.call(rbind, rows), row.names = NULL)
}

format_mortality_attribution <- function(results) {
  format_millions <- function(x) {
    formatC(x / 1e6, format = "f", digits = 2, decimal.mark = ".")
  }
  format_column <- function(outcome) {
    estimate <- format_millions(results[[paste0(outcome, "_mean")]])
    lower <- format_millions(results[[paste0(outcome, "_lower95")]])
    upper <- format_millions(results[[paste0(outcome, "_upper95")]])
    sprintf("%s (%s\u2013%s)", estimate, lower, upper)
  }
  scenario <- paste0(results$assumed_percent, "%")
  scenario[results$assumed_percent == 100] <- "100% [reference]"

  data.frame(
    "Assumed fraction of deaths assigned to AKI" = scenario,
    "Deaths, millions" = format_column("deaths"),
    "YLLs, millions" = format_column("YLL"),
    "DALYs, millions" = format_column("DALY"),
    check.names = FALSE
  )
}

tableS11 <- summarize_mortality_attribution(primary_burden)
tableS11_display <- format_mortality_attribution(tableS11)
cat("\nTABLE S11: global deaths and burden in millions (conditional 95% UIs)\n")
print(tableS11_display, row.names = FALSE, right = FALSE)

plot_mortality_attribution <- function(results = tableS11) {
  panels <- c(deaths = "A. Deaths assigned to AKI, millions",
              YLL = "B. Years of life lost (YLL), millions",
              DALY = "C. Disability-adjusted life-years (DALY), millions")
  deaths_ticks <- pretty(c(0, max(results$deaths_upper95)), n = 5)
  years_ticks <- pretty(c(0, max(results$YLL_upper95, results$DALY_upper95)), n = 6)
  x <- results$assumed_percent
  label_x <- x
  label_x[x == 100] <- 97

  old <- par(mfrow = c(3, 1), oma = c(2.2, 0.4, 0.45, 0.4), mar = c(2.1, 2.7, 1.5, 0.8),
             mgp = c(1.9, 0.5, 0), xaxs = "i", yaxs = "i", family = "sans")
  on.exit(par(old))
  for (outcome in names(panels)) {
    ticks <- if (outcome == "deaths") deaths_ticks else years_ticks
    center <- results[[paste0(outcome, "_mean")]] / 1e6
    lower <- results[[paste0(outcome, "_lower95")]] / 1e6
    upper <- results[[paste0(outcome, "_upper95")]] / 1e6
    plot(x, center, type = "n", axes = FALSE, xlab = "", ylab = "",
         xlim = c(0, 104), ylim = range(ticks) / 1e6)
    abline(h = ticks / 1e6, col = "#E1E8EA", lwd = 0.8)
    polygon(c(x, rev(x)), c(lower, rev(upper)), col = "#D5EAE7", border = NA)
    abline(v = 100, lty = 2, col = "#697B81")
    lines(x, center, type = "o", pch = 16, cex = 0.82, lwd = 2, col = "#126D69")
    text(label_x, center + 0.06 * diff(range(ticks)) / 1e6,
         labels = sprintf("%.2f", center), cex = 0.9, col = "#103D42")
    axis(1, at = x, labels = x, gap.axis = 0, cex.axis = 0.88, tck = -0.025, col = "#687B80")
    axis(2, at = ticks / 1e6, las = 1, lwd = 0)
    mtext(panels[[outcome]], side = 3, adj = 0, line = 0.42, font = 2, cex = 0.87)
  }
  mtext("Assumed share of modeled deaths assigned to AKI (%)", side = 1, outer = TRUE,
        line = 0.55, cex = 0.92)
}

plot_mortality_attribution()
