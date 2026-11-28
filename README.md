# Global burden of acute kidney injury

R code and input data for estimating acute kidney injury (AKI) incidence, associated mortality, and health loss. Projections target adults aged 18 years or older in 2018. Estimates describe AKI-associated burden, not burden causally attributable to AKI.

## How to run

1.  Extract the ZIP and open **`AKI_GBD.Rproj`** in RStudio. Keep the folder structure unchanged.
2.  Install the required packages once:

``` r
install.packages(c("metafor", "MASS", "openxlsx"))
```

3.  Download the two IHME source files using the official links below and place them in a new folder named `local_inputs/`. Sign in and review IHME's terms yourself if prompted. These files are not included in GitHub or the archive.

4.  Prepare the local inputs once:

``` r
source("prepare_ihme_inputs.R")
prepare_ihme_inputs()
```

5.  Run the complete analysis:

``` r
source("run_analysis.R")
```

The scripts run in order. Results print in the console and remain in the RStudio Environment. No result files are automatically exported. After installing packages and preparing the downloaded IHME inputs, the analysis runs offline.

6.  Inspect the main results or display the disability-weight plot:

``` r
# Global and regional incidence, associated death rates, and case fatality
View(rate_table(primary, primary_rates))

# Global and regional DALYs, YLLs, and YLDs
View(summarize_burden(primary_burden))

# Table 2 in manuscript format
source("R/07_projected_burden.R")
View(table2_display)

# Full-precision Table 2 data
View(projected_burden)

# Supplementary Table S11 in manuscript format
source("R/08_mortality_attribution.R")
View(tableS11_display)

# Full-precision Supplementary Table S11 data
View(tableS11)

# Supplementary Figure S4, displayed in the Plots pane
plot_mortality_attribution()

# Exploratory subgroup results
View(subgroup_estimates)

# Disability-weight plot, displayed in the Plots pane
plot_disability_weights()
```

Run the complete analysis before using these commands. Individual scripts depend on earlier steps.

## Analyses and results

| Script | Analysis and results produced |
|------------------------------------|------------------------------------|
| [01_inputs_and_selection.R](R/01_inputs_and_selection.R) | Loads the study data and finalized inclusion flags; summarizes study counts and adult population totals. |
| [02_meta_analysis.R](R/02_meta_analysis.R) | Estimates global, regional, and country incidence, AKI-associated death rates, and case fatality, with 95% intervals and model heterogeneity (I²). |
| [03_daly.R](R/03_daly.R) | Calculates years of life lost (YLLs), years lived with disability (YLDs), and disability-adjusted life-years (DALYs), with 95% uncertainty intervals. |
| [04_sensitivity.R](R/04_sensitivity.R) | Compares the primary analysis with exclusion of mixed-age studies and restrictions by study coverage or laboratory ascertainment. |
| [05_subgroups.R](R/05_subgroups.R) | Compares study settings, coverage, AKI ascertainment, diagnostic frameworks, and income categories; reports subgroup estimates, I², and moderator tests. |
| [06_exploratory.R](R/06_exploratory.R) | Examines COVID-19 observation periods, mortality endpoints, alternative AKI durations, fixed disability weights, and stage-specific proxy weights; provides burden comparisons and the disability-weight plot. |
| [07_projected_burden.R](R/07_projected_burden.R) | Uses the primary simulation draws and burden summaries to report Table 2's global and regional case counts, associated death counts, burden, and implied YLLs per associated death. |
| [08_mortality_attribution.R](R/08_mortality_attribution.R) | Uses the same primary draws to summarize seven assumed mortality-attribution scenarios in Supplementary Table S11 and plot Supplementary Figure S4. |

Rates are reported per million person-years and case fatality as a percentage. DALYs, YLLs, and YLDs are reported in years; regional and global burden rates are also calculated per 100,000 adults.

Table 1 reports fitted incidence and AKI-associated death rates. Table 2 reports count and burden means across the simulations. Implied YLLs per death are the ratio of the unrounded mean YLLs to the unrounded mean deaths. The global interval comes from paired within-draw ratios. Regional ratios are fixed, so the manuscript displays only their point estimates.

Supplementary Table S11 reports means and 95% uncertainty intervals conditional on each assumed fraction. The fractions scale deaths and YLLs within the primary draws. Acute YLDs are carried forward from the same draws, and the 100% scenario reproduces the primary results.

Optional exports after running the corresponding scripts:

``` r
write.csv(table2_display, "table2.csv", row.names = FALSE, fileEncoding = "UTF-8")
write.csv(projected_burden, "projected_burden.csv", row.names = FALSE)
write.csv(tableS11_display, "tableS11.csv", row.names = FALSE, fileEncoding = "UTF-8")
write.csv(tableS11, "mortality_attribution_table.csv", row.names = FALSE)
png("Supplementary_Figure_S4.png", width = 7.2, height = 8.4,
    units = "in", res = 300, pointsize = 12, bg = "white")
plot_mortality_attribution()
dev.off()
```

## Input data

The `data/` folder contains three files:

