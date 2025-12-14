# RetentionAI: Telco Customer Churn Risk Dashboard 📉

**An End-to-End Machine Learning Application built with R, TidyModels, and Shiny.**

## 📌 Project Overview
Telecommunication companies lose millions of dollars annually due to customer churn (cancellation). Acquiring a new customer is 5x more expensive than retaining an existing one.

**RetentionAI** is a predictive analytics tool designed to help marketing teams identify high-risk customers *before* they leave. It uses a **Random Forest** model to calculate a specific "Churn Probability Score" for every customer.

## 🚀 Key Features
* **Real-time Prediction Engine:** Input specific customer details (Contract type, Internet service, Monthly bill) to get an instant Risk Score.
* **Interactive Dashboard:** Built with `Shiny` and `shinydashboard` for a seamless user experience.
* **Actionable Insights:** The app automatically suggests retention strategies (e.g., "Offer 1-year contract discount") based on risk levels.
* **Visual Analytics:** Includes Exploratory Data Analysis (EDA) revealing that **Fiber Optic** users and **Month-to-Month** contracts are the highest risk factors.

## 🛠️ Tech Stack
* **Language:** R (v4.5+)
* **Data Manipulation:** `tidyverse` (dplyr, readr)
* **Machine Learning:** `tidymodels` (parsnip, recipes, workflows)
* **Model Engine:** `ranger` (Random Forest)
* **Web Framework:** `shiny`, `shinydashboard`
* **Visualization:** `ggplot2`, `DT`

## 📊 Model Performance
The Random Forest model was trained on 7,000+ customer records.
* **Accuracy:** ~80%
* **ROC-AUC Score:** ~84% (High ability to distinguish between Churners and Non-Churners)

## 📂 Project Structure
```text
├── data/
│   ├── telco_churn.csv          # Raw Data
│   ├── telco_churn_clean.rds    # Cleaned Data (Tidyverse)
│   └── final_churn_model.rds    # Trained Random Forest Model
├── scripts/
│   ├── 01_data_cleaning.R       # Data Preprocessing Pipeline
│   ├── 02_eda_analysis.R        # Exploratory Data Analysis & Plots
│   ├── 03_model_training.R      # ML Training & Evaluation
│   └── app.R                    # Shiny Dashboard Application
├── plots/                       # Generated insights (PNGs)
└── README.md                    # Project Documentation



⚙️ How to Run Locally
Clone or Download this repository.

Install Dependencies (Run this in R console):

R

install.packages(c("tidyverse", "tidymodels", "shiny", "shinydashboard", "ranger", "DT"))
Run the App:

R

shiny::runApp("scripts/app.R")
Created by Ashish Kumar | Data Science Portfolio

