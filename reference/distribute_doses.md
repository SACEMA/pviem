# Distribute doses

Distribute doses by allocating the number of babies who have received
exactly a given number of doses.

## Usage

``` r
distribute_doses(doses, pop_size = NULL, dd_assumption = "organised")
```

## Arguments

- doses:

  `[numeric]` A vector of doses to be distributed. The nth element
  represents the number of babies who received the nth dose.

- pop_size:

  `[numeric(1)]` A numeric value representing the population size. This
  value is typically the live births (number of babies born in a given
  year or month). This is only used if `dd_assumption` is "random".

- dd_assumption:

  As defined in
  [`compute_immunity()`](https://github.sacema.org/pviem/reference/compute_immunity.md).

## Value

`[numeric]` A vector of distributed doses. The nth element represents
the number of babies who have received exactly n doses.
