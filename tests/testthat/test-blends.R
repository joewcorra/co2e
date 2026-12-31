test_that("gwp() returns the mass-weighted mean of a blend's components", {
  # R-410A is 50% HFC-32 (675) and 50% HFC-125 (3500) in AR4
  expect_equal(gwp("R-410A", ar = "AR4", horizon = 100), 2087.5)
})

test_that("gwp() returns NA and names the components a blend is missing", {
  expect_warning(
    result <- gwp("R-448A", ar = "AR4", horizon = 100),
    "R-448A has components with no AR4 100-year GWP: HFO-1234yf, HFO-1234ze(E)",
    fixed = TRUE
  )
  expect_true(is.na(result))
})

test_that("gwp_compare() leaves out reports that do not cover a blend", {
  expect_equal(gwp_compare("R-448A")$ar, c("AR5", "AR6"))
})

test_that("as_co2e() converts a mass of a blend", {
  expect_equal(as_co2e(10, gas = "R-410A", ar = "AR4", horizon = 100), 20875)
})

test_that("blend mass fractions sum to 1, except Free Zone", {
  totals <- tapply(
    blend_composition$mass_fraction,
    blend_composition$blend,
    sum
  )
  is_free_zone <- names(totals) == "Free Zone"

  # The other 2% of Free Zone is a lubricant
  expect_equal(totals[["Free Zone"]], 0.98)
  expect_true(all(abs(totals[!is_free_zone] - 1) < 1e-6))
})

test_that("trace hydrocarbons are assumed to be zero, and labelled", {
  # R-422D is 65.1% HFC-125, 31.5% HFC-134a and 3.4% isobutane (assumed zero)
  expect_equal(
    gwp("R-422D", ar = "AR6", horizon = 100),
    0.651 * 3740 + 0.315 * 1530
  )

  sources <- gwp_values$source[gwp_values$gas_id == "R-422D"]
  expect_match(sources, "assumes zero GWP for R-600a", fixed = TRUE)
})

test_that("the zero assumption is not applied to R-441A", {
  expect_false("R-441A" %in% gwp_values$gas_id)
})
