# ============================================================
# Data Preparation for Vancomycin Meta-Analysis
# ============================================================

library(dplyr)
library(readxl)

# Load extracted data from 23 studies
# Note: Raw data extracted from published literature
raw_data <- read_excel("data/raw_data.xlsx", sheet = 1)

# Data cleaning
study_data <- raw_data %>%
  mutate(
    study_id = as.character(study_id),
    year = as.numeric(year),
    design = as.factor(design),
    # Add other variable conversions as needed
  )

# Save cleaned data
save(study_data, file = "data/cleaned_data.RData")
cat("Data preparation completed.\n")
