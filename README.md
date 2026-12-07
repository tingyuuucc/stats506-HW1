# STATS 506 (Fall 2026)

This repository contains my coursework for STATS 506. The final project is in
the [`final_project/`](final_project/) folder, described below; the remaining
files (`HW1`–`HW6` and their data) belong to earlier homework assignments.

## Final project: Did the partisan happiness gap change around the COVID-19 pandemic?

Using the General Social Survey (GSS) cumulative file, this project estimates
the covariate-adjusted Republican − Democrat gap in the probability of reporting
being "very happy" for 2010–2024, and compares the pre-pandemic (2010–2018),
pandemic-era (2021–2022), and later (2024) periods. The analysis uses
survey-weighted logistic regression (`survey`) and average marginal effects
(`marginaleffects`).

### Files (all in `final_project/`)

| File | Description |
|---|---|
| `DATASCI_506_Final_Project.pdf` | Final report (PDF) |
| `report_final.tex` | LaTeX source of the final report (compile with pdflatex; the four `fig*.pdf` files must be in the same folder) |
| `analysis.qmd` | Full analysis: data cleaning, survey design, main model, marginal effects, period comparisons, and robustness checks. Saves `data/gss_clean.rds` (not tracked in this repository) and `results.rds`. |
| `analysis.pdf` | Rendered output of `analysis.qmd` |
| `results.rds` | Model results used to make the report figures (created by `analysis.qmd`) |
| `make_figures.R` | Creates the four report figures (`fig1_gap.pdf`, `figA1_unadjusted.pdf`, `figA2_predicted.pdf`, `figA3_robustness.pdf`) from `results.rds` |
| `proposal/` | Project proposal (`.qmd` and PDF) |
| `data/` | Local data folder (not tracked; see below) |

### Data

The GSS data file is not included in this repository because of its size.

1. Download the **GSS 1972–2024 Cross-Sectional Cumulative Data (Release 3a)** in Stata format from the "Get the Data" section of
   <https://gss.norc.org>.
2. Unzip it and place `gss7224_r3a.dta` in `final_project/data/`
   (create the `data/` folder if it does not exist).

### How to reproduce

1. Install the R packages:
   ```r
   install.packages(c("haven", "dplyr", "tidyr", "ggplot2", "survey",
                      "marginaleffects", "knitr", "forcats", "scales"))
   ```
2. Render `final_project/analysis.qmd` (e.g., the **Render** button in
   RStudio). This runs all models and writes `data/gss_clean.rds` (not tracked
   in this repository) and `results.rds`. Fitting all models takes a few minutes.
3. From the `final_project/` folder, run `source("make_figures.R")` in R (or
   `Rscript make_figures.R` in a terminal) to create the report figures.
4. Compile `report_final.tex` with pdflatex (the figures from step 3 must be in the same folder) to produce the report PDF.

### Reproducibility verification

The analysis and report-generation workflow was verified on December 7, 2026, using a fresh clone of this repository.

- Successfully loaded the original GSS data and rendered `analysis.qmd`.
- Regenerated all statistical models, robustness checks, and `results.rds`.
- Regenerated all four figures using `make_figures.R`.
- Successfully compiled the final LaTeX report.
- Compared the regenerated results with the committed version using R's `all.equal()`.

The comparison returned `TRUE`, confirming that the saved statistical results were reproduced within numerical tolerance.

### Notes

- Survey weight: `wtssps` (main analysis); `wtssnrps` is used as a robustness
  check. Design variables: `vstrat` (strata) and `vpsu` (PSUs).
- The 2016–2020 panel is not in the cumulative cross-sectional file, so no
  panel respondents are included.
- Use of AI tools is described at the end of the report.

