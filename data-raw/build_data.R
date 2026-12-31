library(dplyr)
library(tidyr)
library(readr)

# ---- Read source data ----
# Sources (see individual CSV headers / package vignette for full provenance):
#   - gwp_shortlist_epa.csv:   EPA/data.gov IPCC AR4-AR6 GWPs, doi:10.23719/1529821,
#                              plus AR6 methane fossil/non-fossil rows from GHG
#                              Protocol Global Warming Potential Values (Aug 2024), and
#                              AR6 HFO-1234ze(E) from IPCC AR6 Table 7.SM.7, and
#                              AR4 hydrocarbons from IPCC AR4 WGI Table 2.15
#   - gas_identity.csv:        formula/CAS from IPCC AR6 WGI Ch.7 SM Table 7.SM.7
#                              (chrisroadmap/ar6 CSV mirror); gas_group assigned manually
#   - gas_synonyms_seed.csv:   documented naming variants from GHG Protocol footnotes,
#                              AR6 Table 7.SM.7, and EPA/data.gov naming, plus ASHRAE
#                              refrigerant numbers
#   - blend_composition.csv:   EPA SNAP refrigerant blend compositions, written by
#                              data-raw/blend_composition.R

gwp_wide <- read_csv("data-raw/gwp_shortlist_epa.csv", show_col_types = FALSE)
gas_identity <- read_csv("data-raw/gas_identity.csv", show_col_types = FALSE)
gas_synonyms <- read_csv("data-raw/gas_synonyms_seed.csv", show_col_types = FALSE)
blend_composition <- read_csv("data-raw/blend_composition.csv", show_col_types = FALSE)

# ---- Build blend_composition ----

blend_composition <- blend_composition |>
  mutate(
    trade_name = stringr::str_remove_all(trade_name, "\u00ae"),  # keep data ASCII
    mass_fraction = round(mass_fraction, 6)  # drop floating-point noise from Excel
  )

# ---- Build gwp_values (long format: one row per gas x AR x horizon) ----

substance_gwp <- gwp_wide |>
  select(-epa_name) |>
  pivot_longer(
    cols = -c(gas_id, source),
    names_to = c("ar", "horizon"),
    names_sep = "-",
    values_to = "gwp"
  ) |>
  mutate(
    horizon = as.integer(horizon)
  ) |>
  filter(!is.na(gwp)) |>
  relocate(gas_id, ar, horizon, gwp, source)

## ---- Calculate blend GWPs ----
# Mass-weighted mean of component GWPs. A component with no GWP makes the total
# NA, so an incomplete blend is dropped rather than given a partial total.
# The 2 percent lubricant in Free Zone is not listed, so it counts as zero.
#
# Trace hydrocarbons with no citable GWP are assumed to be zero. R-441A is
# excluded because it is all hydrocarbon, so the assumption would matter.

ASSUMED_ZERO <- c("R-600a", "R-1270", "R-601a")
NO_ASSUMPTION <- "R-441A"

blend_gwp <- blend_composition |>
  select(blend, component, mass_fraction) |>
  cross_join(distinct(substance_gwp, ar, horizon)) |>
  left_join(
    select(substance_gwp, -source),
    by = join_by(component == gas_id, ar, horizon)
  ) |>
  mutate(
    is_assumed_zero = is.na(gwp) &
      component %in% ASSUMED_ZERO &
      !blend %in% NO_ASSUMPTION,
    gwp = if_else(is_assumed_zero, 0, gwp)
  ) |>
  summarise(
    assumed = paste(component[is_assumed_zero], collapse = ", "),
    gwp = round(sum(mass_fraction * gwp), 6),
    .by = c(blend, ar, horizon)
  ) |>
  filter(!is.na(gwp)) |>
  mutate(
    source = paste(
      "Calculated by co2e: mass-weighted mean of component GWPs,",
      "composition from EPA SNAP (see blend_composition)"
    ),
    source = if_else(
      assumed == "",
      source,
      paste0(source, "; assumes zero GWP for ", assumed)
    )
  ) |>
  select(-assumed) |>
  rename(gas_id = blend)

gwp_values <- bind_rows(substance_gwp, blend_gwp)

# ---- Build gases (identity table) ----

blend_identity <- blend_composition |>
  distinct(gas_id = blend) |>
  mutate(
    gas_group = "blend",
    is_blend = TRUE
  )

gases <- gas_identity |>
  mutate(is_blend = FALSE) |>
  bind_rows(blend_identity) |>
  select(gas_id, formula, cas, gas_group, is_blend)

# ---- Build gas_synonyms ----
# Combine the documented naming-variant seed file with each gas's EPA/data.gov
# name and each blend's trade names

epa_name_synonyms <- gwp_wide |>
  filter(!is.na(epa_name)) |>
  distinct(gas_id, epa_name) |>
  mutate(
    synonym_type = "epa_name",
    note = "EPA/data.gov Federal LCA Commons name"
  ) |>
  rename(synonym = epa_name)

# "GHG" (R-406A) is left out: it usually means "greenhouse gas" in a dataset
trade_name_synonyms <- blend_composition |>
  distinct(gas_id = blend, synonym = trade_name) |>
  separate_longer_delim(synonym, delim = stringr::regex(",\\s*|/")) |>
  filter(
    !is.na(synonym),
    synonym != gas_id,
    synonym != "GHG"
  ) |>
  mutate(
    synonym_type = "trade_name",
    note = "Trade name in EPA SNAP, Compositions of Refrigerant Blends"
  )

gas_synonyms <- bind_rows(
  gas_synonyms,
  epa_name_synonyms,
  trade_name_synonyms
) |>
  distinct(gas_id, synonym, .keep_all = TRUE)

# ---- Save as package data ----

usethis::use_data(gwp_values, overwrite = TRUE)
usethis::use_data(gases, overwrite = TRUE)
usethis::use_data(gas_synonyms, overwrite = TRUE)
usethis::use_data(blend_composition, overwrite = TRUE)
