# data-raw/blend_composition.R
# Refrigerant blend compositions from the EPA SNAP table (saved as Excel).
# Source: https://www.epa.gov/snap/compositions-refrigerant-blends
# Run from the package root.

library(dplyr)
library(tidyr)

path <- "data-raw/epa_ref_blends.xlsx"

# Component names, in the order of worksheet columns C to V
components <- c(
  "HCFC-22", "HCFC-124", "HCFC-142b",
  "HFC-23", "HFC-32", "HFC-125", "HFC-134a", "HFC-143a", "HFC-152a", "HFC-227ea",
  "R-170", "R-290", "R-600", "R-600a", "R-1270", "R-601a",
  "HFO-1234yf", "HFO-1234ze(E)", "PFC-116", "PFC-218"
)

raw <- readxl::read_excel(
  path,
  skip = 3,  # three header rows
  col_names = c("trade_name", "blend", components),
  col_types = "text"
)

# Stop if the column order in a newer workbook no longer matches
headers <- readxl::read_excel(path, n_max = 3, col_names = FALSE, col_types = "text", .name_repair = "minimal")
stopifnot(
  ncol(headers) == 22,
  identical(trimws(unlist(headers[2, c(3, 8, 22)], use.names = FALSE)), c("22", "125", "PFC-218"))
)

# Blends without an ASHRAE number keep their trade name
long <- raw |>
  mutate(
    trade_name = stringr::str_squish(trade_name),
    blend = coalesce(stringr::str_squish(blend), trade_name)
  ) |>
  filter(!is.na(blend), !startsWith(blend, "(")) |>  # drop the lubricant footnote
  pivot_longer(all_of(components), names_to = "component", values_to = "percent_text") |>
  filter(!is.na(percent_text))

withheld <- long |> filter(is.na(suppressWarnings(as.numeric(percent_text))))
message("Excluded (not numeric): ", paste(withheld$blend, collapse = ", "))

# Documented corrections to the source table.
# R-426A: the 0.6 percent is listed as isobutane, but a safety data sheet for
# RS-24 gives isopentane (R-601a).
corrections <- tibble::tribble(
  ~blend,   ~component, ~corrected,
  "R-426A", "R-600a",   "R-601a"
)

blend_composition <- long |>
  anti_join(withheld, by = join_by(blend)) |>
  left_join(corrections, by = join_by(blend, component)) |>
  mutate(
    component = coalesce(corrected, component),
    mass_fraction = as.numeric(percent_text) / 100,
    source = if_else(
      is.na(corrected),
      "EPA SNAP, Compositions of Refrigerant Blends",
      "EPA SNAP, component corrected using an RS-24 safety data sheet"
    )
  ) |>
  select(blend, trade_name, component, mass_fraction, source)

totals <- blend_composition |>
  summarise(total_percent = 100 * sum(mass_fraction), .by = blend)
message("Blends that do not sum to 100 percent:")
print(filter(totals, abs(total_percent - 100) > 0.05), n = Inf)

message(nrow(totals), " blends, ", nrow(blend_composition), " rows")
readr::write_csv(blend_composition, "data-raw/blend_composition.csv", na = "")
