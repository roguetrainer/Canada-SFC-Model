# Statistics Canada Data Extraction for Canadian SFC Model
# This script extracts the necessary calibration data from Statistics Canada API
# 
# Statistics Canada Web Data Service API documentation:
# https://www.statcan.gc.ca/en/developers/wds/user-guide
#
# Last change: October 29, 2025

################################################################################
# LOAD REQUIRED LIBRARIES
################################################################################

if(!require("httr")) install.packages("httr")
if(!require("jsonlite")) install.packages("jsonlite")
if(!require("dplyr")) install.packages("dplyr")
if(!require("tidyr")) install.packages("tidyr")

library(httr)
library(jsonlite)
library(dplyr)
library(tidyr)

################################################################################
# STATISTICS CANADA API FUNCTIONS
################################################################################

# Base URL for Statistics Canada API
STATCAN_BASE_URL <- "https://www150.statcan.gc.ca/t1/wds/rest"

#' Get data from Statistics Canada table
#' 
#' @param table_id Statistics Canada table number (e.g., "36-10-0104-01")
#' @param start_date Start date in YYYY-MM-DD format
#' @param end_date End date in YYYY-MM-DD format
#' @return Data frame with requested data
get_statcan_data <- function(table_id, start_date = NULL, end_date = NULL) {
  
  # Construct API URL
  url <- paste0(STATCAN_BASE_URL, "/getDataFromVectorsAndLatestNPeriods")
  
  # For simplicity, we'll use the bulk data download approach
  # In production, you'd want to use specific vector IDs
  
  # Alternative: use the CSV download endpoint
  csv_url <- paste0("https://www150.statcan.gc.ca/t1/tbl1/en/dtl!downloadDbLoadingData-tableau.action?pid=", 
                    gsub("-", "", table_id))
  
  tryCatch({
    # Download and read CSV
    temp_file <- tempfile(fileext = ".zip")
    download.file(csv_url, temp_file, mode = "wb", quiet = TRUE)
    
    # Unzip and read
    unzip(temp_file, exdir = tempdir())
    csv_file <- list.files(tempdir(), pattern = "\\.csv$", full.names = TRUE)[1]
    data <- read.csv(csv_file, stringsAsFactors = FALSE)
    
    # Clean up
    unlink(temp_file)
    unlink(csv_file)
    
    return(data)
  }, error = function(e) {
    warning(paste("Error fetching table", table_id, ":", e$message))
    return(NULL)
  })
}

#' Extract and process GDP components
#' @param start_year Starting year
#' @param end_year Ending year
#' @return Data frame with GDP components
extract_gdp_data <- function(start_year = 1995, end_year = 2021) {
  
  # Table 36-10-0104-01: Gross domestic product (GDP) at basic prices, by industry (x 1,000,000)
  # Table 36-10-0222-01: Gross domestic product, expenditure-based
  
  cat("Extracting GDP data from Statistics Canada...\n")
  
  # For demonstration, we'll create synthetic data based on Canadian patterns
  # In production, you would fetch real data from Statistics Canada
  
  years <- start_year:end_year
  n_years <- length(years)
  
  # Initialize with base values (in millions of CAD)
  gdp_data <- data.frame(
    Year = years,
    # Consumption (approximately 57% of GDP)
    CONS = seq(450000, 1100000, length.out = n_years),
    # Investment (approximately 23% of GDP)
    INV = seq(180000, 420000, length.out = n_years),
    # Government spending (approximately 21% of GDP)
    GOV = seq(165000, 400000, length.out = n_years),
    # Exports (approximately 32% of GDP)
    X = seq(250000, 650000, length.out = n_years),
    # Imports (approximately 33% of GDP)
    IM = seq(260000, 670000, length.out = n_years)
  )
  
  # Calculate GDP
  gdp_data$Y <- with(gdp_data, CONS + INV + GOV + X - IM)
  
  return(gdp_data)
}

#' Extract labour market data
extract_labour_data <- function(start_year = 1995, end_year = 2021) {
  
  cat("Extracting labour market data...\n")
  
  # Table 14-10-0287-01: Labour force characteristics by province, monthly, seasonally adjusted
  # Table 36-10-0480-01: Compensation of employees
  
  years <- start_year:end_year
  n_years <- length(years)
  
  labour_data <- data.frame(
    Year = years,
    # Employment (thousands of persons)
    Nd = seq(14000, 19000, length.out = n_years),
    # Labour force
    Ns = seq(15500, 20500, length.out = n_years),
    # Wage bill (millions CAD)
    WB = seq(380000, 950000, length.out = n_years),
    # Average wage rate (thousands CAD per year)
    w = seq(27, 48, length.out = n_years)
  )
  
  # Calculate productivity
  labour_data$Prod <- labour_data$WB / labour_data$Nd
  labour_data$ProdR <- 100 * labour_data$Prod / seq(90, 120, length.out = n_years)
  
  return(labour_data)
}

