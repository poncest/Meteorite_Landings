## R/server.R
## Main server logic for NASA Meteorite Explorer
## Handles reactive filtering, value boxes, data table, and downloads

create_server <- function(input, output, session) {
  
  # ==========================================================================
  # INFO MODAL
  # ==========================================================================
  
  observeEvent(input$show_info_modal, {
    shinyjs::runjs("$('#info_modal').modal('show');")
  })
  
  # ==========================================================================
  # INITIALIZE FILTER INPUTS
  # ==========================================================================
  
  # Update mass slider range based on actual data
  observe({
    mass_max <- log10(max(meteorites$mass, na.rm = TRUE))
    updateSliderInput(
      session,
      "mass_range",
      max = ceiling(mass_max),
      value = c(0, ceiling(mass_max))
    )
  })
  
  # Update meteorite type choices based on actual data
  observe({
    type_choices <- c("All", sort(unique(meteorites$recclass)))
    updatePickerInput(
      session,
      "meteorite_type",
      choices = type_choices,
      selected = "All"
    )
  })
  
  # ==========================================================================
  # REACTIVE DATA FILTERING
  # ==========================================================================
  
  # Main filtered dataset - responds to all filter inputs
  filtered_data <- reactive({
    
    # Start with full dataset
    data <- meteorites
    
    # Apply year filter
    if (!is.null(input$year_range)) {
      data <- data %>% 
        filter(year >= input$year_range[1] & year <= input$year_range[2])
    }
    
    # Apply mass filter (log scale)
    if (!is.null(input$mass_range)) {
      data <- data %>% 
        filter(!is.na(mass)) %>%
        filter(log10(mass) >= input$mass_range[1] & 
                 log10(mass) <= input$mass_range[2])
    }
    
    # Apply type filter
    if (!is.null(input$meteorite_type) && 
        !"All" %in% input$meteorite_type && 
        length(input$meteorite_type) > 0) {
      data <- data %>% 
        filter(recclass %in% input$meteorite_type)
    }
    
    # Apply fall status filter
    if (!is.null(input$fall_status) && input$fall_status != "all") {
      data <- data %>% 
        filter(fall == input$fall_status)
    }
    
    data
  })
  
  # ==========================================================================
  # RESET FILTERS
  # ==========================================================================
  
  observeEvent(input$reset_filters, {
    
    # Reset year range
    updateSliderInput(
      session, 
      "year_range", 
      value = c(year_min, year_max)
    )
    
    # Reset mass range
    mass_max <- log10(max(meteorites$mass, na.rm = TRUE))
    updateSliderInput(
      session, 
      "mass_range", 
      value = c(0, ceiling(mass_max))
    )
    
    # Reset type filter
    updatePickerInput(
      session, 
      "meteorite_type", 
      selected = "All"
    )
    
    # Reset status filter
    updateRadioButtons(
      session, 
      "fall_status", 
      selected = "all"
    )
  })
  
  # ==========================================================================
  # GLOBAL OVERVIEW - REACTIVE FILTERING
  # ==========================================================================
  
  # Filtered data for overview charts
  overview_filtered <- reactive({
    req(input$overview_year_range)
    
    meteorites %>%
      filter(
        year >= input$overview_year_range[1],
        year <= input$overview_year_range[2]
      )
  })
  
  # Reset overview filters
  observeEvent(input$overview_reset_filters, {
    updateSliderInput(session, "overview_year_range", value = c(860, 2013))
  })
  
  # ==========================================================================
  # VALUE BOXES (TAB 1 - OVERVIEW) - Clean white style
  # ==========================================================================
  
  # Total meteorites count
  output$box_total <- renderUI({
    tagList(
      div(style = "font-size: 36px; font-weight: 300; color: #212529; margin-bottom: 8px;",
          format(total_meteorites, big.mark = ",")),
      div(style = "font-size: 13px; color: #6c757d; margin-bottom: 5px;",
          "Total Meteorites"),
      div(style = "font-size: 11px; color: #6c757d;",
          paste0(year_min, " - ", year_max))
    )
  })
  
  # Largest meteorite
  output$box_largest <- renderUI({
    mass_tonnes <- round(largest_meteorite$mass / 1e6, 1)
    
    tagList(
      div(style = "font-size: 36px; font-weight: 300; color: #212529; margin-bottom: 8px;",
          largest_meteorite$name),
      div(style = "font-size: 13px; color: #6c757d; margin-bottom: 5px;",
          "Largest Meteorite"),
      div(style = "font-size: 11px; color: #6c757d;",
          paste0(format(mass_tonnes, big.mark = ","), " tonnes"))
    )
  })
  
  # Year range
  output$box_years <- renderUI({
    span_years <- year_max - year_min
    
    tagList(
      div(style = "font-size: 36px; font-weight: 300; color: #212529; margin-bottom: 8px;",
          year_range),
      div(style = "font-size: 13px; color: #6c757d; margin-bottom: 5px;",
          "Year Range"),
      div(style = "font-size: 11px; color: #6c757d;",
          paste0(format(span_years, big.mark = ","), " years of data"))
    )
  })
  
  # Percentage observed falling
  output$box_fell <- renderUI({
    tagList(
      div(style = "font-size: 36px; font-weight: 300; color: #212529; margin-bottom: 8px;",
          paste0(fell_pct, "%")),
      div(style = "font-size: 13px; color: #6c757d; margin-bottom: 5px;",
          "Observed Falling"),
      div(style = "font-size: 11px; color: #6c757d;",
          paste0(format(fell_count, big.mark = ","), " of ", format(total_meteorites, big.mark = ",")))
    )
  })
  
  # ==========================================================================
  # VALUE BOXES (TAB 2 - ANALYTICS) - Filtered statistics
  # ==========================================================================
  
  # Count of filtered meteorites
  output$analytics_box_count <- renderUI({
    data <- filtered_data()
    total <- nrow(data)
    
    tagList(
      div(style = "font-size: 36px; font-weight: 300; color: #212529; margin-bottom: 8px;",
          format(total, big.mark = ",")),
      div(style = "font-size: 13px; color: #6c757d; margin-bottom: 5px;",
          "Meteorites"),
      div(style = "font-size: 11px; color: #6c757d;",
          paste0(round(total/total_meteorites*100, 1), "% of total"))
    )
  })
  
  # Average mass
  output$analytics_box_avg_mass <- renderUI({
    data <- filtered_data() %>% filter(!is.na(mass))
    avg_mass <- mean(data$mass, na.rm = TRUE)
    
    tagList(
      div(style = "font-size: 36px; font-weight: 300; color: #212529; margin-bottom: 8px;",
          ifelse(avg_mass > 1000, 
                 paste0(round(avg_mass/1000, 1), " kg"),
                 paste0(round(avg_mass, 0), " g"))),
      div(style = "font-size: 13px; color: #6c757d; margin-bottom: 5px;",
          "Average Mass"),
      div(style = "font-size: 11px; color: #6c757d;",
          paste0(format(nrow(data), big.mark = ","), " with mass data"))
    )
  })
  
  # Largest in filtered set
  output$analytics_box_largest <- renderUI({
    data <- filtered_data() %>% filter(!is.na(mass)) %>% arrange(desc(mass))
    
    if (nrow(data) == 0) {
      largest_name <- "N/A"
      largest_mass <- ""
    } else {
      largest_name <- data$name[1]
      largest_mass <- ifelse(data$mass[1] > 1e6,
                             paste0(round(data$mass[1]/1e6, 1), " tonnes"),
                             paste0(round(data$mass[1]/1000, 1), " kg"))
    }
    
    tagList(
      div(style = "font-size: 36px; font-weight: 300; color: #212529; margin-bottom: 8px;",
          largest_name),
      div(style = "font-size: 13px; color: #6c757d; margin-bottom: 5px;",
          "Largest"),
      div(style = "font-size: 11px; color: #6c757d;",
          largest_mass)
    )
  })
  
  # Fell percentage in filtered set
  output$analytics_box_fell_pct <- renderUI({
    data <- filtered_data()
    fell_count <- sum(data$fall == "Fell", na.rm = TRUE)
    fell_pct <- round(fell_count / nrow(data) * 100, 1)
    
    tagList(
      div(style = "font-size: 36px; font-weight: 300; color: #212529; margin-bottom: 8px;",
          paste0(fell_pct, "%")),
      div(style = "font-size: 13px; color: #6c757d; margin-bottom: 5px;",
          "Observed Falling"),
      div(style = "font-size: 11px; color: #6c757d;",
          paste0(format(fell_count, big.mark = ","), " meteorites"))
    )
  })
  
  # ==========================================================================
  # TEXT OUTPUTS
  # ==========================================================================
  
  # Filter count for Analytics tab
  output$filter_count <- renderText({
    n <- nrow(filtered_data())
    paste0(format(n, big.mark = ","), " meteorites")
  })
  
  # Table count for Data Explorer tab
  output$table_count <- renderText({
    n <- nrow(filtered_data())
    paste0("Showing ", format(n, big.mark = ","), " meteorites")
  })
  
  # Data summary for Data Explorer tab
  output$data_summary <- renderUI({
    data <- filtered_data()
    fell_count <- sum(data$fall == "Fell", na.rm = TRUE)
    found_count <- sum(data$fall == "Found", na.rm = TRUE)
    with_mass <- sum(!is.na(data$mass))
    avg_mass_kg <- round(mean(data$mass, na.rm = TRUE) / 1000, 1)
    
    HTML(paste0(
      format(nrow(data), big.mark = ","), " meteorites displayed | ",
      format(fell_count, big.mark = ","), " observed falling (", round(fell_count/nrow(data)*100, 1), "%) | ",
      format(found_count, big.mark = ","), " found later (", round(found_count/nrow(data)*100, 1), "%) | ",
      format(with_mass, big.mark = ","), " with mass data | ",
      "Average mass: ", avg_mass_kg, " kg"
    ))
  })
  
  # ==========================================================================
  # DATA TABLE (TAB 3 - DATA EXPLORER)
  # ==========================================================================
  
  output$data_table <- renderDT({
    
    # Prepare table data with selected columns
    table_data <- filtered_data() %>%
      select(
        Name = name,
        Type = recclass,
        `Mass (g)` = mass,
        Year = year,
        Latitude = reclat,
        Longitude = reclong,
        Status = fall,
        Category = mass_category
      ) %>%
      mutate(
        `Mass (g)` = ifelse(
          is.na(`Mass (g)`), 
          "Unknown", 
          format(round(`Mass (g)`, 1), big.mark = ",", scientific = FALSE)
        ),
        Year = ifelse(is.na(Year), "Unknown", as.character(as.integer(Year))),
        Latitude = ifelse(is.na(Latitude), "Unknown", round(Latitude, 4)),
        Longitude = ifelse(is.na(Longitude), "Unknown", round(Longitude, 4)),
        Category = ifelse(is.na(Category), "Unknown", Category)
      )
    
    # Create data table
    datatable(
      table_data,
      options = list(
        pageLength = 25,
        lengthMenu = c(10, 25, 50, 100, 250),
        scrollX = TRUE,
        dom = 'Blfrtip',
        searchHighlight = TRUE,
        order = list(list(3, 'desc'))  # Sort by Year descending
      ),
      rownames = FALSE,
      class = 'cell-border stripe hover',
      filter = 'top',
      selection = 'none'
    ) %>%
      formatStyle(
        'Status',
        backgroundColor = styleEqual(
          c('Fell', 'Found'),
          c('#d5f4e6', '#ffe5cc')  # Light green for Fell, light orange for Found
        )
      )
  })
  
  # ==========================================================================
  # DOWNLOAD HANDLER (TAB 3)
  # ==========================================================================
  
  output$download_data <- downloadHandler(
    
    filename = function() {
      paste0("nasa_meteorites_", Sys.Date(), ".csv")
    },
    
    content = function(file) {
      # Export filtered data with all columns
      export_data <- filtered_data() %>%
        select(
          name,
          recclass,
          mass,
          year,
          reclat,
          reclong,
          fall,
          mass_category,
          decade,
          century
        )
      
      write.csv(export_data, file, row.names = FALSE)
    }
  )
  
  # ==========================================================================
  # ADD CHART OUTPUTS (from server_charts.R)
  # ==========================================================================
  
  add_chart_outputs(input, output, session, filtered_data, overview_filtered)
  
}