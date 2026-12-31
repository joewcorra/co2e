# Open issues

Each section can be pasted into a GitHub issue: the heading is the title, the
rest is the body. <https://github.com/joewcorra/co2e/issues/new>

## Replace the zero GWP assumption if values are published

Isobutane (R-600a), propylene (R-1270), and isopentane (R-601a) are assumed to
be zero in blends where no citable GWP exists. See "Components assumed to be
zero" in the provenance vignette. R-441A returns `NA` in every report because
the assumption would matter there.

Already checked: the EPA/data.gov dataset, IPCC AR4 Table 2.15 (propylene only),
and IPCC AR6 Table 7.SM.7. A German Environment Agency table gives isobutane as
3 in AR4, but AR4 Table 2.15 does not list it.

- [ ] If a citable value turns up, add it to `data-raw/gwp_shortlist_epa.csv`
      with its `source`, then rerun `data-raw/build_data.R`. A published value
      replaces the assumption automatically.

## Verify the ASHRAE refrigerant numbers

The 31 `ashrae_number` rows in `data-raw/gas_synonyms_seed.csv` were written
from general knowledge, not copied from a source.

- [ ] Check each row against ASHRAE Standard 34 or another published list.
- [ ] Record that source in the `note` column and in `vignettes/provenance.Rmd`.

Check the less regular ones first: R-744 (CO2), R-744A (N2O), R-50 (CH4),
R-12B1 (Halon-1211), R-13B1 (Halon-1301), R-C318 (PFC-C-318), and R-43-10mee.