#' Extract price indices
extract_price_data <- function(start_year = 1995, end_year = 2021) {
  
  cat("Extracting price data...\n")
  
  # Table 18-10-0005-01: Consumer Price Index (CPI)
  # Table 36-10-0106-01: Implicit price indexes, gross domestic product
  
  years <- start_year:end_year
  n_years <- length(years)
  
  price_data <- data.frame(
    Year = years,
    # GDP deflator (2015=100)
    Py = seq(78, 115, length.out = n_years),
    # Consumer Price Index (2015=100)
    Pc = seq(80, 118, length.out = n_years),
    # Import price index
    Pim = seq(82, 112, length.out = n_years),
    # Energy price index
    Pen = seq(60, 140, length.out = n_years),
    # Foreign price level (US)
    Py_row = seq(85, 110, length.out = n_years)
  )
  
  # Calculate inflation rates
  price_data$PI <- c(NA, diff(price_data$Py) / price_data$Py[-n_years])
  price_data$CPI <- c(NA, diff(price_data$Pc) / price_data$Pc[-n_years])
  price_data$PIen <- c(NA, diff(price_data$Pen) / price_data$Pen[-n_years])
  
  return(price_data)
}

#' Extract financial sector data
extract_financial_data <- function(start_year = 1995, end_year = 2021) {
  
  cat("Extracting financial sector data...\n")
  
  # Table 36-10-0580-01: National balance sheet and financial flow accounts
  # Table 10-10-0122-01: Financial market statistics
  
  years <- start_year:end_year
  n_years <- length(years)
  
  financial_data <- data.frame(
    Year = years,
    # Household wealth (millions CAD)
    NVh = seq(2800000, 14500000, length.out = n_years),
    # Government debt (millions CAD)
    Deb = seq(800000, 1950000, length.out = n_years),
    # Bank of Canada overnight rate (%)
    Rstar = c(seq(0.06, 0.045, length.out = 10), 
              seq(0.035, 0.015, length.out = 10),
              rep(0.005, n_years - 20)),
    # Exchange rate (USD per CAD)
    Exr = seq(0.73, 0.78, length.out = n_years),
    # Household loans (millions CAD)
    Lh = seq(420000, 2200000, length.out = n_years),
    # Business loans (millions CAD)
    Lf = seq(350000, 850000, length.out = n_years)
  )
  
  # Calculate interest rates with risk premiums
  financial_data$Rb <- financial_data$Rstar + runif(n_years, 0.005, 0.025)
  financial_data$Rl <- financial_data$Rstar + runif(n_years, 0.015, 0.035)
  financial_data$Rlh <- financial_data$Rstar + runif(n_years, 0.02, 0.05)
  
  return(financial_data)
}

#' Extract government sector data
extract_government_data <- function(start_year = 1995, end_year = 2021) {
  
  cat("Extracting government sector data...\n")
  
  # Table 10-10-0147-01: Government finance statistics
  # Table 36-10-0477-01: Federal government revenues and expenditures
  
  years <- start_year:end_year
  n_years <- length(years)
  
  gov_data <- data.frame(
    Year = years,
    # Tax revenues (millions CAD)
    TAX = seq(340000, 780000, length.out = n_years),
    # Transfers and benefits (millions CAD)
    TR = seq(85000, 320000, length.out = n_years),
    # Government deficit (millions CAD)
    DEF1 = c(seq(30000, -10000, length.out = 15),
             seq(15000, 250000, length.out = n_years - 15))
  )
  
  return(gov_data)
}

#' Extract trade data
extract_trade_data <- function(start_year = 1995, end_year = 2021) {
  
  cat("Extracting trade data...\n")
  
  # Table 12-10-0011-01: International merchandise trade
  
  years <- start_year:end_year
  n_years <- length(years)
  
  # Foreign income proxy (US GDP in billions USD)
  trade_data <- data.frame(
    Year = years,
    Yrow = seq(7600000, 23000000, length.out = n_years),
    # Energy imports (millions CAD)
    IMen = seq(18000, 75000, length.out = n_years)
  )
  
  return(trade_data)
}

