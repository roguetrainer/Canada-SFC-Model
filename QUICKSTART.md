# Quick Start Guide: Canadian SFC Model

## Installation and Setup (5 minutes)

### 1. Prerequisites

Ensure you have R (version 4.0 or higher) installed on your system:
- Download from: https://cran.r-project.org/

We recommend using RStudio for easier development:
- Download from: https://posit.co/download/rstudio-desktop/

### 2. Install Required Packages

Open R or RStudio and run:

```r
install.packages(c("bimets", "knitr", "httr", "jsonlite", "dplyr", "tidyr"))
```

This will install all necessary dependencies.

### 3. Download the Model Files

Clone or download this repository to your local machine:

```bash
git clone [your-repository-url]
cd Canada-SFC-Model
```

Or download and extract the ZIP file from GitHub.

## Running Your First Simulation (10 minutes)

### Step 1: Extract Canadian Data

Open R/RStudio and set your working directory to the model folder:

```r
setwd("/path/to/Canada-SFC-Model")
```

Extract Canadian data:

```r
source("statcan_data_extraction.r")
DataCA <- extract_canadian_data(start_year = 1995, end_year = 2021)
```

**Note:** The current version creates synthetic demonstration data. See the "Using Real Data" section below for production use.

### Step 2: Load the Model

```r
source("Canada_SFC_model.r")
```

This will:
- Load the model structure (121 equations)
- Associate data with model variables
- Display model statistics

### Step 3: Run Baseline Simulation

```r
# Simulate 2020-2028
baseline <- SIMULATE(Canada_model,
                     TSRANGE = c(2020, 1, 2028, 1),
                     simType = 'DYNAMIC')

# View key results
baseline$y[2028]           # GDP in 2028
baseline$deb_ratio[2028]   # Debt-to-GDP ratio
baseline$un[2028]          # Unemployment rate
```

### Step 4: Run a Policy Scenario

```r
# Example: 5% increase in government spending
scenario <- Canada_model

# Modify government spending for 2020-2028
gov_increase <- 1.05
for (yr in 2020:2028) {
  idx <- yr - 1995 + 1
  scenario$modelData$gov[idx] <- scenario$modelData$gov[idx] * gov_increase
}

# Simulate
result <- SIMULATE(scenario,
                   TSRANGE = c(2020, 1, 2028, 1),
                   simType = 'DYNAMIC')

# Compare results
print(paste("GDP change:", 
            (result$y[2028] / baseline$y[2028] - 1) * 100, "%"))
```

## Example Analysis Script (15 minutes)

For a complete walkthrough of multiple scenarios, run:

```r
source("example_analysis.r")
```

This script will:
1. Run baseline simulation
2. Analyze fiscal stimulus scenario
3. Analyze interest rate shock scenario
4. Analyze energy price shock scenario
5. Create comparative visualizations
6. Export results to CSV
7. Perform validation checks

## Understanding the Model Structure

### Six Sectors

1. **Households** - Consumption, savings, portfolio decisions
   - Key variables: `cons`, `yd`, `vh`, `lh`

2. **Firms** - Investment, production
   - Key variables: `id`, `ff`, `lf`, `k`

3. **Government** - Fiscal policy
   - Key variables: `gov`, `tax`, `tr`, `deb`

4. **Banks** - Credit creation
   - Key variables: `ls`, `ms`, `bb`

5. **Central Bank** - Monetary policy
   - Key variables: `rstar`, `bcb`, `hs`

6. **Foreign Sector** - Trade
   - Key variables: `x`, `im`, `brow`

### Key Policy Variables

| Variable | Description | How to Modify |
|----------|-------------|---------------|
| `gov` | Government spending | Fiscal stimulus |
| `rstar` | Policy rate | Monetary policy |
| `tax`, `tr` | Taxes & transfers | Fiscal policy |
| `Lp_en` | Energy prices | External shock |
| `yf` | Foreign income | External demand |

## Common Scenarios

### Scenario 1: Fiscal Expansion

```r
# Increase government spending by X%
multiplier <- 1.10  # 10% increase

for (yr in 2020:2028) {
  idx <- yr - 1995 + 1
  model$modelData$gov[idx] <- model$modelData$gov[idx] * multiplier
}
```

### Scenario 2: Monetary Tightening

```r
# Increase Bank of Canada policy rate by X percentage points
rate_increase <- 0.025  # 250 basis points

for (yr in 2020:2028) {
  idx <- yr - 1995 + 1
  model$modelData$rstar[idx] <- model$modelData$rstar[idx] + rate_increase
}
```

### Scenario 3: Tax Changes

