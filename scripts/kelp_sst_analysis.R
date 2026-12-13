# =============================================================================
# Kelp canopy vs. sea surface temperature (SST), Northern & Southern California
# Author: Marisa Von Drasek, November 2026
#
# Inputs (put these in a "data" folder next to this script):
#   data/kelpwatch_north.csv, data/kelpwatch_south.csv  - Kelpwatch.org aggregate
#       kelp canopy time series (columns: year, quarter, kelp_area_m2, ...)
#   data/SST_north.nc, data/SST_south.nc  - NOAA OISST v2.1 daily SST anomaly
#       (variable "anom", every 5th day, 1984-2025) from NOAA CoastWatch ERDDAP
#
# Outputs (written to an "output" folder):
#   kelp_sst_yearly.csv        - one row per region-year (kelp % baseline, SST anomaly)
#   kelp_sst_correlations.csv  - Pearson & Spearman correlations (same-year and 1-yr lag)
#   Fig_kelp_vs_SST.png        - 2-panel poster figure, 8.5 x 6 in, 300 dpi
# =============================================================================

library(ncdf4)
library(dplyr)
library(tidyr)
library(readr)
library(ggplot2)
library(patchwork)

dir.create("output", showWarnings = FALSE)

baseline_years <- 2004:2013     # pre-heatwave baseline for kelp
years          <- 1984:2025     # full years available in both datasets
heatwave       <- c(2014, 2016) # 2014-2016 marine heatwave (shaded on plots)
region_cols    <- c(North = "#D95F02", South = "#7570B3")

# ---- 1. Kelp: annual maximum canopy area as % of the 2004-2013 mean ---------
read_kelp <- function(file, region) {
  read_csv(file, show_col_types = FALSE) |>
    filter(quarter == "max", year %in% years) |>
    transmute(region, year, kelp_area_m2) |>
    mutate(kelp_pct = 100 * kelp_area_m2 /
             mean(kelp_area_m2[year %in% baseline_years]))
}
kelp <- bind_rows(read_kelp("data/kelpwatch_north.csv", "North"),
                  read_kelp("data/kelpwatch_south.csv", "South"))

# ---- 2. SST: regional mean anomaly for each date, then annual mean ---------
read_sst <- function(file, region) {
  nc   <- nc_open(file)
  anom <- ncvar_get(nc, "anom")                     # lon x lat x time (NA over land)
  t    <- ncvar_get(nc, "time")                     # seconds since 1970-01-01
  nc_close(nc)
  date <- as.Date(as.POSIXct(t, origin = "1970-01-01", tz = "UTC"))
  tibble(region, date,
         sst_anom = apply(anom, 3, mean, na.rm = TRUE)) |>  # mean over ocean cells
    mutate(year = as.integer(format(date, "%Y")))
}
sst_daily <- bind_rows(read_sst("data/SST_north.nc", "North"),
                       read_sst("data/SST_south.nc", "South"))

sst <- sst_daily |>
  group_by(region, year) |>
  summarise(sst_anom = mean(sst_anom, na.rm = TRUE), n_days = n(), .groups = "drop")

# ---- 3. Combine; add previous-year SST (kelp often lags temperature) --------
yearly <- kelp |>
  left_join(sst, by = c("region", "year")) |>
  arrange(region, year) |>
  group_by(region) |>
  mutate(sst_anom_prev = lag(sst_anom)) |>
  ungroup()
write_csv(yearly, "output/kelp_sst_yearly.csv")

# ---- 4. Correlations --------------------------------------------------------
cor_row <- function(d, xvar, label) {
  ok <- complete.cases(d$kelp_pct, d[[xvar]])
  p  <- cor.test(d$kelp_pct[ok], d[[xvar]][ok], method = "pearson")
  s  <- suppressWarnings(cor.test(d$kelp_pct[ok], d[[xvar]][ok], method = "spearman"))
  tibble(predictor = label, n = sum(ok),
         pearson_r = unname(p$estimate), pearson_p = p$p.value,
         spearman_rho = unname(s$estimate), spearman_p = s$p.value)
}
cors <- yearly |>
  group_by(region) |>
  group_modify(~ bind_rows(cor_row(.x, "sst_anom",      "Same-year SST anomaly"),
                           cor_row(.x, "sst_anom_prev", "Previous-year SST anomaly"))) |>
  ungroup()
write_csv(cors, "output/kelp_sst_correlations.csv")
print(cors, width = Inf)

