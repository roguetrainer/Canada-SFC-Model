# Example Analysis: Canadian SFC Model
# This script demonstrates how to run baseline scenarios and policy experiments
# 
# Based on the Italian SFC Model by Canelli and Veronese Passarella
# Repository: https://github.com/marcoverpas/Italy-SFC-Model

################################################################################
# SETUP
################################################################################

# Clear workspace
rm(list=ls(all=TRUE))
if(!is.null(dev.list())) dev.off()
cat("\014")

# Load required libraries
library(bimets)
library(knitr)

################################################################################
# STEP 1: LOAD THE MODEL AND DATA
################################################################################

cat("Loading Canadian SFC Model...\n")

# Source the main model file
source("Canada_SFC_model.r")

# The model should already be loaded with data
# If not, you may need to run the data extraction first:
# source("statcan_data_extraction.r")
# DataCA <- extract_canadian_data(1995, 2021)

################################################################################
# STEP 2: VERIFY MODEL STRUCTURE
################################################################################

cat("\n=== Model Structure ===\n")
cat("Behavioral equations:", length(Canada_model$behaviorals), "\n")
cat("Identities:", length(Canada_model$identities), "\n")
cat("Coefficients:", length(Canada_model$coefficients), "\n")

################################################################################
# STEP 3: RUN BASELINE SIMULATION (2020-2028)
################################################################################

cat("\n=== Running Baseline Simulation ===\n")

# Simulate the model for 2020-2028
baseline <- SIMULATE(Canada_model,
                     TSRANGE = c(2020, 1, 2028, 1),
                     simType = 'DYNAMIC',
                     simAlgo = 'NEWTON',
                     simConvergence = 1e-5,
                     simIterLimit = 100,
                     quietly = FALSE)

# Extract key results
cat("\nBaseline Scenario Results (2028):\n")
cat(sprintf("  GDP: %.0f million CAD\n", baseline$y[2028]))
cat(sprintf("  Debt-to-GDP ratio: %.1f%%\n", baseline$deb_ratio[2028] * 100))
cat(sprintf("  Deficit-to-GDP ratio: %.1f%%\n", baseline$def_ratio[2028] * 100))
cat(sprintf("  Unemployment rate: %.1f%%\n", baseline$un[2028] * 100))
cat(sprintf("  Inflation (CPI): %.1f%%\n", baseline$inflc[2028] * 100))

################################################################################
# STEP 4: SCENARIO 1 - FISCAL STIMULUS
################################################################################

cat("\n=== Scenario 1: Fiscal Stimulus ===\n")
cat("Increasing government spending by 5% from 2020\n")

# Create a copy of the model for the scenario
scenario1_model <- Canada_model

# Modify government spending (5% increase)
for (yr in 2020:2028) {
  idx <- yr - 1995 + 1  # Adjust for data start year
  if (idx <= length(scenario1_model$modelData$gov)) {
    scenario1_model$modelData$gov[idx] <- 
      scenario1_model$modelData$gov[idx] * 1.05
  }
}

# Simulate
scenario1 <- SIMULATE(scenario1_model,
                      TSRANGE = c(2020, 1, 2028, 1),
                      simType = 'DYNAMIC',
                      quietly = TRUE)

cat("\nScenario 1 Results (2028):\n")
cat(sprintf("  GDP: %.0f million CAD (Δ: %.1f%%)\n", 
            scenario1$y[2028],
            (scenario1$y[2028] / baseline$y[2028] - 1) * 100))
cat(sprintf("  Debt-to-GDP ratio: %.1f%% (Δ: %.1f pp)\n", 
            scenario1$deb_ratio[2028] * 100,
            (scenario1$deb_ratio[2028] - baseline$deb_ratio[2028]) * 100))
cat(sprintf("  Unemployment rate: %.1f%% (Δ: %.1f pp)\n", 
            scenario1$un[2028] * 100,
            (scenario1$un[2028] - baseline$un[2028]) * 100))

################################################################################
# STEP 5: SCENARIO 2 - INTEREST RATE INCREASE
################################################################################

cat("\n=== Scenario 2: Interest Rate Shock ===\n")
cat("Bank of Canada raises policy rate by 200 basis points\n")

# Create another copy for scenario 2
scenario2_model <- Canada_model

# Increase policy rate by 2 percentage points (0.02)
for (yr in 2020:2028) {
  idx <- yr - 1995 + 1
  if (idx <= length(scenario2_model$modelData$rstar)) {
    scenario2_model$modelData$rstar[idx] <- 
      scenario2_model$modelData$rstar[idx] + 0.02
  }
}

# Simulate
scenario2 <- SIMULATE(scenario2_model,
                      TSRANGE = c(2020, 1, 2028, 1),
                      simType = 'DYNAMIC',
                      quietly = TRUE)