- `studies.csv`: combined extraction data, study identification, geography, and finalized inclusion flags.
- `wpp2024_population_2018_age18plus_thousands.csv`: adult population estimates and WHO regions.
- `who_n17_regional_age_counts.csv`: derived WHO death-age counts.

The analysis uses the finalized outcome-specific inclusion flags in `studies.csv`.

### Download IHME inputs directly

Use these specific releases to reproduce the reported results; do not substitute a newer GBD release.

| Input | Official download instructions |
|------------------------------------|------------------------------------|
| Standard remaining life expectancy | Open [GBD 2021 Demographics 1950–2021](https://ghdx.healthdata.org/record/ihme-data/global-burden-disease-study-2021-gbd-2021-demographics-1950-2021) ([source DOI](https://doi.org/10.6069/tpkz-sh07)). Under Files, download **Theoretical Minimum Life Risk Table [CSV]**, filename `IHME_GBD_2021_DEMOG_1950_2021_TMLRT_Y2024M02D14.CSV`. |
| Stage-specific proxy disability weights | Open [GBD 2023 Disability Weights](https://ghdx.healthdata.org/record/ihme-data/gbd-2023-disability-weights) ([source DOI](https://doi.org/10.6069/DX7H-P404)). Download `IHME_GBD_2023_DISABILITY_WEIGHTS_Y2025M10D12.XLSX`. The website currently labels this link “GBD 2023 Disability Weights [CSV]”, although the file is an Excel workbook. |

Keep the downloaded filenames as shown above, including uppercase extensions on case-sensitive systems. If the provider changes access or replaces a file, contact IHME through the source page for the specified release. This repository does not provide alternative copies or bypass IHME's access requirements.

`prepare_ihme_inputs.R` renames the life-table columns and selects the following rows from the original full health-state worksheet (the first sheet):

- Stage 1: Acute glomerulonephritis.
- Stage 2: Stage 5 chronic kidney disease untreated due to other and unspecified causes, with mild heart failure.
- Stage 3: End-stage renal disease on dialysis due to other and unspecified causes, without anemia.

These are investigator-selected proxies, not validated AKI-stage disability weights. The script retains the life-table precision and rounds the stage means and uncertainty limits to six decimal places, matching the finalized analysis. It creates `local_inputs/gbd2021_standard_life_table.csv` and `local_inputs/gbd2023_stage_proxy_weights.csv`. Both source and prepared IHME files stay local and are excluded from Git by `.gitignore`; do not include them in shared ZIPs.

For files stored elsewhere, supply paths explicitly:

``` r
prepare_ihme_inputs(life_file = "path/to/life_table.CSV",
                    weights_file = "path/to/disability_weights.XLSX")
```

## Software and documentation

Tested with **R 4.5.3**, **metafor 5.2-1**, **MASS 7.3-65 and 7.3-66**, **Matrix 1.7-4**, and **openxlsx 4.2.9** (input preparation only). The complete workflow, including preparation from the official IHME filenames, was rerun in a fresh R session with newly installed packages. Uncertainty calculations use 10,000 draws and seed 20250725. The analysis with locally prepared IHME inputs reproduces the finalized results; minor numerical differences may occur with other software versions.

The simulation size is set by `n_draws <- 10000` in `R/01_inputs_and_selection.R`. Script `02` samples model coefficients; script `03` combines the resulting rates with disability-weight draws to calculate YLLs, YLDs, and DALYs. Each matrix row is one simulation. The 95% uncertainty limits are the 2.5th and 97.5th percentiles; global burdens are summed across regions within each draw first. After running the analysis, you can check:

``` r
nrow(primary_burden$DALY)                         # 10000 draws
quantile(rowSums(primary_burden$DALY), c(.025, .975))
```

- [Data dictionary](DATA_DICTIONARY.md): variable definitions and units.

## Licenses

- **R code and project configuration:** [MIT license](LICENSE); copyright (c) 2026 Jeerath Phannajit.
- **Original data compilation and documentation:** [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/), allowing noncommercial sharing and adaptation with appropriate attribution.
- **Included UN and WHO reference inputs:** original provider terms.
- **IHME inputs:** obtained separately from IHME under its terms; not redistributed in this repository or archive.

See [RIGHTS.md](RIGHTS.md) for file-specific coverage and exceptions. Material previously released under CC BY 4.0 remains usable under that license; this update does not revoke those permissions.

## Citation

This Round 2 package is version 1.1.0. The [Zenodo concept DOI](https://doi.org/10.5281/zenodo.23541303) links all versions and opens the latest release. See [CITATION.cff](CITATION.cff) for citation metadata.

**Previous release**

Phannajit J, Tran PNT, Harnpramukkul P, Kaewdoungtien P, Suttiruk P, Kusirisin P, Tangchitthavorngul S, Kellum JA, Srisawat N. Global burden of acute kidney injury: analysis data and R code. Version 1.0.0. Zenodo; 2026. <https://doi.org/10.5281/zenodo.23541304>.

Code copyright: Jeerath Phannajit. The archive credits all study authors in manuscript order.
