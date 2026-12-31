#' Look up a greenhouse gas's Global Warming Potential
#'
#' Returns the GWP for one or more gases or refrigerant blends from a given
#' IPCC Assessment Report and time horizon. Vectorized over `gas`.
#'
#' Blend GWPs are the mass-weighted mean of the component GWPs; see
#' [blend_composition]. A blend with any component that has no GWP for
#' the requested report and horizon returns `NA`, and the warning names the missing components.
#' Isobutane, propylene, and isopentane are assumed to be zero in blends where
#' no citable GWP exists; see [gwp_values].
#'
#' @param gas Character vector of gas identifiers (e.g. `"HFC-134a"` or
#'   `"R-410A"`). Must match `gases$gas_id` exactly - use [standardize_gas()]
#'   first if your input data uses non-canonical names.
#' @param ar Assessment report: one of `"AR4"`, `"AR5"`, `"AR6"`.
#' @param horizon Time horizon in years: one of `20`, `100`, `500`.
#'
#' @return A numeric vector the same length as `gas`. Returns `NA` with a
#'   warning for any gas/AR/horizon combination not present in `gwp_values`.
#'
#' @examples
#' gwp("HFC-134a", ar = "AR6", horizon = 100)
#' gwp(c("CO2", "CH4", "HFC-32"), ar = "AR5", horizon = 100)
#' gwp("R-410A", ar = "AR4", horizon = 100)
#'
#' @export
gwp <- function(gas, ar = "AR6", horizon = 100) {
  lookup <- tibble::tibble(
    gas_id = gas,
    ar = ar,
    horizon = horizon
  ) |>
    dplyr::left_join(
      co2e::gwp_values,
      by = c("gas_id", "ar", "horizon")
    )

  unmatched <- lookup$gas_id[is.na(lookup$gwp)]
  if (length(unmatched) > 0) {
    warning(
      "No GWP found for: ", paste(unique(unmatched), collapse = ", "),
      " (ar = ", unique(ar), ", horizon = ", unique(horizon), ")",
      describe_missing_components(lookup[is.na(lookup$gwp), ])
    )
  }

  lookup$gwp
}

#' Describe blend components that have no GWP
#'
#' @param lookup Tibble of failed lookups with columns `gas_id`, `ar`, and
#'   `horizon`.
#' @return A string to append to a warning, one clause per blend and
#'   report/horizon with components absent from `gwp_values`; empty if there
#'   are none.
#' @keywords internal
describe_missing_components <- function(lookup) {
  missing <- co2e::blend_composition |>
    dplyr::inner_join(
      dplyr::distinct(lookup, .data$gas_id, .data$ar, .data$horizon),
      by = c("blend" = "gas_id"),
      relationship = "many-to-many"
    ) |>
    dplyr::anti_join(
      co2e::gwp_values,
      by = c("component" = "gas_id", "ar", "horizon")
    ) |>
    dplyr::summarise(
      text = paste(.data$component, collapse = ", "),
      .by = c("blend", "ar", "horizon")
    )

  paste0(
    "\n", missing$blend, " has components with no ",
    missing$ar, " ", missing$horizon, "-year GWP: ", missing$text,
    recycle0 = TRUE
  ) |>
    paste(collapse = "")
}
