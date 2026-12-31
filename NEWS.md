# co2e (development version)

* Refrigerant blends are now supported. The new `blend_composition` dataset
  gives the components of 53 blends from the EPA SNAP table, and `gases`
  includes each blend with `is_blend = TRUE`.
* `gwp()`, `as_co2e()`, and `gwp_compare()` accept blends such as `"R-410A"`.
  Blend GWPs are mass-weighted means of component GWPs. A blend with a
  component that has no GWP for the requested report returns `NA`, and the
  `gwp()` warning names the missing components. At 100 years, 48 blends
  have a GWP in AR4, 41 in AR5, and 52 in AR6.
* In blends, isobutane, propylene, and isopentane are assumed to have a GWP of
  zero where no citable value exists. The `source` column of `gwp_values`
  names each component this was applied to.
* Added GWPs for HCFC-124 (AR4-AR6), HFO-1234yf and HFO-1234ze(E)
  (AR5-AR6), ethane, propane, and butane (AR4 at
  100 years, and AR6), and propylene (AR4 at 100 years).
* `standardize_gas()` now matches ASHRAE refrigerant numbers (`"R-134a"`) and
  blend trade names (`"Puron"`).

# co2e 0.1.0

* Initial release.
* `gwp()` looks up Global Warming Potential values by gas, IPCC Assessment
  Report (AR4-AR6), and time horizon (20, 100, 500 years).
* `as_co2e()` converts a mass of gas to CO2-equivalent.
* `gwp_compare()` compares a gas's GWP across assessment reports.
* `standardize_gas()` maps non-canonical gas names to canonical `gas_id`
  values using documented naming variants (no fuzzy matching).
* Bundled datasets: `gwp_values`, `gases`, `gas_synonyms`, with
  source-by-source provenance in `vignette("provenance")`.
