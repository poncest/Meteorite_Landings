## R/ui_tabs.R
## Tab content layouts for NASA Meteorite Explorer
## Contains all 4 tabs: Overview, Analytics, Data Explorer, About

create_tabs <- function() {
  
  tabItems(
    
    # ========================================================================
    # TAB 1: 🌍 GLOBAL OVERVIEW
    # ========================================================================
    
    tabItem(
      tabName = "overview",
      
      # ====================================================================
      # PAGE HEADER
      # ====================================================================
      fluidRow(
        column(
          width = 12,
          h2("Global Overview", 
             style = "font-weight: 600; color: #212529; margin-bottom: 5px;"),
          p("Comprehensive view of meteorite landings worldwide", 
            style = "color: #6c757d; font-size: 14px; margin-bottom: 20px;")
        )
      ),
      
      # ====================================================================
      # VALUE BOXES
      # ====================================================================
      fluidRow(
        column(
          width = 3,
          div(
            style = "background-color: white; border: 1px solid #e9ecef; border-radius: 6px; padding: 20px; box-shadow: 0 1px 3px rgba(0,0,0,0.05);",
            uiOutput("box_total")
          )
        ),
        column(
          width = 3,
          div(
            style = "background-color: white; border: 1px solid #e9ecef; border-radius: 6px; padding: 20px; box-shadow: 0 1px 3px rgba(0,0,0,0.05);",
            uiOutput("box_largest")
          )
        ),
        column(
          width = 3,
          div(
            style = "background-color: white; border: 1px solid #e9ecef; border-radius: 6px; padding: 20px; box-shadow: 0 1px 3px rgba(0,0,0,0.05);",
            uiOutput("box_years")
          )
        ),
        column(
          width = 3,
          div(
            style = "background-color: white; border: 1px solid #e9ecef; border-radius: 6px; padding: 20px; box-shadow: 0 1px 3px rgba(0,0,0,0.05);",
            uiOutput("box_fell")
          )
        )
      ),
      
      # Add spacing
      tags$div(style = "margin-top: 20px;"),
      
      # ====================================================================
      # FILTERS SECTION
      # ====================================================================
      fluidRow(
        box(
          width = 12,
          style = "background-color: white; border: 1px solid #e9ecef; border-radius: 6px;",
          collapsible = TRUE,
          collapsed = TRUE,
          title = div(
            icon("filter", style = "margin-right: 8px;"),
            strong("FILTERS", style = "color: #6c757d; font-size: 13px; font-weight: 500;")
          ),
          
          fluidRow(
            column(
              width = 4,
              sliderInput(
                "overview_year_range",
                NULL,
                min = 860,
                max = 2013,
                value = c(860, 2013),
                step = 10,
                sep = ""
              ),
              tags$label("Year Range", `for` = "overview_year_range", 
                         style = "font-size: 11px; color: #6c757d;")
            ),
            
            column(
              width = 2,
              br(),
              actionButton(
                "overview_reset_filters",
                "Reset",
                style = "margin-top: 5px; width: 100%; background-color: white; border: 1px solid #dee2e6; color: #6c757d;"
              )
            )
          ),
          
          div(
            style = "margin-top: 10px; font-size: 11px; color: #6c757d;",
            HTML("&#128161; Tip: Filter to focus on modern discoveries (e.g., 1970-2013)")
          )
        )
      ),
      
      # Add spacing
      tags$div(style = "margin-top: 20px;"),
      
      # Global map
      fluidRow(
        box(
          title = "Global Meteorite Landings",
          width = 12,
          status = "primary",
          solidHeader = TRUE,
          leafletOutput("map_overview", height = 600)
        )
      ),
      
      # Timeline and Raincloud side by side
      fluidRow(
        box(
          title = "Discovery Timeline (Since 1800)",
          width = 6,
          status = "primary",
          solidHeader = TRUE,
          girafeOutput("timeline_overview", height = 400)
        ),
        
        box(
          title = "Mass Distribution: Fell vs Found",
          width = 6,
          status = "primary",
          solidHeader = TRUE,
          girafeOutput("raincloud_overview", height = 400)
        )
      )
    ),
    
    # ========================================================================
    # TAB 2: 📊 DEEP DIVE ANALYTICS
    # ========================================================================
    
    tabItem(
      tabName = "analytics",
      
      # ====================================================================
      # VALUE BOXES - Filtered Statistics
      # ====================================================================
      fluidRow(
        column(
          width = 3,
          div(
            style = "background-color: white; border: 1px solid #e9ecef; border-radius: 6px; padding: 20px; box-shadow: 0 1px 3px rgba(0,0,0,0.05);",
            uiOutput("analytics_box_count")
          )
        ),
        column(
          width = 3,
          div(
            style = "background-color: white; border: 1px solid #e9ecef; border-radius: 6px; padding: 20px; box-shadow: 0 1px 3px rgba(0,0,0,0.05);",
            uiOutput("analytics_box_avg_mass")
          )
        ),
        column(
          width = 3,
          div(
            style = "background-color: white; border: 1px solid #e9ecef; border-radius: 6px; padding: 20px; box-shadow: 0 1px 3px rgba(0,0,0,0.05);",
            uiOutput("analytics_box_largest")
          )
        ),
        column(
          width = 3,
          div(
            style = "background-color: white; border: 1px solid #e9ecef; border-radius: 6px; padding: 20px; box-shadow: 0 1px 3px rgba(0,0,0,0.05);",
            uiOutput("analytics_box_fell_pct")
          )
        )
      ),
      
      # Add spacing
      tags$div(style = "margin-top: 20px;"),
      
      # ====================================================================
      # FILTERS SECTION (Collapsible)
      # ====================================================================
      fluidRow(
        box(
          width = 12,
          style = "background-color: white; border: 1px solid #e9ecef; border-radius: 6px;",
          collapsible = TRUE,
          collapsed = TRUE,
          title = div(
            icon("filter", style = "margin-right: 8px;"),
            strong("FILTERS", style = "color: #6c757d; font-size: 13px; font-weight: 500;")
          ),
          
          fluidRow(
            column(
              width = 2,
              sliderInput(
                inputId = "year_range",
                label = NULL,
                min = 860,
                max = 2013,
                value = c(1800, 2013),
                step = 1,
                sep = ""
              ),
              tags$label("Year Range", `for` = "year_range", 
                         style = "font-size: 11px; color: #6c757d;")
            ),
            
            column(
              width = 2,
              sliderInput(
                inputId = "mass_range",
                label = NULL,
                min = 0,
                max = 8,
                value = c(0, 8),
                step = 0.1
              ),
              tags$label("Mass Range (log₁₀ grams)", `for` = "mass_range",
                         style = "font-size: 11px; color: #6c757d;")
            ),
            
            column(
              width = 3,
              pickerInput(
                inputId = "meteorite_type",
                label = NULL,
                choices = c("All"),
                selected = "All",
                multiple = TRUE,
                options = list(
                  `actions-box` = TRUE,
                  `selected-text-format` = "count > 3",
                  `count-selected-text` = "{0} types selected"
                )
              ),
              tags$label("Meteorite Type", `for` = "meteorite_type",
                         style = "font-size: 11px; color: #6c757d;")
            ),
            
            column(
              width = 3,
              radioButtons(
                inputId = "fall_status",
                label = NULL,
                choices = c(
                  "All" = "all",
                  "Fell (Observed)" = "Fell",
                  "Found (Recovered)" = "Found"
                ),
                selected = "all",
                inline = TRUE
              ),
              tags$label("Discovery Status", `for` = "fall_status",
                         style = "font-size: 11px; color: #6c757d;")
            ),
            
            column(
              width = 2,
              br(),
              actionButton(
                inputId = "reset_filters",
                label = "Reset",
                style = "margin-top: 5px; width: 100%; background-color: white; border: 1px solid #dee2e6; color: #6c757d;"
              )
            )
          ),
          
          div(
            style = "margin-top: 10px; font-size: 11px; color: #6c757d;",
            HTML("&#128161; Tip: Combine filters to explore specific meteorite characteristics")
          )
        )
      ),
      
      # Add spacing
      tags$div(style = "margin-top: 20px;"),
      
      # ====================================================================
      # CHARTS - Full Width
      # ====================================================================
      
      # Mass Distribution (full width)
      fluidRow(
        box(
          title = "Mass Distribution (Log Scale)",
          width = 12,
          status = "primary",
          solidHeader = TRUE,
          girafeOutput("mass_dist", height = 350)
        )
      ),
      
      # Top Types and Mass Categories side by side
      fluidRow(
        box(
          title = "Top 10 Meteorite Types",
          width = 6,
          status = "primary",
          solidHeader = TRUE,
          girafeOutput("top_types", height = 400)
        ),
        
        box(
          title = "Mass Categories",
          width = 6,
          status = "primary",
          solidHeader = TRUE,
          girafeOutput("mass_categories", height = 400)
        )
      ),
      
      # Discoveries by Decade (full width)
      fluidRow(
        box(
          title = "Discoveries by Decade (Since 1800)",
          width = 12,
          status = "primary",
          solidHeader = TRUE,
          girafeOutput("decades", height = 350)
        )
      )
    ),
    
    # ========================================================================
    # TAB 3: 🔍 DATA EXPLORER
    # ========================================================================
    
    tabItem(
      tabName = "data",
      
      fluidRow(
        box(
          title = "Meteorite Data Explorer",
          width = 12,
          status = "primary",
          solidHeader = TRUE,
          
          # Header row with count and download button
          fluidRow(
            column(
              width = 6,
              tags$div(
                style = "font-size: 16px; font-weight: bold; padding: 10px 0; color: #2C3E50;",
                textOutput("table_count")
              )
            ),
            column(
              width = 6,
              tags$div(
                style = "text-align: right; padding: 5px 0;",
                downloadButton(
                  outputId = "download_data",
                  label = "Download Data (CSV)",
                  class = "btn-success",
                  icon = icon("download")
                )
              )
            )
          ),
          
          hr(),
          
          # Data table
          DTOutput("data_table"),
          
          # Summary box below table
          tags$div(
            style = "margin-top: 20px; padding: 15px; background-color: #fff3cd; border: 1px solid #ffc107; border-radius: 6px;",
            tags$div(
              style = "display: flex; align-items: center;",
              icon("chart-bar", style = "font-size: 20px; color: #856404; margin-right: 10px;"),
              tags$strong("Dataset Summary:", style = "color: #856404; font-size: 14px;")
            ),
            tags$div(
              style = "margin-top: 8px; font-size: 13px; color: #856404;",
              uiOutput("data_summary")
            )
          )
        )
      )
    ),
    
    # ========================================================================
    # TAB 4: ℹ️ ABOUT
    # ========================================================================
    
    tabItem(
      tabName = "about",
      
      fluidRow(
        box(
          title = "About This Dashboard",
          width = 12,
          status = "info",
          solidHeader = TRUE,
          
          tags$div(
            style = "font-size: 15px; line-height: 1.8; padding: 10px;",
            
            # Introduction
            h3(
              style = "color: #2C3E50; margin-top: 0;",
              icon("meteor", style = "margin-right: 8px;"),
              "NASA Meteorite Explorer"
            ),
            p(
              "This interactive dashboard explores NASA's comprehensive dataset of ",
              strong("45,716 meteorite landings"), " recorded from ", 
              strong("860 CE to 2013"), ". Discover patterns in meteorite discoveries, ",
              "examine global distribution, and explore the fascinating data behind these ",
              "extraterrestrial visitors."
            ),
            
            hr(),
            
            # Dataset Information
            h4(
              style = "color: #2C3E50;",
              icon("database"), " Dataset Information"
            ),
            tags$ul(
              tags$li(
                strong("Source: "), 
                tags$a(
                  href = "https://data.nasa.gov/Space-Science/Meteorite-Landings/gh4g-9sfh",
                  target = "_blank",
                  "NASA Open Data Portal"
                )
              ),
              tags$li(strong("Records: "), "45,716 meteorite landings"),
              tags$li(strong("Time Range: "), "860 CE - 2013"),
              tags$li(strong("Geographic Coverage: "), "Global (all continents)"),
              tags$li(strong("Last Updated: "), "Original NASA dataset")
            ),
            
            hr(),
            
            # Key Features
            h4(
              style = "color: #2C3E50;",
              icon("star"), " Key Features"
            ),
            tags$ul(
              tags$li(
                strong("Global Overview: "), 
                "Interactive map showing all meteorite landings with size-coded markers"
              ),
              tags$li(
                strong("Discovery Timeline: "), 
                "Visualize how meteorite discoveries have increased over time"
              ),
              tags$li(
                strong("Deep Analytics: "), 
                "Filter and analyze by year, mass, type, and discovery status"
              ),
              tags$li(
                strong("Data Explorer: "), 
                "Search, sort, and download the complete dataset"
              ),
              tags$li(
                strong("Interactive Visualizations: "), 
                "All charts built with ggiraph for enhanced interactivity"
              )
            ),
            
            hr(),
            
            # Understanding the Data
            h4(
              style = "color: #2C3E50;",
              icon("question-circle"), " Understanding the Data"
            ),
            
            tags$div(
              style = "margin-left: 20px;",
              
              h5(style = "color: #2C3E50;", "Fell vs Found"),
              tags$ul(
                tags$li(
                  strong(style = "color: #27AE60;", "Fell (Observed): "), 
                  "Meteorites whose fall was observed and recorded (~5% of dataset). ",
                  "These are typically more scientifically valuable because we know ",
                  "exactly when they arrived."
                ),
                tags$li(
                  strong(style = "color: #E67E22;", "Found (Recovered): "), 
                  "Meteorites discovered on the ground, often long after they fell ",
                  "(~95% of dataset). Many are found in deserts or Antarctica where ",
                  "they're easier to spot."
                )
              ),
              
              h5(style = "color: #2C3E50;", "Why So Many from Antarctica?"),
              p(
                "Antarctica is a meteorite hunter's paradise! The ice sheet acts as a ",
                "conveyor belt, concentrating meteorites in certain areas. The dark rocks ",
                "stand out clearly against white ice, and the cold, dry conditions preserve ",
                "them exceptionally well. This is why many modern discoveries come from Antarctica."
              ),
              
              h5(style = "color: #2C3E50;", "Common Meteorite Types"),
              tags$ul(
                tags$li(strong("L6: "), "Low-iron ordinary chondrite (most common)"),
                tags$li(strong("H5/H6: "), "High-iron ordinary chondrites"),
                tags$li(strong("LL6: "), "Low-iron, low-metal chondrite"),
                tags$li(strong("Iron: "), "Metallic meteorites (easier to recognize)"),
                tags$li(strong("Martian/Lunar: "), "Extremely rare specimens from other worlds!")
              )
            ),
            
            hr(),
            
            # Built With
            h4(
              style = "color: #2C3E50;",
              icon("code"), " Built With"
            ),
            p(
              "This dashboard was created using:"
            ),
            tags$ul(
              tags$li(strong("R Shiny: "), "Interactive web application framework"),
              tags$li(strong("shinydashboard: "), "Dashboard layout and components"),
              tags$li(strong("ggiraph: "), "Interactive ggplot2 visualizations"),
              tags$li(strong("leaflet: "), "Interactive mapping"),
              tags$li(strong("DT: "), "Interactive data tables"),
              tags$li(strong("tidyverse: "), "Data manipulation and visualization"),
              tags$li(strong("ggdist: "), "Raincloud plots and distributions")
            ),
            
            hr(),
            
            # About Developer
            h4(
              style = "color: #2C3E50;",
              icon("user"), " About the Developer"
            ),
            p(
              "Created by ", strong("Steven"), " as a portfolio project demonstrating ",
              "professional R Shiny development, data visualization best practices, ",
              "and user-centered dashboard design. This project showcases skills in ",
              "data processing, interactive visualization, and building production-ready ",
              "web applications with R."
            ),
            
            hr(),
            
            # Additional Resources
            h4(
              style = "color: #2C3E50;",
              icon("external-link-alt"), " Additional Resources"
            ),
            tags$ul(
              tags$li(
                tags$a(
                  href = "https://data.nasa.gov/Space-Science/Meteorite-Landings/gh4g-9sfh",
                  target = "_blank",
                  "NASA Meteorite Landings Dataset"
                )
              ),
              tags$li(
                tags$a(
                  href = "https://en.wikipedia.org/wiki/Meteorite_classification",
                  target = "_blank",
                  "Meteorite Classification (Wikipedia)"
                )
              ),
              tags$li(
                tags$a(
                  href = "https://www.lpi.usra.edu/meteor/",
                  target = "_blank",
                  "Meteorite Studies at LPI"
                )
              ),
              tags$li(
                tags$a(
                  href = "https://www.mindat.org/glossary/meteorite",
                  target = "_blank",
                  "Meteorite Glossary (Mindat.org)"
                )
              )
            ),
            
            # Footer
            tags$div(
              style = "margin-top: 30px; padding: 20px; background-color: #f8f9fa; border-radius: 5px; text-align: center;",
              p(
                style = "margin: 0; color: #7f8c8d;",
                "Data current as of 2013 | Built with R Shiny | © 2025"
              )
            )
          )
        )
      )
    )
  )
}