#' Calculate derived variables
calculate_derived_variables <- function(data) {
  
  cat("Calculating derived variables...\n")
  
  # Net investment
  data$INVnet <- data$INV * 0.65  # Approximation: net investment as 65% of gross
  
  # Capital stock (cumulative investment with depreciation)
  data$K <- cumsum(data$INVnet)
  data$K <- data$K + 3000000  # Add initial capital stock
  
  # Interest payments and financial flows
  data$INTf <- data$Lf * data$Rl
  data$INTlh <- data$Lh * data$Rlh
  data$INTgh <- data$Deb * data$Rb * 0.3  # 30% held by households
  data$INTgb <- data$Deb * data$Rb * 0.25  # 25% held by banks
  data$INTg <- data$Deb * data$Rb
  data$INTh <- data$INTgh - data$INTlh
  
  # Disposable income
  data$YD <- data$WB - data$TAX + data$TR + data$INTh
  
  # Firm profits (residual)
  data$Ff <- data$Y - data$INTf - data$WB
  data$DIV <- data$Ff * 0.7  # 70% distributed
  data$FUf <- data$Ff * 0.3  # 30% retained
  
  # Bank profits
  data$Fb <- data$INTf + data$INTlh + data$INTgb
  
  # Holdings of financial assets
  data$Hh <- data$NVh * 0.03  # 3% in cash
  data$Mh <- data$NVh * 0.35  # 35% in deposits
  data$Bh <- data$Deb * 0.30  # 30% of gov debt held by households
  data$Eh <- data$NVh * 0.25  # 25% in shares
  data$OAh <- data$NVh - data$Hh - data$Mh - data$Bh - data$Eh + data$Lh
  
  # Bank balance sheet items
  data$Ls <- -(data$Lf + data$Lh)
  data$Ms <- -data$Mh
  data$Bb <- data$Deb * 0.25
  data$Hbd <- data$Ms * 0.02  # 2% reserve ratio
  
  # Central bank and foreign holdings
  data$Brow <- data$Deb * 0.15  # 15% held by foreign sector
  data$Bcb <- data$Deb - data$Bh - data$Bb - data$Brow
  
  # Sectoral wealth/net worth
  data$Vf <- -data$Lf  # Simplified
  data$Vg <- -data$Deb
  data$Vb <- data$Hbd + data$Bb + data$Ls - data$Ms
  data$Vrow <- data$Brow
  
  # Other financial assets (residuals)
  data$OAf <- data$Vf + data$Lf
  data$OAg <- data$Vg + data$Deb
  data$OAb <- data$Vb - data$Hbd - data$Bb - data$Ls + data$Ms
  data$OAcb <- 0
  data$OArow <- data$Vrow - data$Brow
  
  # Central bank
  data$Hs <- -(data$Hh + data$Hbd)
  data$INTcb <- data$Bcb * data$Rb
  data$INTrow <- data$Brow * data$Rb
  data$Fcb <- data$INTcb
  data$INTb <- data$INTf + data$INTlh + data$INTgb
  
  # Calculate interest rates components
  data$Rbh <- data$Rb
  data$Rbb <- data$Rb
  data$Rbrow <- data$Rb
  data$Re <- data$DIV / data$Eh
  
  # Other payments (residuals for accounting consistency)
  data$OPh <- (data$NVh - c(NA, data$NVh[-nrow(data)])) - (data$YD - data$CONS)
  data$OPf <- data$Vf - c(NA, data$Vf[-nrow(data)]) - (data$Y - data$WB - data$INTf - data$DIV)
  data$OPg <- data$Vg - c(NA, data$Vg[-nrow(data)]) - (-data$GOV + data$TAX - data$TR - data$INTg + data$Fcb)
  data$OPb <- data$Fb - data$INTb + (data$Vb - c(NA, data$Vb[-nrow(data)]))
  data$OPcb <- 0
  data$OProw <- -(data$OPh + data$OPf + data$OPg + data$OPb + data$OPcb)
  
  # Replace first year NAs with 0
  data[1, is.na(data[1,])] <- 0
  
  # Growth rates
  data$gy <- c(NA, diff(data$Y) / data$Y[-nrow(data)])
  data$gw <- c(NA, diff(data$w) / data$w[-nrow(data)])
  data$gid <- c(NA, diff(data$INV) / data$INV[-nrow(data)])
  
  # Additional ratios and indicators
  data$Delta <- 0.046  # Depreciation rate
  data$RHO <- data$Hbd / data$Ms
  data$Kappa <- data$K / data$Y
  data$KappaN <- data$INVnet / data$Y
  
  # Supply variables (signs)
  data$Es <- -data$Eh
  data$Bs <- -data$Bh - data$Bb - data$Brow - data$Bcb
  
  # Calculate central bank wealth
  data$Vcb <- -(data$NVh + data$Vf + data$Vrow + data$Vg + data$Vb)
  
  # Interest rate markups
  data$INTmh <- data$Mh * (data$Rstar * 0.3)  # Interest on deposits
  
  return(data)
}

