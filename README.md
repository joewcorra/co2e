# co2e

<!-- badges: start -->
[![R-CMD-check](https://github.com/joewcorra/co2e/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/joewcorra/co2e/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

Curated IPCC Global Warming Potential (GWP) values, gas name
standardization, and CO2-equivalent conversion for R.

Values come mainly from the EPA/data.gov compilation of IPCC AR4-AR6 GWPs,
with documented additions from IPCC and GHG Protocol tables. Blend GWPs are
calculated from their components. See
`vignette("provenance", package = "co2e")` for source-by-source notes.

## Installation

```r
# install.packages("devtools")
devtools::install_github("joewcorra/co2e")
```

## Usage

```r
library(co2e)

# Convert a mass of gas to CO2-equivalent
as_co2e(10, gas = "HFC-134a", ar = "AR6", horizon = 100)

# Look up a GWP directly
gwp(c("CO2", "CH4", "HFC-32"), ar = "AR6", horizon = 100)

# Refrigerant blends work the same way
gwp("R-410A", ar = "AR4", horizon = 100)

# Compare a gas's GWP across assessment reports
gwp_compare("CFC-11")

# Standardize non-canonical gas names before lookup
standardize_gas(c("HFC-134a", "R-134a", "Puron", "not a real gas"))
```

`standardize_gas()` matches against canonical gas IDs and documented
naming variants (IUPAC/common names, per-report naming changes, EPA/data.gov
naming, ASHRAE refrigerant numbers, and blend trade names). Anything else
returns `"unmatched"`; names are never guessed.

## Scope

- Single substances, plus 53 refrigerant blends from the EPA SNAP table
  (`blend_composition`). Blend GWPs are calculated from component GWPs.
  At 100 years, 48 blends have one in AR4, 41 in AR5, and 52 in AR6. The rest
  contain a component with no GWP for that report and return `NA` with a
  warning. Trace isobutane, propylene, and isopentane are assumed to be zero
  where no citable GWP exists; the `source` column says where.
- GWP values for the 20-, 100-, and 500-year time horizons across AR4,
  AR5, and AR6.

## License

MIT © Joe Corra
