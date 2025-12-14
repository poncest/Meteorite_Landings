## R/ui_main.R
## Main UI structure: header, sidebar, and dashboard shell
## Tabs content is loaded from ui_tabs.R

create_ui <- function() {
  
  dashboardPage(
    
    skin = "black",
    
    # ========================================================================
    # HEADER
    # ========================================================================
    
    dashboardHeader(
      title = "NASA Meteorite Explorer",
      titleWidth = 350,
      tags$li(
        class = "dropdown",
        tags$a(
          href = "#",
          icon("info-circle", style = "font-size: 18px;"),
          onclick = "Shiny.setInputValue('show_info_modal', Math.random());"
        )
      )
    ),
    
    # ========================================================================
    # SIDEBAR
    # ========================================================================
    
    dashboardSidebar(
      width = 250,
      
      sidebarMenu(
        id = "tabs",
        
        menuItem(
          "Global Overview",
          tabName = "overview",
          icon = icon("globe")
        ),
        
        menuItem(
          "Deep Dive Analytics",
          tabName = "analytics",
          icon = icon("chart-bar")
        ),
        
        menuItem(
          "Data Explorer",
          tabName = "data",
          icon = icon("table")
        ),
        
        menuItem(
          "About",
          tabName = "about",
          icon = icon("info-circle")
        )
      ),
      
      # Connect With Us section at bottom of sidebar
      tags$div(
        style = "position: absolute; bottom: 20px; width: 100%; padding: 0 15px;",
        tags$hr(style = "border-color: rgba(255,255,255,0.2);"),
        tags$div(
          style = "color: #b8c7ce; font-size: 12px; margin-bottom: 10px;",
          strong("Connect With Us")
        ),
        tags$div(
          style = "text-align: center;",
          tags$a(
            href = "https://www.linkedin.com/in/steven-ponce/",
            target = "_blank",
            style = "color: #0077b5; font-size: 24px; margin-right: 15px;",
            icon("linkedin")
          ),
          tags$a(
            href = "https://stevenponce.netlify.app/",
            target = "_blank",
            style = "color: #b8c7ce; font-size: 24px;",
            icon("globe")
          )
        )
      )
    ),
    
    # ========================================================================
    # BODY
    # ========================================================================
    
    dashboardBody(
      
      # Enable shinyjs for interactivity
      useShinyjs(),
      
      # Info Modal
      tags$div(
        id = "info_modal",
        class = "modal fade",
        tabindex = "-1",
        role = "dialog",
        tags$div(
          class = "modal-dialog",
          role = "document",
          tags$div(
            class = "modal-content",
            tags$div(
              class = "modal-header",
              tags$h4(class = "modal-title", "About This Dashboard"),
              tags$button(
                type = "button",
                class = "close",
                `data-dismiss` = "modal",
                HTML("&times;")
              )
            ),
            tags$div(
              class = "modal-body",
              h5("Data Source"),
              p(
                "Data from: ",
                tags$a(
                  href = "https://catalog.data.gov/dataset/meteorite-landings",
                  target = "_blank",
                  "Meteorite Landings"
                )
              ),
              p("45,716 meteorite landings | 860 CE - 2013"),
              hr(),
              h5("Links"),
              p(
                tags$strong("Live Dashboard: "),
                tags$a(
                  href = "#",
                  "NASA Meteorite Explorer"
                )
              ),
              p(
                tags$strong("Source Code: "),
                tags$a(
                  href = "https://github.com/poncest/nasa-meteorite-explorer",
                  target = "_blank",
                  "GitHub Repository"
                )
              ),
              hr(),
              h5("Credits"),
              p("Designed by: Steven Ponce, 2025"),
              p(
                "Portfolio project demonstrating professional R Shiny development"
              )
            ),
            tags$div(
              class = "modal-footer",
              tags$button(
                type = "button",
                class = "btn btn-default",
                `data-dismiss` = "modal",
                "Close"
              )
            )
          )
        )
      ),
      
      # Custom CSS styling
      tags$head(
        tags$style(HTML("
          /* Main background */
          .content-wrapper {
            background-color: #ecf0f1;
          }
          
          /* Box styling */
          .box {
            border-radius: 5px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
          }
          
          /* Box headers - neutral dark color */
          .box.box-solid.box-primary > .box-header {
            background-color: #34495e;
            color: #ffffff;
          }
          
          .box.box-solid.box-warning > .box-header {
            background-color: #E67E22;
            color: #ffffff;
          }
          
          .box.box-solid.box-info > .box-header {
            background-color: #34495e;
            color: #ffffff;
          }
          
          /* Value boxes - uniform professional styling */
          .small-box {
            border-radius: 5px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
          }
          
          /* Navy color for all value boxes - matches primary theme */
          .small-box.bg-navy {
            background-color: #2C3E50 !important;
          }
          
          .small-box.bg-navy .icon {
            color: rgba(255, 255, 255, 0.2);
          }
          
          /* Big numbers in value boxes */
          .small-box h3 {
            font-size: 2.2em;
            font-weight: bold;
            margin: 0 0 5px 0;
          }
          
          .small-box p {
            font-size: 1em;
          }
          
          /* Filter box styling */
          .filter-box {
            background: white;
            padding: 15px;
            border-radius: 5px;
            margin-bottom: 15px;
          }
          
          /* Header */
          .main-header .logo {
            font-weight: 600;
            font-size: 17px;
            background-color: #2C3E50;
          }
          
          .main-header .navbar {
            background-color: #2C3E50;
          }
          
          /* Sidebar */
          .sidebar-menu > li > a {
            font-size: 15px;
          }
          
          /* Active tab highlight */
          .sidebar-menu > li.active > a {
            border-left-color: #27AE60;
            background-color: #1e282c;
          }
          
          /* Data table styling */
          .dataTables_wrapper {
            padding: 10px;
          }
          
          /* Download button */
          .btn-success {
            background-color: #27AE60 !important;
            border-color: #27AE60 !important;
          }
          
          .btn-success:hover {
            background-color: #229954 !important;
            border-color: #229954 !important;
          }
          
          /* Reset filters button */
          .btn-warning {
            background-color: #E67E22 !important;
            border-color: #E67E22 !important;
          }
          
          .btn-warning:hover {
            background-color: #D35400 !important;
            border-color: #D35400 !important;
          }
          
          /* Box titles */
          .box-title {
            font-size: 16px;
            font-weight: 600;
          }
        "))
      ),
      
      # Load tab contents from ui_tabs.R
      create_tabs()
    )
  )
}