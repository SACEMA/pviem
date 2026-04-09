use("zeallot", "%<-%")

make_dummy_ri <- function(
  births,
  vs_info = prep_dummy_vs_info,
  max_na_rate = 0.25,
  seed = 42
) {
  set.seed(seed)

  max_na_size <- round(max_na_rate * nrow(births))
  dose_ref <- to_dt(vs_info)[,
    .(
      dose_ = dose,
      ref_ = c("live_births", dose[-.N]),
      na_size = if (max_na_size > 0) sample.int(max_na_size, .N, replace = TRUE) - 1 else 0
    ),
    by = vaccine
  ]

  df <- to_dt(births, copy = TRUE)
  data.table::setorderv(df, c("prov_code", "dist_code", "year", "month") %n% colnames(births))
  mdf <- data.table::copy(df)
  ydf <- df[, .(live_births = sum(live_births)), by = .(prov_code, dist_code, year)]
  nm <- nrow(mdf)
  ny <- nrow(ydf)

  for (i in seq_len(nrow(dose_ref))) {
    dose <- dose_ref[i, dose_]
    ref <- dose_ref[i, ref_]
    mna_size <- dose_ref[i, na_size]

    data.table::set(
      df,
      j = dose,
      value = round(df[[ref]] * (1 + pmax(pmin(rnorm(nm, mean = -0.025, sd = 0.25), 0.25), -0.5)))
    )
    data.table::set(mdf, j = dose, value = df[[dose]])
    ydose <- df[, .(dose_ = sum(.SD)), by = .(prov_code, dist_code, year), .SDcols = dose][, dose_]
    data.table::set(ydf, j = dose, value = ydose)

    # Inject missing values
    if (mna_size > 0) {
      data.table::set(mdf, i = sample.int(nm, size = mna_size), j = dose, value = NA)
      yna_size <- round(mna_size * ny / nm)
      if (yna_size > 0) {
        yp <- mdf[,
          .(dose_ = sum(is.na(.SD))),
          by = .(prov_code, dist_code, year),
          .SDcols = dose
        ][, dose_ / sum(dose_)]
        data.table::set(ydf, i = sample.int(ny, size = yna_size, prob = yp), j = dose, value = NA)
      }
    }
  }
  list(
    monthly_ri_data = data.table::setcolorder(mdf, "live_births", after = ncol(mdf)),
    yearly_ri_data = data.table::setcolorder(ydf, "live_births", after = ncol(ydf))
  )
}

make_dummy_monthly_births <- function(
  shapefile,
  year_range = c(2015, 2022),
  birth_range = c(100, 500),
  seed = 42
) {
  set.seed(seed)

  time_comp <- data.table::CJ(year = year_range[1]:year_range[2], month = 1:12)[,
    deg := 2 * pi * (1:.N) / 12 # 12 is the seasonal cycle length (months)
  ]
  df <- shapefile |> sf::st_drop_geometry()
  to_dt(df, in_place = TRUE)
  df <- df[, {
    base_live_births = birth_range[1] + sample.int(birth_range[2] - birth_range[1] + 1, .N, replace = TRUE)
    amplitude = base_live_births %/% 5
    .(
      prov_code = admin1_code,
      dist_code = admin2_code,
      base_live_births = base_live_births,
      beta_c = amplitude * cos(pi / 4),
      beta_s = amplitude * sin(pi / 4),
      sd_noise = base_live_births %/% 20
    )
  }][,
    data.table::copy(time_comp)[,
      live_births := {
        noise <- rnorm(n = .N, sd = sd_noise)
        seasonal_component <- beta_c * cos(deg) + beta_s * sin(deg)
        pmax.int(round(base_live_births + seasonal_component + noise), 0) # Ensure non-negative
      }
    ],
    by = .(prov_code, dist_code)
  ][, deg := NULL]
}

#------ Generate and save dummy ri and birth data
monthly_births <- make_dummy_monthly_births(
  fakeland,
  year_range = c(2010, 2020),
  birth_range = c(3000, 5000)
)
dummy_birth_seasonality = monthly_births[,
  .(live_births = mean(live_births)),
  by = .(prov_code, dist_code, month)
]
c(dummy_monthly_ri_data, dummy_yearly_ri_data) %<-% make_dummy_ri(monthly_births)

data.table::setDF(dummy_birth_seasonality)
data.table::setDF(dummy_monthly_ri_data)
data.table::setDF(dummy_yearly_ri_data)

data.table::fwrite(dummy_birth_seasonality, here::here("data-raw/dummy_birth_seasonality.csv"))
data.table::fwrite(dummy_monthly_ri_data, here::here("data-raw/dummy_monthly_ri_data.csv"))
data.table::fwrite(dummy_yearly_ri_data, here::here("data-raw/dummy_yearly_ri_data.csv"))

usethis::use_data(dummy_birth_seasonality, overwrite = TRUE, compress = "xz")
usethis::use_data(dummy_monthly_ri_data, overwrite = TRUE, compress = "xz")
usethis::use_data(dummy_yearly_ri_data, overwrite = TRUE, compress = "xz")