# ---- 5. Figure --------------------------------------------------------------
theme_poster <- theme_classic(base_size = 12, base_family = "serif") +
  theme(plot.title = element_text(face = "bold", size = 13),
        strip.background = element_blank(),
        strip.text = element_text(face = "bold", size = 11, hjust = 0),
        legend.position = "none",
        panel.grid.major.y = element_line(colour = "grey90", linewidth = 0.3))
shade <- annotate("rect", xmin = heatwave[1] - 0.5, xmax = heatwave[2] + 0.5,
                  ymin = -Inf, ymax = Inf, fill = "#E24B4A", alpha = 0.12)

# (a) time series: SST on top, kelp below (no dual axes)
p_sst <- ggplot(sst, aes(year, sst_anom, colour = region)) +
  shade +
  geom_hline(yintercept = 0, colour = "grey50", linewidth = 0.3) +
  geom_line(linewidth = 0.8) + geom_point(size = 1.2) +
  scale_colour_manual(values = region_cols) +
  annotate("text", x = 2013.2, y = Inf, label = "2014–16\nheatwave", vjust = 1.2, hjust = 1,
           family = "serif", size = 3.2, colour = "#A32D2D") +
  annotate("text", x = 1985, y = Inf, label = "North", hjust = 0, vjust = 1.5,
           family = "serif", fontface = "bold", size = 3.6, colour = region_cols["North"]) +
  annotate("text", x = 1991, y = Inf, label = "South", hjust = 0, vjust = 1.5,
           family = "serif", fontface = "bold", size = 3.6, colour = region_cols["South"]) +
  labs(x = NULL, y = "SST anomaly (°C)", title = "(a) Kelp canopy and SST, 1984–2025") +
  scale_x_continuous(limits = c(1983.5, 2025.5), expand = c(0, 0)) +
  theme_poster + theme(axis.text.x = element_blank(), axis.ticks.x = element_blank())

p_kelp <- ggplot(kelp, aes(year, kelp_pct, fill = region)) +
  shade +
  geom_hline(yintercept = 100, colour = "grey40", linetype = "dashed", linewidth = 0.3) +
  geom_col(width = 0.8) +
  facet_wrap(~ region, ncol = 1, scales = "free_y",
             labeller = as_labeller(c(North = "Northern CA (bull kelp)",
                                      South = "Southern CA (giant kelp)"))) +
  scale_fill_manual(values = region_cols) +
  labs(x = "Year", y = "Kelp canopy (% of 2004–2013 mean)") +
  scale_x_continuous(limits = c(1983.5, 2025.5), expand = c(0, 0)) +
  theme_poster

# (b) scatter: kelp vs same-year SST, one point per year, trend line per region
# Label shows Spearman rank correlation (rho), which suits skewed kelp data;
# the y-axis is clipped at 0 so the straight trend line is not drawn below 0%
lab <- cors |>
  filter(predictor == "Same-year SST anomaly") |>
  mutate(label = sprintf("%s: \u03c1 = %.2f, p %s", region, spearman_rho,
                         ifelse(spearman_p < 0.001, "< 0.001", sprintf("= %.3f", spearman_p))))
p_scatter <- ggplot(yearly, aes(sst_anom, kelp_pct, colour = region)) +
  geom_smooth(method = "lm", formula = y ~ x, se = TRUE, linewidth = 0.8,
              aes(fill = region), alpha = 0.12) +
  geom_point(size = 2, alpha = 0.85) +
  scale_colour_manual(values = region_cols) + scale_fill_manual(values = region_cols) +
  annotate("text", x = -Inf, y = Inf, hjust = -0.05, vjust = c(1.5, 3.1),
           label = lab$label, family = "serif", size = 3.4,
           colour = region_cols[lab$region]) +
  labs(x = "Annual mean SST anomaly (°C)", y = "Kelp canopy (% of 2004–2013 mean)",
       title = "(b) Kelp vs. SST, one point per year") +
  coord_cartesian(ylim = c(0, NA)) +
  theme_poster

fig <- (p_sst / p_kelp + plot_layout(heights = c(1, 2))) | p_scatter
fig <- fig + plot_layout(widths = c(1.25, 1))
# type = "cairo" makes symbols like ° and – render correctly
ggsave("output/Fig_kelp_vs_SST.png", fig, width = 8.5, height = 6, dpi = 300, bg = "white",
       device = png, type = "cairo")
