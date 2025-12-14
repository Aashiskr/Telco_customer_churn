# -------------------------------------------------------------------------
# SCRIPT: 02_eda_analysis.R
# PURPOSE: Visualize relationships to understand WHY people leave.
# -------------------------------------------------------------------------

library(tidyverse)

# 1. LOAD CLEAN DATA
# We use the RDS file we created in Phase 1
churn_data <- read_rds("data/telco_churn_clean.rds")

# Check if a 'plots' folder exists; if not, create it
if(!dir.exists("plots")) dir.create("plots")

# --- CHART 1: CHURN vs. CONTRACT TYPE ---
# Question: Do monthly users leave more than 2-year users?

p1 <- ggplot(churn_data, aes(x = Contract, fill = Churn)) +
  geom_bar(position = "fill") + # "fill" makes it a percentage (0% to 100%)
  geom_text(aes(label = ..count..), stat = "count", position = position_fill(vjust = 0.5)) +
  labs(
    title = "Churn Risk by Contract Type",
    subtitle = "Month-to-Month users are EXTREMELY likely to leave",
    y = "Percentage of Customers",
    x = "Contract Type"
  ) +
  scale_fill_manual(values = c("No" = "#CCCCCC", "Yes" = "#FF3333")) + # Grey for stay, Red for leave
  theme_minimal()

print(p1)
ggsave("plots/01_churn_by_contract.png", plot = p1, width = 8, height = 6)


# --- CHART 2: CHURN vs. INTERNET SERVICE ---
# Question: Is Fiber Optic service problematic?

p2 <- ggplot(churn_data, aes(x = InternetService, fill = Churn)) +
  geom_bar(position = "fill") +
  labs(
    title = "Churn Risk by Internet Service",
    subtitle = "Fiber Optic customers churn much more than DSL customers",
    y = "Percentage",
    x = "Internet Service Type"
  ) +
  scale_fill_manual(values = c("No" = "#CCCCCC", "Yes" = "#FF3333")) +
  theme_minimal()

print(p2)
ggsave("plots/02_churn_by_internet.png", plot = p2, width = 8, height = 6)


# --- CHART 3: CHURN vs. MONTHLY CHARGES ---
# Question: Do people leave just because the bill is high?
# We use a Density Plot (like a smooth histogram) for this.

p3 <- ggplot(churn_data, aes(x = MonthlyCharges, fill = Churn)) +
  geom_density(alpha = 0.6) + # Alpha makes it transparent
  labs(
    title = "Distribution of Monthly Charges",
    subtitle = "Higher bills = Higher Churn (Notice the Red spike at $70-$100)",
    x = "Monthly Bill ($)",
    y = "Density (Frequency)"
  ) +
  scale_fill_manual(values = c("No" = "#999999", "Yes" = "#FF3333")) +
  theme_minimal()

print(p3)
ggsave("plots/03_churn_by_price.png", plot = p3, width = 8, height = 6)

print("EDA Complete! Check the 'plots' folder for your images.")
