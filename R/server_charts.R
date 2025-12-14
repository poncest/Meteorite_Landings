## R/server_charts.R
## Chart rendering functions for NASA Meteorite Explorer
## All 7 interactive visualizations (1 leaflet map + 6 ggiraph charts)

# Add chart outputs to the server
# filtered_data is passed as a reactive from server.R

add_chart_outputs <- function(input, output, session, filtered_data, overview_filtered) {
  
  # ==========================================================================
  # CHART 1: LEAFLET MAP (TAB 1 - OVERVIEW)
  # ==========================================================================
  
  output$map_overview <- renderLeaflet({
    
    # Use FILTERED dataset for overview
    map_data <- overview_filtered() %>%
      filter(!is.na(reclat), !is.na(reclong)) %>%
      mutate(
        # Size markers based on log mass
        marker_size = case_when(
          is.na(mass) ~ 3,
          mass < 100 ~ 4,
          mass < 1000 ~ 6,
          mass < 10000 ~ 8,
          mass < 100000 ~ 10,
          TRUE ~ 12
        ),
        # Color based on fall status
        marker_color = ifelse(fall == "Fell", colors_accent1, colors_accent2),
        # Popup text
        popup_text = paste0(
          "<strong>", name, "</strong><br>",
          "Type: ", recclass, "<br>",
          "Mass: ", ifelse(is.na(mass), "Unknown", 
                           paste0(format(round(mass, 1), big.mark = ","), " g")), "<br>",
          "Year: ", ifelse(is.na(year), "Unknown", year), "<br>",
          "Status: ", fall
        )
      )
    
    # Create leaflet map
    leaflet(map_data) %>%
      addProviderTiles(providers$Esri.WorldGrayCanvas) %>%
      addCircleMarkers(
        lng = ~reclong,
        lat = ~reclat,
        radius = ~marker_size,
        color = ~marker_color,
        fillColor = ~marker_color,
        fillOpacity = 0.6,
        stroke = TRUE,
        weight = 1,
        popup = ~popup_text,
        clusterOptions = markerClusterOptions(
          maxClusterRadius = 50,
          spiderfyOnMaxZoom = TRUE
        )
      ) %>%
      setView(lng = 0, lat = 20, zoom = 2)
  })
  
  # ==========================================================================
  # CHART 2: TIMELINE (TAB 1 - OVERVIEW)
  # ==========================================================================
  
  output$timeline_overview <- renderGirafe({
    
    # Use FILTERED dataset for overview
    timeline_data <- overview_filtered() %>%
      filter(year >= 1800) %>%
      count(year, name = "discoveries") %>%
      arrange(year)
    
    # Create plot
    p <- ggplot(timeline_data, aes(x = year, y = discoveries)) +
      geom_line(color = colors_primary, linewidth = 1.2, alpha = 0.7) +
      geom_point_interactive(
        aes(
          tooltip = paste0(
            "Year: ", year, "\n",
            "Discoveries: ", format(discoveries, big.mark = ",")
          ),
          data_id = year
        ),
        color = colors_accent1,
        size = 2.5,
        alpha = 0.8
      ) +
      geom_smooth(
        method = "loess",
        se = TRUE,
        color = colors_accent2,
        fill = colors_accent2,
        alpha = 0.2,
        linewidth = 0.8
      ) +
      labs(
        x = "Year",
        y = "Number of Discoveries",
        title = NULL
      ) +
      scale_y_continuous(labels = scales::comma) +
      theme_meteorite() +
      theme(
        panel.grid.major.y = element_line(color = "gray90", linewidth = 0.3)
      )
    
    # Render with ggiraph
    girafe(
      ggobj = p,
      width_svg = 10,
      height_svg = 6,
      options = ggiraph_opts
    )
  })
  
  # ==========================================================================
  # CHART 3: RAINCLOUD (TAB 1 - OVERVIEW)
  # ==========================================================================
  
  output$raincloud_overview <- renderGirafe({
    
    # Use FILTERED dataset for overview
    raincloud_data <- overview_filtered() %>%
      filter(!is.na(mass), mass > 0) %>%
      # Sample if too many points (for performance)
      {if(nrow(.) > 4000) slice_sample(., n = 4000) else .} %>%
      mutate(
        tooltip = paste0(
          "<b>", name, "</b><br>",
          "Mass: ", format(round(mass, 1), big.mark = ","), " g<br>",
          "Type: ", recclass, "<br>",
          "Year: ", ifelse(is.na(year), "Unknown", year)
        ),
        data_id = row_number()
      )
    
    # Create plot
    p <- ggplot(raincloud_data, aes(x = mass, y = fall, fill = fall, color = fall)) +
      # Half violin
      stat_halfeye(
        adjust = 0.5,
        width = 0.6,
        .width = 0,
        justification = -0.2,
        point_colour = NA,
        alpha = 0.7
      ) +
      # Box plot
      geom_boxplot(
        width = 0.15,
        outlier.shape = NA,
        alpha = 0.5
      ) +
      # Points with jitter
      geom_point_interactive(
        aes(tooltip = tooltip, data_id = data_id),
        size = 1.5,
        alpha = 0.3,
        position = position_jitter(seed = 42, width = 0, height = 0.05)
      ) +
      scale_x_log10(
        labels = scales::comma,
        breaks = c(1, 10, 100, 1000, 10000, 100000, 1000000, 10000000)
      ) +
      scale_fill_manual(
        values = c("Fell" = colors_accent1, "Found" = colors_accent2)
      ) +
      scale_color_manual(
        values = c("Fell" = colors_accent1, "Found" = colors_accent2)
      ) +
      labs(
        x = "Mass (grams, log scale)",
        y = NULL,
        title = NULL
      ) +
      theme_meteorite() +
      theme(
        legend.position = "none",
        panel.grid.major.x = element_line(color = "gray90", linewidth = 0.3)
      )
    
    # Render with ggiraph
    girafe(
      ggobj = p,
      width_svg = 10,
      height_svg = 6,
      options = ggiraph_opts
    )
  })
  
  # ==========================================================================
  # CHART 4: MASS DISTRIBUTION (TAB 2 - ANALYTICS)
  # ==========================================================================
  
  output$mass_dist <- renderGirafe({
    
    # Use FILTERED data
    mass_data <- filtered_data() %>%
      filter(!is.na(mass), mass > 0)
    
    # Handle empty data
    if (nrow(mass_data) == 0) {
      p <- ggplot() +
        annotate("text", x = 0.5, y = 0.5, 
                 label = "No data available with current filters",
                 size = 6, color = "gray50") +
        theme_void()
    } else {
      # Create plot
      p <- ggplot(mass_data, aes(x = mass)) +
        geom_histogram_interactive(
          aes(
            tooltip = after_stat(paste0("Count: ", format(count, big.mark = ","))),
            data_id = after_stat(seq_along(count))
          ),
          bins = 40,
          fill = colors_primary,
          color = "white",
          alpha = 0.8,
          linewidth = 0.2
        ) +
        scale_x_log10(
          labels = scales::comma,
          breaks = c(1, 10, 100, 1000, 10000, 100000, 1000000, 10000000)
        ) +
        labs(
          x = "Mass (grams, log scale)",
          y = "Count",
          title = NULL
        ) +
        theme_meteorite() +
        theme(
          panel.grid.major = element_line(color = "gray90", linewidth = 0.3)
        )
    }
    
    # Render with ggiraph
    girafe(
      ggobj = p,
      width_svg = 10,
      height_svg = 5,
      options = ggiraph_opts
    )
  })
  
  # ==========================================================================
  # CHART 5: TOP 10 TYPES (TAB 2 - ANALYTICS)
  # ==========================================================================
  
  output$top_types <- renderGirafe({
    
    # Use FILTERED data
    top_data <- filtered_data() %>%
      count(recclass, sort = TRUE) %>%
      slice_head(n = 10) %>%
      mutate(recclass = forcats::fct_reorder(recclass, n))
    
    # Handle empty data
    if (nrow(top_data) == 0) {
      p <- ggplot() +
        annotate("text", x = 0.5, y = 0.5, 
                 label = "No data available with current filters",
                 size = 6, color = "gray50") +
        theme_void()
    } else {
      # Create plot
      p <- ggplot(top_data, aes(x = n, y = recclass)) +
        geom_col_interactive(
          aes(
            tooltip = paste0(
              "Type: ", recclass, "\n",
              "Count: ", format(n, big.mark = ",")
            ),
            data_id = recclass
          ),
          fill = colors_primary,
          alpha = 0.8
        ) +
        geom_text(
          aes(label = format(n, big.mark = ",")),
          hjust = -0.2,
          size = 3.5,
          color = colors_primary,
          fontface = "bold"
        ) +
        scale_x_continuous(
          expand = expansion(mult = c(0, 0.15)),
          labels = scales::comma
        ) +
        labs(
          x = "Number of Meteorites",
          y = NULL,
          title = NULL
        ) +
        theme_meteorite() +
        theme(
          panel.grid.major.x = element_line(color = "gray90", linewidth = 0.3)
        )
    }
    
    # Render with ggiraph
    girafe(
      ggobj = p,
      width_svg = 8,
      height_svg = 6,
      options = ggiraph_opts
    )
  })
  
  # ==========================================================================
  # CHART 6: MASS CATEGORIES (TAB 2 - ANALYTICS)
  # ==========================================================================
  
  output$mass_categories <- renderGirafe({
    
    # Use FILTERED data
    cat_data <- filtered_data() %>%
      filter(!is.na(mass_category)) %>%
      count(mass_category) %>%
      mutate(
        # Update category labels to be more descriptive
        mass_category = case_when(
          mass_category == "Massive" ~ "Massive (> 100kg)",
          mass_category == "Very Large" ~ "Large (10kg - 100kg)",
          mass_category == "Large" ~ "Medium (1kg - 10kg)",
          mass_category == "Medium" ~ "Small (100g - 1kg)",
          mass_category == "Small" ~ "Tiny (10g - 100g)",
          mass_category == "Micro" ~ "Micro (< 10g)",
          TRUE ~ mass_category
        ),
        mass_category = factor(
          mass_category,
          levels = c("Massive (> 100kg)", "Large (10kg - 100kg)", "Medium (1kg - 10kg)",
                     "Small (100g - 1kg)", "Tiny (10g - 100g)", "Micro (< 10g)")
        )
      ) %>%
      arrange(desc(mass_category))
    
    # Handle empty data
    if (nrow(cat_data) == 0) {
      p <- ggplot() +
        annotate("text", x = 0.5, y = 0.5, 
                 label = "No data available with current filters",
                 size = 6, color = "gray50") +
        theme_void()
    } else {
      # Create plot
      p <- ggplot(cat_data, aes(x = n, y = mass_category)) +
        geom_col_interactive(
          aes(
            tooltip = paste0(
              "Category: ", mass_category, "\n",
              "Count: ", format(n, big.mark = ",")
            ),
            data_id = mass_category
          ),
          fill = colors_primary,
          alpha = 0.9
        ) +
        geom_text(
          aes(label = format(n, big.mark = ",")),
          hjust = -0.2,
          size = 4.5,
          color = colors_primary,
          fontface = "bold"
        ) +
        scale_x_continuous(
          expand = expansion(mult = c(0, 0.12)),
          labels = scales::comma
        ) +
        labs(
          x = "Count",
          y = NULL,
          title = NULL
        ) +
        theme_meteorite() +
        theme(
          panel.grid.major.y = element_blank(),
          panel.grid.major.x = element_line(color = "gray90", linewidth = 0.3),
          axis.text.y = element_text(face = "bold", size = 13)
        )
    }
    
    # Render with ggiraph
    girafe(
      ggobj = p,
      width_svg = 8,
      height_svg = 6,
      options = ggiraph_opts
    )
  })
  
  # ==========================================================================
  # CHART 7: DISCOVERIES BY DECADE (TAB 2 - ANALYTICS)
  # ==========================================================================
  
  output$decades <- renderGirafe({
    
    # Use FILTERED data, filter to 1800+
    decade_data <- filtered_data() %>%
      filter(year >= 1800, !is.na(decade)) %>%
      count(decade) %>%
      arrange(decade)
    
    # Handle empty data
    if (nrow(decade_data) == 0) {
      p <- ggplot() +
        annotate("text", x = 0.5, y = 0.5, 
                 label = "No data available with current filters",
                 size = 6, color = "gray50") +
        theme_void()
    } else {
      # Create plot
      p <- ggplot(decade_data, aes(x = decade, y = n)) +
        geom_col_interactive(
          aes(
            tooltip = paste0(
              "Decade: ", decade, "s\n",
              "Discoveries: ", format(n, big.mark = ",")
            ),
            data_id = decade
          ),
          fill = colors_primary,
          alpha = 0.9,
          width = 8
        ) +
        scale_x_continuous(
          breaks = seq(1800, 2020, by = 20)
        ) +
        scale_y_continuous(
          labels = scales::comma,
          expand = expansion(mult = c(0, 0.1))
        ) +
        labs(
          x = "Decade",
          y = "Number of Discoveries",
          title = NULL
        ) +
        theme_meteorite() +
        theme(
          panel.grid.major.x = element_blank(),
          panel.grid.major.y = element_line(color = "gray90", linewidth = 0.3),
          axis.text.x = element_text(angle = 45, hjust = 1)
        )
    }
    
    # Render with ggiraph
    girafe(
      ggobj = p,
      width_svg = 10,
      height_svg = 5,
      options = ggiraph_opts
    )
  })
  
}