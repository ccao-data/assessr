# Load the ratios sample dataset for testing
data("ratios_sample")
# Extract the components of the dataframe as vectors
ratio <- ratios_sample$ratio
sale_price <- ratios_sample$sale_price
assessed <- ratios_sample$assessed

# Load example VEI data from Table 10.1 of the 2026 IAAO Standard on Ratio
# Studies. Expected values come from Appendix E.6
vei_data <- read.csv(
  rprojroot::find_testthat_root_file("data/vei_data.csv")
)
vei_assessed <- vei_data$assessed_value
vei_sale_price <- vei_data$sale_price


##### TEST COD CI #####

# Calculate PRB CI
cod_ci_out_95 <- cod_ci(ratio, nboot = 1000)
cod_ci_out_80 <- cod_ci(ratio, nboot = 1000, alpha = 0.2)

test_that("returns expected type", {
  expect_type(cod_ci_out_95, "double")
  expect_vector(cod_ci_out_95)
  expect_named(cod_ci_out_95)
})

test_that("output equal to expected", {
  expect_equal(cod_ci_out_95, c(16.49595, 18.84529),
    tolerance = 0.04, ignore_attr = TRUE
  )
  expect_equal(cod_ci_out_80, c(16.83710, 18.79953),
    tolerance = 0.04, ignore_attr = TRUE
  )
})

test_that("bad input data stops execution", {
  expect_error(cod_ci(numeric(0)))
  expect_error(cod_ci(numeric(10)))
  expect_error(cod_ci(c(ratio, Inf)))
  expect_error(cod_ci(data.frame(ratio)))
  expect_error(cod_ci(c(ratio, NaN)))
  expect_error(cod_ci(c(ratio, "2")))
  expect_error(cod_ci(ratio, na.rm = "yes"))
})

test_that("incomplete data returns NAs unless removed", {
  expect_equal(
    cod_ci(c(ratio, NA)),
    NA_real_
  )
  expect_equal(
    cod_ci(c(ratio, NA), nboot = 1000, na.rm = TRUE),
    c(16.49595, 18.84529),
    tolerance = 0.04,
    ignore_attr = TRUE
  )
})


##### TEST PRD CI #####

# Calculate PRB CI
prd_ci_out_95 <- prd_ci(assessed, sale_price, nboot = 1000)
prd_ci_out_80 <- prd_ci(assessed, sale_price, nboot = 1000, alpha = 0.2)

test_that("returns expected type", {
  expect_type(prd_ci_out_95, "double")
  expect_vector(prd_ci_out_95)
  expect_named(prd_ci_out_95)
})

test_that("output equal to expected", {
  expect_equal(prd_ci_out_95, c(1.034447, 1.062625),
    tolerance = 0.04, ignore_attr = TRUE
  )
  expect_equal(prd_ci_out_80, c(1.038444, 1.058439),
    tolerance = 0.04, ignore_attr = TRUE
  )
})

test_that("bad input data stops execution", {
  expect_error(prd_ci(numeric(0)))
  expect_error(prd_ci(numeric(10), numeric(10)))
  expect_error(prd_ci(c(assessed, Inf), c(sale_price, 0)))
  expect_error(prd_ci(assessed, c(sale_price, 10e5)))
  expect_error(prd_ci(data.frame(assessed), sale_price))
  expect_error(prd_ci(c(assessed, NaN), c(sale_price, 1)))
  expect_error(prd_ci(c(assessed, "2"), c(sale_price, 1)))
  expect_error(prd_ci(assessed, sale_price, na.rm = "yes"))
})

test_that("incomplete data returns NAs unless removed", {
  expect_equal(
    prd_ci(c(assessed, NA), c(sale_price, 10e5)),
    NA_real_
  )
  expect_equal(
    prd_ci(c(assessed, NA), c(sale_price, 10e5), na.rm = TRUE),
    c(1.034447, 1.062625),
    tolerance = 0.04,
    ignore_attr = TRUE
  )
})


##### TEST PRB CI #####

# Calculate PRB CI
prb_ci_out_95 <- prb_ci(assessed, sale_price)
prb_ci_out_80 <- prb_ci(assessed, sale_price, alpha = 0.2)

test_that("returns expected type", {
  expect_type(prb_ci_out_95, "double")
  expect_vector(prb_ci_out_95)
  expect_named(prb_ci_out_95)
})

