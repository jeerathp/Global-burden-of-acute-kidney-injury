# 7. Projected annual AKI cases, associated deaths, and burden (Table 2) ----
# Prerequisites and source data
#   R/01_inputs_and_selection.R reads data/studies.csv and
#     data/wpp2024_population_2018_age18plus_thousands.csv.
#   R/02_meta_analysis.R fits the primary rates and defines interval().
#   R/03_daly.R builds primary_burden and table2 using those rates,
#     data/who_n17_regional_age_counts.csv, and
#     local_inputs/gbd2021_standard_life_table.csv (prepared from IHME data).

summarize_projected_burden <- function(burden, burden_summary) {
  # Sum regions within each draw before calculating global means and intervals.
  with_global <- function(draws) cbind(Global = rowSums(draws), draws)
  cases <- with_global(burden$cases)
  deaths <- with_global(burden$deaths)
  yll <- with_global(burden$YLL)
  geography <- c("Global", regions)

  summarize_columns <- function(draws, metric) {
    data.frame(geography, metric, t(apply(draws, 2, interval)), row.names = NULL)
  }
  case_counts <- summarize_columns(cases, "incident_aki_cases")
  death_counts <- summarize_columns(deaths, "aki_associated_deaths")

  # The point estimate is a ratio of means. Its global interval uses paired
  # within-draw ratios. Regional ratios are fixed by the regional life tables.
  years_per_death <- summarize_columns(yll / deaths, "YLL_per_associated_death")
  years_per_death$mean <- colMeans(yll) / colMeans(deaths)

  # Reuse the DALY rates already calculated from the unrounded burden summaries.
  daly <- burden_summary[burden_summary$metric == "DALY", ]
  daly_rates <- data.frame(geography = daly$geography, metric = "DALY_per_million_adults",
    mean = daly$rate_per_million, lower = daly$rate_per_million_lower,
    upper = daly$rate_per_million_upper)
  burden_years <- burden_summary[c("geography", "metric", "mean", "lower", "upper")]

  rbind(case_counts, death_counts, burden_years, daly_rates, years_per_death)
}

format_projected_burden <- function(results) {
  geography <- unique(results$geography)

  format_column <- function(metric, divisor = 1, digits = 2, global_ui_only = FALSE) {
    values <- results[results$metric == metric, ]
    values <- values[match(geography, values$geography), ]
    format_value <- function(x) {
      formatC(x / divisor, format = "f", digits = digits, big.mark = ",", decimal.mark = ".")
    }
    estimate <- format_value(values$mean)
    with_ui <- sprintf("%s (%s\u2013%s)", estimate, format_value(values$lower), format_value(values$upper))
    show_ui <- !global_ui_only | geography == "Global"
    ifelse(show_ui, with_ui, estimate)
  }

  data.frame(
    Geography = geography,
    "Incident AKI cases (millions)" = format_column("incident_aki_cases", 1e6),
    "AKI-associated deaths (millions)" = format_column("aki_associated_deaths", 1e6),
    "DALYs (millions)" = format_column("DALY", 1e6),
    "DALYs per million adults" = format_column("DALY_per_million_adults", digits = 0),
    "YLLs (millions)" = format_column("YLL", 1e6),
    "Acute YLDs (thousands)" = format_column("YLD", 1e3),
    "YLLs per AKI-associated death (years)" =
      format_column("YLL_per_associated_death", digits = 1, global_ui_only = TRUE),
    check.names = FALSE
  )
}

projected_burden <- summarize_projected_burden(primary_burden, table2)
table2_display <- format_projected_burden(projected_burden)
cat("\nROUND 2 TABLE 2: projected annual estimates (95% uncertainty intervals)\n")
print(table2_display, row.names = FALSE, right = FALSE)