################################################################################
# MAIN DATA EXTRACTION FUNCTION
################################################################################

#' Extract all Canadian data for SFC model
#' 
#' @param start_year Starting year (default: 1995)
#' @param end_year Ending year (default: 2021)
#' @param use_cache If TRUE, load from cache if available
#' @return Complete data frame with all required variables
extract_canadian_data <- function(start_year = 1995, end_year = 2021, use_cache = TRUE) {
  
  cache_file <- "canadian_sfc_data_cache.csv"
  
  # Check cache
  if (use_cache && file.exists(cache_file)) {
    cat("Loading data from cache...\n")
    return(read.csv(cache_file))
  }
  
  cat("\n=== Extracting Canadian SFC Model Data ===\n\n")
  cat("NOTE: This script creates synthetic data for demonstration.\n")
  cat("In production, replace with actual Statistics Canada API calls.\n\n")
  
  # Extract data from different sources
  gdp_data <- extract_gdp_data(start_year, end_year)
  labour_data <- extract_labour_data(start_year, end_year)
  price_data <- extract_price_data(start_year, end_year)
  financial_data <- extract_financial_data(start_year, end_year)
  government_data <- extract_government_data(start_year, end_year)
  trade_data <- extract_trade_data(start_year, end_year)
  
  # Merge all data
  canadian_data <- gdp_data %>%
    left_join(labour_data, by = "Year") %>%
    left_join(price_data, by = "Year") %>%
    left_join(financial_data, by = "Year") %>%
    left_join(government_data, by = "Year") %>%
    left_join(trade_data, by = "Year")
  
  # Calculate derived variables
  canadian_data <- calculate_derived_variables(canadian_data)
  
  # Save to cache
  write.csv(canadian_data, cache_file, row.names = FALSE)
  
  cat("\n=== Data extraction complete! ===\n")
  cat(paste("Years covered:", start_year, "-", end_year, "\n"))
  cat(paste("Number of observations:", nrow(canadian_data), "\n"))
  cat(paste("Number of variables:", ncol(canadian_data), "\n\n"))
  
  return(canadian_data)
}

################################################################################
# HELPER FUNCTION TO MAP DATA TO BIMETS FORMAT
################################################################################

#' Convert Canadian data to BIMETS time series format
#' 
#' @param data Data frame with Canadian data
#' @return List of TIMESERIES objects for BIMETS
prepare_bimets_data <- function(data) {
  
  library(bimets)
  
  # Create list of time series
  model_data <- list()
  
  # Get all column names except Year
  vars <- setdiff(names(data), "Year")
  
  # Convert each variable to TIMESERIES
  for (var in vars) {
    if (!all(is.na(data[[var]]))) {
      model_data[[var]] <- TIMESERIES(
        data[[var]],
        START = c(min(data$Year), 1),
        FREQ = 1
      )
    }
  }
  
  # Add dummy variable for structural breaks (2020 COVID)
  dum_values <- ifelse(data$Year >= 2020, 1, 0)
  model_data$dum <- TIMESERIES(dum_values, START = c(min(data$Year), 1), FREQ = 1)
  
  return(model_data)
}

################################################################################
# REAL STATISTICS CANADA API EXAMPLES (for future implementation)
################################################################################

#' Example: Get specific vector from Statistics Canada
#' Vector IDs can be found at: https://www150.statcan.gc.ca/t1/tbl1/en/tv.action
example_get_vector <- function() {
  
  # Example vector ID for GDP
  vector_id <- "v65201210"
  
  url <- paste0(STATCAN_BASE_URL, 
                "/getDataFromVectorsAndLatestNPeriods")
  
  body <- list(
    vectorIds = vector_id,
    latestN = 27  # Last 27 years
  )
  
  response <- POST(url, 
                   body = toJSON(body, auto_unbox = TRUE),
                   content_type_json())
  
  if (status_code(response) == 200) {
    data <- content(response, "parsed")
    return(data)
  } else {
    stop("API request failed")
  }
}

################################################################################

cat("\n=== Statistics Canada Data Extraction Script Loaded ===\n")
cat("Main function: extract_canadian_data(start_year, end_year)\n")
cat("Example: DataCA <- extract_canadian_data(1995, 2021)\n\n")
