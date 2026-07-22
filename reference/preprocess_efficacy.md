# Preprocess vaccine efficacy data

Transforms the vaccine efficacy data to ensure that all vaccine efficacy
values are n-doses efficacy.

## Usage

``` r
preprocess_efficacy(efficacy, vs_info)
```

## Arguments

- efficacy:

  `[data.frame]` Vaccine doses efficacy estimates table which is
  structured as
  [efficacy_default](http://github.sacema.org/pviem/reference/efficacy_default.md).

- vs_info:

  `[data.frame]` The raw vaccination schedule table which is structured
  as
  [dummy_vs_info](http://github.sacema.org/pviem/reference/dummy_vs_info.md)
  or the preprocessed table when applying
  [`preprocess_vs_info()`](http://github.sacema.org/pviem/reference/preprocess_vs_info.md)
  to the raw table, structured as
  [prep_dummy_vs_info](http://github.sacema.org/pviem/reference/prep_dummy_vs_info.md).

## Value

`[data.frame]` Vaccine doses efficacy estimates table preprocessed which
is structured as
[prep_dummy_efficacy](http://github.sacema.org/pviem/reference/prep_dummy_efficacy.md).

## See also

[`preprocess_vs_info()`](http://github.sacema.org/pviem/reference/preprocess_vs_info.md),
[efficacy_default](http://github.sacema.org/pviem/reference/efficacy_default.md),
[prep_dummy_efficacy](http://github.sacema.org/pviem/reference/prep_dummy_efficacy.md),
[`compute_immunity_samples()`](http://github.sacema.org/pviem/reference/compute_immunity_sample.md)
