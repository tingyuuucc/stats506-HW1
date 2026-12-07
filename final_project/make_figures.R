# Make the figures for report_final.tex from results.rds (created by analysis.qmd).
# Run from the project folder: source("make_figures.R")

library(dplyr)
library(ggplot2)

r <- readRDS("results.rds")

YEARS <- c(2010, 2012, 2014, 2016, 2018, 2021, 2022, 2024)
party_cols <- c(Dem = "#2c6db5", Ind = "grey45", Rep = "#c0392b")
dodge <- position_dodge(width = 0.5)
pp_lab <- function(x) paste0(100 * x, " pp")

# Figure 1: adjusted Rep - Dem gap by year
gap <- r$gap_main |>
  mutate(period = case_when(year <= 2018 ~ "Pre-pandemic",
                            year <= 2022 ~ "Pandemic era",
                            TRUE         ~ "Later"),
         period = factor(period, c("Pre-pandemic", "Pandemic era", "Later")))

p1 <- ggplot(gap, aes(year, estimate)) +
  geom_hline(yintercept = 0, color = "grey40") +
  geom_vline(xintercept = 2020, linetype = "dashed", color = "grey60") +
  geom_line(color = "grey50") +
  geom_pointrange(aes(ymin = conf.low, ymax = conf.high, shape = period),
                  size = 0.4) +
  scale_x_continuous(breaks = YEARS) +
  scale_y_continuous(labels = pp_lab) +
  labs(x = "Survey year", y = "Rep - Dem", shape = NULL) +
  theme_minimal(base_size = 10) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())

ggsave("fig1_gap.pdf", p1, width = 6.5, height = 2.9)

# Figure A1: unadjusted share very happy
pA1 <- r$desc_df |>
  mutate(year = as.numeric(unclass(year))) |>
  ggplot(aes(year, very_happy, color = party)) +
  geom_vline(xintercept = 2020, linetype = "dashed", color = "grey60") +
  geom_line(position = dodge) +
  geom_pointrange(aes(ymin = lower, ymax = upper), position = dodge, size = 0.3) +
  scale_x_continuous(breaks = YEARS) +
  scale_y_continuous(labels = scales::percent) +
  scale_color_manual(values = party_cols) +
  labs(x = "Survey year", y = "Very happy (unadjusted)", color = "Party") +
  theme_minimal(base_size = 10)

ggsave("figA1_unadjusted.pdf", pA1, width = 6.5, height = 3)

# Figure A2: adjusted predicted probabilities
pA2 <- r$pred_main |>
  ggplot(aes(year, estimate, color = party)) +
  geom_vline(xintercept = 2020, linetype = "dashed", color = "grey60") +
  geom_line(position = dodge) +
  geom_pointrange(aes(ymin = conf.low, ymax = conf.high), position = dodge, size = 0.3) +
  scale_x_continuous(breaks = YEARS) +
  scale_y_continuous(labels = scales::percent) +
  scale_color_manual(values = party_cols) +
  labs(x = "Survey year", y = "Adjusted P(very happy)", color = "Party") +
  theme_minimal(base_size = 10)

ggsave("figA2_predicted.pdf", pA2, width = 6.5, height = 3)

# Figure A3: robustness of the gap
pA3 <- ggplot(r$gap_all, aes(year, estimate, color = spec)) +
  geom_hline(yintercept = 0, color = "grey40") +
  geom_vline(xintercept = 2020, linetype = "dashed", color = "grey60") +
  geom_pointrange(aes(ymin = conf.low, ymax = conf.high),
                  position = position_dodge(width = 0.8), size = 0.2) +
  scale_x_continuous(breaks = YEARS) +
  scale_y_continuous(labels = pp_lab) +
  labs(x = "Survey year", y = "Rep - Dem", color = NULL) +
  guides(color = guide_legend(nrow = 2)) +
  theme_minimal(base_size = 10) +
  theme(legend.position = "bottom")

ggsave("figA3_robustness.pdf", pA3, width = 6.5, height = 3.4)
