# -------------------------------------------------------------------------
# SCRIPT: 03_model_training.R
# PURPOSE: Train a Random Forest to predict Churn probability.
# -------------------------------------------------------------------------

# 1. SETUP
if(!require(tidymodels)) install.packages("tidymodels")
if(!require(ranger)) install.packages("ranger") # Fast Random Forest engine

library(tidymodels)
library(tidyverse)
library(ranger)

# 2. LOAD DATA
churn_data <- read_rds("data/telco_churn_clean.rds")

# 3. SPLIT DATA (The "Exam" Strategy)
# We hide 25% of the data to test the model later.
set.seed(123)
data_split <- initial_split(churn_data, prop = 0.75, strata = Churn)
train_data <- training(data_split)
test_data  <- testing(data_split)

print(paste("Training on", nrow(train_data), "rows."))
print(paste("Testing on", nrow(test_data), "rows."))

# 4. CREATE THE RECIPE (Data Pre-processing)
# This tells R how to handle the data before the math starts.
churn_recipe <- recipe(Churn ~ ., data = train_data) %>%
  # Convert all text categories (e.g., "Male", "DSL") into numbers (0/1)
  step_dummy(all_nominal_predictors()) %>%
  # Remove columns that have zero variance (e.g., if everyone was "Male")
  step_zv(all_predictors())

# 5. DEFINE THE MODEL (The "Brain")
# We use a Random Forest because it is robust and accurate.
rf_model <- rand_forest(trees = 500) %>%
  set_engine("ranger", importance = "impurity") %>%
  set_mode("classification")

# 6. CREATE WORKFLOW (Recipe + Model)
# We bundle them together. This makes it easy to save and load later.
churn_workflow <- workflow() %>%
  add_recipe(churn_recipe) %>%
  add_model(rf_model)

# 7. TRAIN AND EVALUATE (The "Fit")
print("Training model... this might take a minute...")

# 'last_fit' trains on Training Data and automatically evaluates on Test Data
final_fit <- churn_workflow %>%
  last_fit(data_split)

# 8. CHECK ACCURACY
metrics <- final_fit %>% collect_metrics()
print("--- MODEL PERFORMANCE ---")
print(metrics)

# 9. SAVE THE FINAL WORKFLOW
# We extract the trained workflow so we can use it in our App.
final_brain <- final_fit %>% extract_workflow()
write_rds(final_brain, "data/final_churn_model.rds")

print("Success! Model saved to 'data/final_churn_model.rds'")
