# -------------------------------------------------------------------------
# SCRIPT: app.R
# PURPOSE: Interactive Dashboard for Churn Prediction
# -------------------------------------------------------------------------

library(shiny)
library(shinydashboard)
library(tidyverse)
library(tidymodels)
library(ranger)
library(DT) # For beautiful tables

# 1. LOAD THE TRAINED MODEL
# We load the "Brain" we created in Step 3
churn_model <- read_rds("e:/r project/data/final_churn_model.rds")

# 2. USER INTERFACE (UI)
# This defines how the website looks
ui <- dashboardPage(
  skin = "red",

  # Header
  dashboardHeader(title = "RetentionAI Dashboard"),

  # Sidebar
  dashboardSidebar(
    sidebarMenu(
      menuItem("Prediction Tool", tabName = "dashboard", icon = icon("dashboard")),
      menuItem("Upload Data", tabName = "upload", icon = icon("upload"))
    )
  ),

  # Main Content
  dashboardBody(
    tabItems(

      # TAB 1: DASHBOARD (Single Customer Prediction)
      tabItem(tabName = "dashboard",
        fluidRow(
          box(width = 4, title = "Customer Details", status = "warning", solidHeader = TRUE,
              selectInput("contract", "Contract Type:", choices = c("Month-to-month", "One year", "Two year")),
              selectInput("internet", "Internet Service:", choices = c("Fiber optic", "DSL", "No")),
              sliderInput("charges", "Monthly Bill ($):", min = 20, max = 120, value = 70),
              sliderInput("tenure", "Months with Company:", min = 0, max = 72, value = 12),
              actionButton("predict_btn", "Check Risk", class = "btn-warning btn-lg", width = "100%")
          ),

          valueBoxOutput("risk_box", width = 8),

          box(width = 8, title = "Recommendation", status = "primary",
              textOutput("recommendation_text")
          )
        )
      ),

      # TAB 2: BULK UPLOAD
      tabItem(tabName = "upload",
        fluidRow(
          box(width = 12, title = "Bulk Analysis",
              p("Upload a CSV file of customers to predict churn for everyone at once."),
              fileInput("file1", "Choose CSV File", accept = ".csv"),
              DTOutput("table_output")
          )
        )
      )
    )
  )
)

# 3. SERVER LOGIC
# This defines how the website works
server <- function(input, output) {

  # --- LOGIC FOR TAB 1 (Single User) ---
  observeEvent(input$predict_btn, {

    # Create a "fake" customer based on inputs
    # Note: We must fill in the other columns with "dummy" data
    # because the model expects the same columns as the training data.
    new_customer <- tibble(
      Contract = input$contract,
      InternetService = input$internet,
      MonthlyCharges = input$charges,
      tenure = input$tenure,
      # Dummy values for things we didn't ask for in the UI (to satisfy the model)
      gender = "Male", SeniorCitizen = "No", Partner = "No", Dependents = "No",
      PhoneService = "Yes", MultipleLines = "No", OnlineSecurity = "No",
      OnlineBackup = "No", DeviceProtection = "No", TechSupport = "No",
      StreamingTV = "No", StreamingMovies = "No", PaperlessBilling = "Yes",
      PaymentMethod = "Electronic check", TotalCharges = input$charges * input$tenure
    )

    # Run Prediction
    prediction <- predict(churn_model, new_customer)
    prob <- predict(churn_model, new_customer, type = "prob")

    risk_score <- round(prob$.pred_Yes * 100, 1)

    # Update the Red/Green Box
    output$risk_box <- renderValueBox({
      color <- if(risk_score > 50) "red" else "green"
      title <- if(risk_score > 50) "HIGH RISK" else "SAFE"

      valueBox(
        paste0(risk_score, "%"),
        paste("Churn Probability: ", title),
        icon = icon("heartbeat"),
        color = color
      )
    })

    # Recommendation Text
    output$recommendation_text <- renderText({
      if(risk_score > 50) {
        "ALERT: This customer is highly likely to cancel. Suggest offering a 20% discount on a 1-Year Contract immediately."
      } else {
        "This customer is stable. No action required."
      }
    })
  })
}

# 4. RUN THE APP
shinyApp(ui, server)