```r
# Modify tax rates (requires re-estimation)
# After data preparation, before ESTIMATE() call:

# Example: Reduce labor income tax by 5 percentage points
# This requires modifying the tax equation parameters
```

## Visualization Quick Reference

### Plot GDP Over Time

```r
years <- 1995:2021
plot(years, DataCA$Y, 
     type = "l", lwd = 2,
     xlab = "Year", ylab = "GDP (millions CAD)",
     main = "Canadian GDP")
```

### Compare Scenarios

```r
years <- 2020:2028

plot(years, baseline$y[years], 
     type = "l", lwd = 2, col = "blue",
     ylim = range(c(baseline$y[years], scenario$y[years])),
     xlab = "Year", ylab = "GDP",
     main = "Baseline vs Scenario")
lines(years, scenario$y[years], lwd = 2, col = "red", lty = 2)
legend("bottomright", 
       legend = c("Baseline", "Scenario"),
       col = c("blue", "red"), lty = c(1, 2), lwd = 2)
```

## Using Real Data

To use actual Statistics Canada data instead of synthetic data:

### Option 1: Manual Download

1. Visit Statistics Canada: https://www150.statcan.gc.ca/
2. Download required tables (see README for list)
3. Format data to match expected structure
4. Replace synthetic data in `statcan_data_extraction.r`

### Option 2: API Integration

Implement actual API calls in `statcan_data_extraction.r`:

```r
# Example API call structure (you'll need to implement)
get_statcan_table <- function(table_id, vector_ids) {
  url <- paste0("https://www150.statcan.gc.ca/t1/wds/rest/",
                "getDataFromVectorsAndLatestNPeriods")
  
  # Construct request body
  body <- list(
    vectorIds = vector_ids,
    latestN = 27  # 27 years of data
  )
  
  # Make API call
  response <- POST(url, 
                   body = toJSON(body, auto_unbox = TRUE),
                   content_type_json())
  
  # Parse response
  data <- fromJSON(content(response, "text"))
  return(data)
}
```

Statistics Canada API documentation:
https://www.statcan.gc.ca/en/developers/wds/user-guide

## Troubleshooting

### Common Issues

**Issue:** "Error in LOAD_MODEL: unexpected symbol"
- **Solution:** Check for syntax errors in model equations
- Ensure all parentheses are balanced

**Issue:** "Simulation did not converge"
- **Solution:** Adjust convergence parameters:
  ```r
  SIMULATE(model, ..., simConvergence = 1e-4, simIterLimit = 200)
  ```

**Issue:** "Data dimensions don't match"
- **Solution:** Ensure all data series have same length
- Check START and FREQ parameters in TIMESERIES definitions

**Issue:** "Missing coefficients"
- **Solution:** Run ESTIMATE() before SIMULATE()
- Check that estimation period has sufficient data

### Getting Help

1. Check the original Italian model documentation:
   https://github.com/marcoverpas/Italy-SFC-Model

2. Review BIMETS package documentation:
   ```r
   help(package = "bimets")
   ?SIMULATE
   ?ESTIMATE
   ```

3. Open an issue on this repository

## Next Steps

### For Researchers

1. **Validate the model** with Canadian historical data
2. **Calibrate parameters** for Canadian institutional features
3. **Extend the model** with additional sectors or detail
4. **Publish results** (remember to cite appropriately!)

### For Policy Analysts

1. **Define policy questions** relevant to Canadian context
2. **Design scenarios** reflecting policy options
3. **Run simulations** with various assumptions
4. **Interpret results** in context of model limitations
5. **Present findings** with appropriate caveats

### For Students

1. **Study the model equations** to understand SFC framework
2. **Experiment with parameters** to see sensitivities
3. **Compare with other models** (DSGE, CGE, etc.)
4. **Read the literature** on SFC modeling methodology

## Additional Resources

### SFC Modeling

- Godley & Lavoie (2007): *Monetary Economics* - The definitive textbook
- Nikiforos & Zezza (2017): Survey article on SFC models
- Veronese Passarella (2019): Guide to empirical SFC models

### Canadian Economy

- Bank of Canada: https://www.bankofcanada.ca/
- Statistics Canada: https://www.statcan.gc.ca/
- Parliamentary Budget Officer: https://www.pbo-dpb.ca/

### R and BIMETS

- R for Data Science: https://r4ds.had.co.nz/
- BIMETS vignettes: https://CRAN.R-project.org/package=bimets

## Support

For questions about:
- **This Canadian model**: Open an issue on this repository
- **The original Italian model**: Contact marco.veronesepassarella@univaq.it
- **BIMETS package**: See package documentation and CRAN page

## License and Citation

This model is based very closely on the Italian SFC Model. Please cite appropriately (see CITATION.md).

---

**Happy modeling!**
