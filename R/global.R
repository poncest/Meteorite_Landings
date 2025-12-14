## R/global.R
## Global setup for NASA Meteorite Explorer Shiny App
## Loads packages, data, defines colors/theme, pre-calculates stats

# ============================================================================
# LOAD PACKAGES
# ============================================================================

# library(terra)    
# library(raster)   
library(leaflet)  
library(shiny)
library(shinydashboard)
library(shinyWidgets)
library(shinyjs)
library(ggiraph)
library(ggdist)
library(DT)
library(dplyr)
library(ggplot2)
library(scales)
# library(here)
library(forcats)
library(janitor)

# ============================================================================
# LOAD DATA
# ============================================================================

# meteorites <- readRDS(here("data", "processed", "meteorites_clean.rds"))
meteorites <- readRDS(file.path("data", "processed", "meteorites_clean.rds"))


cat("✅ Loaded", format(nrow(meteorites), big.mark = ","), "meteorites\n")

# ============================================================================
# COLOR PALETTE
# ============================================================================

colors_primary <- "#2C3E50"    
colors_accent1 <- "#27AE60"    
colors_accent2 <- "#E67E22"    
colors_neutral <- "#95A5A6"    

# ============================================================================
# GGPLOT THEME
# ============================================================================

theme_meteorite <- function() {
  theme_minimal(base_size = 14) +
    theme(
      # Text
      text = element_text(family = "sans", color = colors_primary),
      plot.title = element_text(size = 18, face = "bold", 
                                color = colors_primary, margin = margin(b = 10)),
      plot.subtitle = element_text(size = 13, color = colors_neutral, 
                                   margin = margin(b = 15)),
      axis.title = element_text(size = 13, face = "bold", color = colors_primary),
      axis.text = element_text(size = 12, color = colors_primary),
      
      # Grid
      panel.grid.major = element_line(color = "#E0E0E0", linewidth = 0.3),
      panel.grid.minor = element_blank(),
      
      # Background
      plot.background = element_rect(fill = "white", color = NA),
      panel.background = element_rect(fill = "white", color = NA),
      
      # Legend
      legend.position = "top",
      legend.title = element_text(size = 12, face = "bold"),
      legend.text = element_text(size = 11)
    )
}

# ============================================================================
# GGIRAPH OPTIONS (for interactive charts)
# ============================================================================

ggiraph_opts <- list(
  opts_hover(css = "fill:orange;stroke:black;stroke-width:2px;cursor:pointer;"),
  opts_tooltip(
    css = "background-color:white;padding:10px;border-radius:5px;box-shadow:0 2px 4px rgba(0,0,0,0.2);font-family:sans-serif;",
    opacity = 0.95
  ),
  opts_sizing(rescale = TRUE)
)

# ============================================================================
# PRE-CALCULATE SUMMARY STATISTICS (for value boxes)
# ============================================================================

# Total meteorites
total_meteorites <- nrow(meteorites)

# Largest meteorite
largest_meteorite <- meteorites %>%
  filter(!is.na(mass)) %>%
  arrange(desc(mass)) %>%
  slice(1)

# Year range
year_min <- min(meteorites$year, na.rm = TRUE)
year_max <- max(meteorites$year, na.rm = TRUE)
year_range <- paste0(year_min, " - ", year_max)

# Percentage that were observed falling
fell_count <- sum(meteorites$fall == "Fell", na.rm = TRUE)
fell_pct <- round(fell_count / total_meteorites * 100, 1)

# Summary for console
cat("\n📊 Summary Statistics:\n")
cat("   Total meteorites:", format(total_meteorites, big.mark = ","), "\n")
cat("   Largest:", largest_meteorite$name, "-", 
    format(round(largest_meteorite$mass / 1000000, 1), nsmall = 1), "tonnes\n")
cat("   Year range:", year_range, "\n")
cat("   Observed falling:", fell_pct, "%\n")
cat("\n✨ Global setup complete!\n\n")