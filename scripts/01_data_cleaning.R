# -------------------------------------------------------------------------
# SCRIPT: 01_data_cleaning.R
# PURPOSE: Load raw data, fix errors, and save a clean version for AI.
# -------------------------------------------------------------------------

# 1. INSTALL & LOAD PACKAGES
# "tidyverse" includes ggplot2, dplyr, readr, etc.
if(!require(tidyverse)) install.packages("tidyverse")
library(tidyverse)

# 2. LOAD DATA
# We use read_csv (faster and smarter than read.csv)
raw_data <- read_csv("data/telco_churn.csv")

print("--- RAW DATA SUMMARY ---")
glimpse(raw_data) # 'glimpse' is better than 'str' for viewing columns

# 3. DATA CLEANING PIPELINE
# In R, we use the pipe operator (%>%) to chain steps together.

clean_data <- raw_data %>%

  # A. REMOVE USELESS COLUMNS
  # 'customerID' is unique for everyone. It has no predictive value.
  select(-customerID) %>%

  # B. FIX DATA TYPES
  # 'TotalCharges' is read as text because some rows have empty spaces " ".
  # We force it to be Numeric. This will create NAs for empty rows.
  mutate(TotalCharges = as.numeric(TotalCharges)) %>%

  # C. HANDLE MISSING VALUES (NA)
  # Check how many NAs we have
  # (In this dataset, new customers have NA for TotalCharges because bill is 0)
  mutate(TotalCharges = replace_na(TotalCharges, 0)) %>%

  # D. FIX 'SENIOR CITIZEN'
  # It is currently 0 or 1. We want "No" or "Yes" to match other columns.
  mutate(SeniorCitizen = ifelse(SeniorCitizen == 1, "Yes", "No")) %>%

  # E. CONVERT STRINGS TO FACTORS
  # Machine Learning models prefer "Factors" (Categories) over "Text".
  # This converts every text column (character) into a factor.
  mutate_if(is.character, as.factor)

# 4. VERIFY THE CLEAN DATA
print("--- CLEAN DATA SUMMARY ---")
glimpse(clean_data)

# Check for any remaining NAs
total_nas <- sum(is.na(clean_data))
print(paste("Total Missing Values Remaining:", total_nas))

# 5. SAVE THE CLEAN DATA
# We save it as an RDS file.
# RDS is an R-specific format that preserves Data Types (Factors, Numbers).
# If you save as CSV, you lose the 'Factor' information.
write_rds(clean_data, "data/telco_churn_clean.rds")

print("SUCCESS! Clean data saved to 'data/telco_churn_clean.rds'")