cat("\nScenario 2 Results (2028):\n")
cat(sprintf("  GDP: %.0f million CAD (Δ: %.1f%%)\n", 
            scenario2$y[2028],
            (scenario2$y[2028] / baseline$y[2028] - 1) * 100))
cat(sprintf("  Debt service cost increase: %.0f million CAD\n",
            scenario2$intg[2028] - baseline$intg[2028]))
cat(sprintf("  Household debt service: %.0f million CAD (Δ: %.1f%%)\n",
            scenario2$intlh[2028],
            (scenario2$intlh[2028] / baseline$intlh[2028] - 1) * 100))

################################################################################
# STEP 6: SCENARIO 3 - ENERGY PRICE SHOCK
################################################################################

cat("\n=== Scenario 3: Energy Price Shock ===\n")
cat("Energy prices increase by 50%\n")

# Create scenario 3
scenario3_model <- Canada_model

# Increase energy prices
for (yr in 2020:2028) {
  idx <- yr - 1995 + 1
  if (idx <= length(scenario3_model$modelData$Lp_en)) {
    scenario3_model$modelData$Lp_en[idx] <- 
      scenario3_model$modelData$Lp_en[idx] * 1.5
  }
}

# Simulate
scenario3 <- SIMULATE(scenario3_model,
                      TSRANGE = c(2020, 1, 2028, 1),
                      simType = 'DYNAMIC',
                      quietly = TRUE)

cat("\nScenario 3 Results (2028):\n")
cat(sprintf("  Inflation (CPI): %.1f%% (Δ: %.1f pp)\n",
            scenario3$inflc[2028] * 100,
            (scenario3$inflc[2028] - baseline$inflc[2028]) * 100))
cat(sprintf("  Real consumption: %.0f million CAD (Δ: %.1f%%)\n",
            scenario3$consR[2028],
            (scenario3$consR[2028] / baseline$consR[2028] - 1) * 100))
cat(sprintf("  Energy import bill: %.0f million CAD\n",
            scenario3$im_en[2028]))

################################################################################
# STEP 7: VISUALIZATION
################################################################################

cat("\n=== Creating Visualizations ===\n")

# Set up plotting parameters
par(mfrow = c(2, 2), mar = c(4, 4, 3, 2))

# Plot 1: GDP Growth Comparison
years <- 2020:2028
plot(years, 
     (baseline$y[2020:2028] / baseline$y[2019] - 1) * 100,
     type = "l", lwd = 2, col = "blue",
     xlab = "Year", ylab = "GDP Growth (%)",
     main = "GDP Growth: Baseline vs Scenarios",
     ylim = c(-5, 8))
lines(years, 
      (scenario1$y[2020:2028] / scenario1$y[2019] - 1) * 100,
      lwd = 2, col = "green", lty = 2)
lines(years,
      (scenario2$y[2020:2028] / scenario2$y[2019] - 1) * 100,
      lwd = 2, col = "red", lty = 3)
legend("bottomright", 
       legend = c("Baseline", "Fiscal Stimulus", "Rate Shock"),
       col = c("blue", "green", "red"),
       lty = c(1, 2, 3), lwd = 2, cex = 0.8)
abline(h = 0, col = "gray", lty = 3)

# Plot 2: Debt-to-GDP Ratio
plot(years,
     baseline$deb_ratio[2020:2028] * 100,
     type = "l", lwd = 2, col = "blue",
     xlab = "Year", ylab = "Debt-to-GDP Ratio (%)",
     main = "Government Debt Dynamics",
     ylim = c(70, 130))
lines(years,
      scenario1$deb_ratio[2020:2028] * 100,
      lwd = 2, col = "green", lty = 2)
lines(years,
      scenario2$deb_ratio[2020:2028] * 100,
      lwd = 2, col = "red", lty = 3)
legend("topleft",
       legend = c("Baseline", "Fiscal Stimulus", "Rate Shock"),
       col = c("blue", "green", "red"),
       lty = c(1, 2, 3), lwd = 2, cex = 0.8)

# Plot 3: Unemployment Rate
plot(years,
     baseline$un[2020:2028] * 100,
     type = "l", lwd = 2, col = "blue",
     xlab = "Year", ylab = "Unemployment Rate (%)",
     main = "Labour Market Effects",
     ylim = c(4, 12))
lines(years,
      scenario1$un[2020:2028] * 100,
      lwd = 2, col = "green", lty = 2)
lines(years,
      scenario2$un[2020:2028] * 100,
      lwd = 2, col = "red", lty = 3)
legend("topright",
       legend = c("Baseline", "Fiscal Stimulus", "Rate Shock"),
       col = c("blue", "green", "red"),
       lty = c(1, 2, 3), lwd = 2, cex = 0.8)

# Plot 4: Inflation Rate
plot(years,
     baseline$inflc[2020:2028] * 100,
     type = "l", lwd = 2, col = "blue",
     xlab = "Year", ylab = "Inflation Rate (%)",
     main = "Inflation Dynamics",
     ylim = c(-2, 10))