test_that("output equal to expected", {
  expect_equal(prb_ci_out_95, c(-0.01404379, 0.01899536),
    tolerance = 0.04, ignore_attr = TRUE
  )
  expect_equal(prb_ci_out_80, c(-0.00831969, 0.01327127),
    tolerance = 0.04, ignore_attr = TRUE
  )
})

test_that("bad input data stops execution", {
  expect_error(prb_ci(numeric(0)))
  expect_error(prb_ci(numeric(10), numeric(10)))
  expect_error(prb_ci(c(assessed, Inf), c(sale_price, 0)))
  expect_error(prb_ci(assessed, c(sale_price, 10e5)))
  expect_error(prb_ci(data.frame(assessed), sale_price))
  expect_error(prb_ci(c(assessed, NaN), c(sale_price, 1)))
  expect_error(prb_ci(c(assessed, "2"), c(sale_price, 1)))
  expect_error(prb_ci(assessed, sale_price, na.rm = "yes"))
})

test_that("incomplete data returns NAs unless removed", {
  expect_equal(
    prb_ci(c(assessed, NA), c(sale_price, 10e5)),
    NA_real_
  )
  expect_equal(
    prb_ci(c(assessed, NA), c(sale_price, 10e5), na.rm = TRUE),
    c(-0.01404379, 0.01899536),
    tolerance = 0.04,
    ignore_attr = TRUE
  )
})


##### TEST VEI CI #####

# Calculate VEI CI
vei_ci_out_90 <- vei_ci(assessed, sale_price)
vei_ci_out_80 <- vei_ci(assessed, sale_price, alpha = 0.2)

test_that("returns expected type", {
  expect_type(vei_ci_out_90, "double")
  expect_vector(vei_ci_out_90)
  expect_length(vei_ci_out_90, 2)
  expect_named(vei_ci_out_90, c("5%", "95%"))
  expect_named(vei_ci_out_80, c("10%", "90%"))
})

test_that("output equal to expected", {
  expect_equal(vei_ci_out_90, c(-10.657814, 4.681960),
    tolerance = 1e-6, ignore_attr = TRUE
  )
  expect_equal(vei_ci_out_80, c(-8.963751, 2.987897),
    tolerance = 1e-6, ignore_attr = TRUE
  )
  # CI brackets the VEI point estimate
  vei_out <- vei(assessed, sale_price)
  expect_lt(vei_ci_out_90[[1]], vei_out)
  expect_gt(vei_ci_out_90[[2]], vei_out)
})

test_that("VEI CI matches IAAO example (Table E.6.2)", {
  ci <- vei_ci(vei_assessed, vei_sale_price)
  expect_equal(round(unname(ci), 2), c(29.52, 67.54))
  expect_equal(
    round(calc_vei(vei_assessed, vei_sale_price)$groups$se[c(1, 4)], 5),
    c(0.07224, 0.06957)
  )
})

test_that("bad input data stops execution", {
  expect_error(vei_ci(numeric(0)))
  expect_error(vei_ci(numeric(10), numeric(10)))
  expect_error(vei_ci(c(assessed, Inf), c(sale_price, 0)))
  expect_error(vei_ci(assessed, c(sale_price, 10e5)))
  expect_error(vei_ci(data.frame(assessed), sale_price))
  expect_error(vei_ci(c(assessed, NaN), c(sale_price, 1)))
  expect_error(vei_ci(c(assessed, "2"), c(sale_price, 1)))
  expect_error(vei_ci(assessed, sale_price, na.rm = "yes"))
  expect_error(vei_ci(assessed, sale_price, alpha = 1.5))
})

test_that("incomplete data returns NAs unless removed", {
  expect_equal(
    vei_ci(c(assessed, NA), c(sale_price, 10e5)),
    NA_real_
  )
  expect_equal(
    vei_ci(c(assessed, NA), c(sale_price, 10e5), na.rm = TRUE),
    c(-10.657814, 4.681960),
    tolerance = 1e-6,
    ignore_attr = TRUE
  )
})

test_that("samples under 20 observations return NA with a warning", {
  expect_warning(
    expect_equal(
      unname(vei_ci(assessed[1:19], sale_price[1:19])),
      c(NA_real_, NA_real_)
    ),
    "at least 20 observations"
  )
})
