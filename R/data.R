#' Global Warming Potential values by gas, assessment report, and horizon
#'
#' Long-format lookup table: one row per gas x IPCC Assessment Report x time
#' horizon.
#'
#' Refrigerant blend values are calculated, not published: each is the
#' mass-weighted mean of the blend's component GWPs, using the mass fractions
#' in [blend_composition]. A blend is included only when every component has a
#' GWP for that report and horizon, with one exception: isobutane, propylene, and
#' isopentane are assumed to be zero where no citable GWP exists. The `source`
#' column names any component assumed to be zero.
#'
#' @format A tibble with columns:
#' \describe{
#'   \item{gas_id}{Canonical gas identifier, joins to `gases$gas_id`.}
#'   \item{ar}{Assessment report: `"AR4"`, `"AR5"`, or `"AR6"`.}
#'   \item{horizon}{Time horizon in years: `20`, `100`, or `500`.}
#'   \item{gwp}{Global Warming Potential (dimensionless, relative to CO2).}
#'   \item{source}{Citation for this row's value, or a note that it was
#'     calculated from blend components.}
#' }
#' @source EPA/data.gov IPCC AR4-AR6 GWPs, doi:10.23719/1529821; AR6 methane
#'   fossil/non-fossil split from GHG Protocol Global Warming Potential
#'   Values (August 2024); AR6 HFO-1234ze(E) from IPCC AR6 WGI Chapter 7
#'   Supplementary Material, Table 7.SM.7; AR4 ethane, propane, butane, and
#'   propylene from IPCC AR4 WGI Chapter 2, Table 2.15. Blend compositions from EPA SNAP,
#'   <https://www.epa.gov/snap/compositions-refrigerant-blends>.
"gwp_values"

#' Gas identity reference table
#'
#' One row per substance or refrigerant blend covered by the package.
#'
#' @format A tibble with columns:
#' \describe{
#'   \item{gas_id}{Canonical gas identifier. For blends, the ASHRAE number
#'     (e.g. `"R-410A"`), or the trade name if there is no number.}
#'   \item{formula}{Chemical formula; `NA` for blends.}
#'   \item{cas}{CAS Registry Number; `NA` for blends.}
#'   \item{gas_group}{One of `"HFC"`, `"HCFC"`, `"CFC"`, `"halon"`, `"PFC"`,
#'     `"HFO"`, `"hydrocarbon"`, `"blend"`, `"other"`.}
#'   \item{is_blend}{Logical; `TRUE` for refrigerant blends. Not every blend
#'     has a GWP in [gwp_values].}
#' }
#' @source Formula and CAS from IPCC AR6 WGI Chapter 7 Supplementary
#'   Material, Table 7.SM.7. Blends from EPA SNAP,
#'   <https://www.epa.gov/snap/compositions-refrigerant-blends>.
"gases"

#' Gas name synonyms
#'
#' Alternate names each gas is known by, for use with [standardize_gas()].
#'
#' @format A tibble with columns:
#' \describe{
#'   \item{gas_id}{Canonical gas identifier, joins to `gases$gas_id`.}
#'   \item{synonym}{An alternate name.}
#'   \item{synonym_type}{One of `"common_name"`, `"ar_naming_variant"`,
#'     `"formatting_variant"`, `"epa_name"`, `"ashrae_number"`,
#'     `"trade_name"`.}
#'   \item{note}{Free-text provenance/context for this synonym.}
#' }
#' @source Documented naming variants from GHG Protocol Global Warming
#'   Potential Values (August 2024) footnotes, IPCC AR6 Table 7.SM.7, and
#'   EPA/data.gov naming; ASHRAE refrigerant numbers; blend trade names from
#'   EPA SNAP.
"gas_synonyms"

#' Refrigerant blend compositions
#'
#' Components of each refrigerant blend by mass: one row per blend x
#' component.
#'
#' Mass fractions sum to 1 for every blend except Free Zone, whose remaining
#' 2 percent is a lubricant. Some components have no GWP in [gwp_values] for some or all reports. A blend
#' has a GWP only for the reports and horizons that cover all of its components,
#' except that isobutane, propylene, and isopentane are assumed to be zero where
#' no citable GWP exists. R-441A, which is all hydrocarbon, has no GWP because
#' that assumption would matter there.
#'
#' @format A tibble with columns:
#' \describe{
#'   \item{blend}{Blend identifier, joins to `gases$gas_id`.}
#'   \item{trade_name}{Trade name or names as listed by EPA; `NA` if none.}
#'   \item{component}{Component name. Joins to `gases$gas_id` where the
#'     package covers that substance.}
#'   \item{mass_fraction}{Share of the blend by mass, from 0 to 1.}
#'   \item{source}{Citation for this row, noting any correction.}
#' }
#' @source EPA SNAP, Compositions of Refrigerant Blends,
#'   <https://www.epa.gov/snap/compositions-refrigerant-blends>. One R-426A
#'   component is corrected from isobutane to isopentane using an RS-24
#'   safety data sheet.
"blend_composition"