lines(years,
      scenario3$inflc[2020:2028] * 100,
      lwd = 2, col = "orange", lty = 2)
legend("topright",
       legend = c("Baseline", "Energy Shock"),
       col = c("blue", "orange"),
       lty = c(1, 2), lwd = 2, cex = 0.8)
abline(h = 2, col = "gray", lty = 3)  # Bank of Canada target

################################################################################
# STEP 8: EXPORT RESULTS
################################################################################

cat("\n=== Exporting Results ===\n")

# Create results data frame
results_df <- data.frame(
  Year = 2020:2028,
  Baseline_GDP = baseline$y[2020:2028],
  Baseline_Debt_Ratio = baseline$deb_ratio[2020:2028] * 100,
  Baseline_Unemployment = baseline$un[2020:2028] * 100,
  Scenario1_GDP = scenario1$y[2020:2028],
  Scenario2_GDP = scenario2$y[2020:2028],
  Scenario3_Inflation = scenario3$inflc[2020:2028] * 100
)

# Save to CSV
write.csv(results_df, "scenario_results.csv", row.names = FALSE)
cat("Results saved to: scenario_results.csv\n")

# Create summary table
summary_table <- data.frame(
  Scenario = c("Baseline", "Fiscal Stimulus", "Interest Rate Shock", "Energy Shock"),
  GDP_2028 = c(baseline$y[2028], scenario1$y[2028], scenario2$y[2028], baseline$y[2028]),
  Debt_Ratio_2028 = c(baseline$deb_ratio[2028], scenario1$deb_ratio[2028], 
                      scenario2$deb_ratio[2028], baseline$deb_ratio[2028]) * 100,
  Unemployment_2028 = c(baseline$un[2028], scenario1$un[2028], 
                        scenario2$un[2028], baseline$un[2028]) * 100,
  Inflation_2028 = c(baseline$inflc[2028], baseline$inflc[2028], 
                     baseline$inflc[2028], scenario3$inflc[2028]) * 100
)

# Print summary table
cat("\n=== Summary Table (2028) ===\n")
print(kable(summary_table, digits = 1, format = "markdown"))

################################################################################
# STEP 9: MODEL VALIDATION
################################################################################

cat("\n=== Model Validation Checks ===\n")

# Check stock-flow consistency
# Sum of sectoral balances should be zero

check_year <- 2021  # Use a historical year

sectoral_balances <- data.frame(
  Sector = c("Households", "Firms", "Banks", "Government", "Central Bank", "Foreign"),
  Balance = c(
    baseline$yd[check_year] - baseline$cons[check_year],
    baseline$ff[check_year] - baseline$fuf[check_year],
    baseline$fb[check_year],
    -baseline$def[check_year],
    baseline$fcb[check_year],
    baseline$nx[check_year]
  )
)

cat("\nSectoral Financial Balances (", check_year, "):\n")
print(kable(sectoral_balances, digits = 0, format = "markdown"))
cat("\nSum (should be ~0):", sum(sectoral_balances$Balance), "\n")

# Check GDP identity
gdp_expenditure <- with(baseline, cons[check_year] + id[check_year] + 
                                   gov[check_year] + nx[check_year])
gdp_identity_check <- abs(gdp_expenditure - baseline$y[check_year]) / baseline$y[check_year]

cat(sprintf("\nGDP Identity Check: %.4f%% error\n", gdp_identity_check * 100))

if (gdp_identity_check < 0.01) {
  cat("✓ GDP identity satisfied\n")
} else {
  cat("✗ GDP identity error exceeds tolerance\n")
}

################################################################################
# STEP 10: POLICY RECOMMENDATIONS
################################################################################

cat("\n=== Policy Implications ===\n\n")

cat("1. FISCAL POLICY:\n")
cat("   - Fiscal stimulus increases GDP but raises debt-to-GDP ratio\n")
cat("   - Multiplier effects are significant in demand-driven model\n")
cat("   - Debt sustainability depends on growth-interest rate differential\n\n")

cat("2. MONETARY POLICY:\n")
cat("   - Interest rate increases have contractionary effects on GDP\n")
cat("   - Household debt service costs rise significantly\n")
cat("   - Government debt servicing costs increase\n\n")

cat("3. EXTERNAL SHOCKS:\n")
cat("   - Energy price shocks create inflationary pressures\n")
cat("   - Real consumption affected through purchasing power channel\n")
cat("   - Import bill increases reduce domestic demand\n\n")

cat("4. POLICY TRADE-OFFS:\n")
cat("   - Short-term stabilization vs long-term debt sustainability\n")
cat("   - Inflation control vs employment support\n")
cat("   - Fiscal space constrained by debt levels\n\n")

################################################################################

cat("\n=== Analysis Complete ===\n")
cat("See scenario_results.csv for detailed output\n")
cat("Plots saved to graphics device\n")
