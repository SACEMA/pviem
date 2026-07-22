# Preprocess vaccination schedule

Transform the vaccination schedule data frame to a format suitable for
further processing and convert the age to years.

## Usage

``` r
preprocess_vs_info(vs_info)
```

## Arguments

- vs_info:

  `[data.frame]` The vaccination schedule table structured as
  [dummy_vs_info](http://github.sacema.org/pviem/reference/dummy_vs_info.md).

## Value

`[data.frame]` The vaccination schedule table structured as
[prep_dummy_vs_info](http://github.sacema.org/pviem/reference/prep_dummy_vs_info.md).

## See also

[`preprocess_efficacy()`](http://github.sacema.org/pviem/reference/preprocess_efficacy.md),
[dummy_vs_info](http://github.sacema.org/pviem/reference/dummy_vs_info.md),
[prep_dummy_vs_info](http://github.sacema.org/pviem/reference/prep_dummy_vs_info.md),
[`compute_immunity_samples()`](http://github.sacema.org/pviem/reference/compute_immunity_sample.md)
