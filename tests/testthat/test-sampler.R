test_that("Positional sampler works", {
  r <- c(0.5, 0.4, NA, 0.8, NA, 0.2, Inf, 1.2, 0, NaN)
  na_idx <- which(is.na(r))
  notnull_idx <- which(is.finite(r) & r != 0)

  pos_sampler <- \(method, bandwidth = 1.) positional_sampler(r, na_idx, notnull_idx, bandwidth, method)

  expect_length(pos_sampler(method = "position"), length(na_idx))
  expect_length(pos_sampler(method = "gaussian"), length(na_idx))
  expect_in(pos_sampler(method = "position"), r[notnull_idx])
  expect_in(pos_sampler(method = "gaussian"), r[notnull_idx])
  expect_error(pos_sampler(method = "unknown"), class = "error")
})

test_that("Custom sampler works", {
  r <- c(0.5, 0.4, NA, 0.8, NA, 0.2, Inf, 1.2, 0, NaN)
  na_idx <- which(is.na(r))
  notnull_idx <- which(is.finite(r) & r != 0)

  cust_sampler <- \(fun, ...) custom_sampler(r, na_idx, notnull_idx, fun, ...)

  expect_length(cust_sampler(\(r, na_idx, notnull_idx) mean(r[notnull_idx])), 1)
  expect_length(cust_sampler(\(r, na_idx, notnull_idx) sample(r[notnull_idx], length(na_idx), T)), length(na_idx))
  expect_equal(cust_sampler(\(r, na_idx, notnull_idx) mean(r[notnull_idx])), mean(r[notnull_idx]))
  expect_error(
    cust_sampler(\(r, na_idx, notnull_idx) r),
    regexp = "\\bcustom\\b.*\\bsingle value or vector\\b",
    class = 'pviem_bad_arg_error'
    # "must return single value or vector of same length as"
  )
  expect_error(cust_sampler(\(r, na_idx) r)) # missing notnull_idx arg
})

test_that("Sampler works", {
  x = c(10, 12, NA, 24, NA, 0, 15, 30, 0, NA)
  den = c(15, NA, 30, 16, 40, 25, 0, 25, 30, 20)
  den1 = c(15, NA, 30, 16, 40, 25, 0, 25, 30, NA)
  den2 = c(NA, NA, 10, NA, 13, 15, NA, NA, 0, 20)
  r <- x / den
  r1 <- x / den1
  r2 <- x / den2
  na_idx <- which(is.na(x))
  notnull_idx <- which(is.finite(r) & x != 0)
  notnull_idx2 <- which(is.finite(r2) & x != 0)
  notna_idx <- which(is.finite(r))

  sampler_test <- function(r, den, imp_mode, sp_mode, bw = 1.0, z.rm = TRUE, ...) {
    sampler(r, x, den, imputation_mode = imp_mode, sample_mode = sp_mode, bandwidth = bw, zero.rm = z.rm, ...)
  }

  expect_error(
    sampler_test(r1, den1, "stochastic", "uniform"),
    regexp = "numerator and denominator are missing",
    class = "pviem_condition_fail_error"
  )
  expect_error(
    sampler_test(r2, den2, "stochastic", "uniform"),
    regexp = "No valid ratio",
    class = "pviem_condition_fail_error"
  )
  expect_no_failure(sampler_test(r2, den2, "stochastic", "uniform", z.rm = FALSE))
  # expect_equal(sampler_test(r2, den2, "stochastic", "uniform", z.rm=FALSE)[na_idx], rep(0, length(na_idx)))
  expect_equal(sampler_test(r, den, "stochastic", "uniform")[notnull_idx], x[notnull_idx])
  expect_equal(
    sampler_test(r, den, "deterministic", "mean"),
    sampler_test(r, den, "custom", \(r, na_idx, notnull_idx) mean(r[notnull_idx]))
  )
  expect_equal(
    sampler_test(r, den, "deterministic", "mean")[na_idx],
    (mean(r[notnull_idx]) * den[na_idx]) |> round()
  )
  # expect_error(sampler_test(r, den, "stochastic", "gaussian", bandwidth=-1), "bandwidth should be a positive value")

  expect_in(
    sampler_test(r, den, "stochastic", "uniform")[na_idx],
    (r[notnull_idx] %o% den[na_idx]) |> as.list() |> unlist() |> round() |> unique()
  )
  expect_in(
    sampler_test(r, den, "stochastic", "gaussian")[na_idx],
    (r[notnull_idx] %o% den[na_idx]) |> as.list() |> unlist() |> round() |> unique()
  )

  expect_error(
    sampler_test(r, den, "stochastic", "mean"),
    regexp = "\\bstochastic\\b.*\\bone of\\b",
    class = 'pviem_bad_arg_error'
  )
  expect_error(
    sampler_test(r, den, "deterministic", "uniform"),
    regexp = "\\bdeterministic\\b.*\\bone of\\b",
    class = 'pviem_bad_arg_error'
  )
  expect_error(sampler_test(r, den, "custom", mean)) # mean is not a function of the right form
  expect_error(sampler_test(r, den, "custom", "mean")) # mean is not a function
  expect_error(sampler_test(r, den, "unknown", "unknown")) # unknown imputation mode
})
