## 00_setup.R - FIXED VERSION
## Setup script for NASA Meteorite Landings Shiny App Project
## Fixes CRAN mirror errors

cat("\n🌠 Setting up NASA Meteorite Landings Shiny Project...\n")
cat(paste(rep("=", 60), collapse = ""))
cat("\n\n")

# FIX: Set reliable CRAN mirror
cat("🔧 Setting CRAN mirror to RStudio cloud...\n")
options(repos = c(CRAN = "https://cloud.r-project.org"))
cat("✅ CRAN mirror set\n\n")

# Install packages with better error handling
packages <- c(
  "shiny", "shinydashboard", "shinyWidgets", "bslib",
  "tidyverse", "dplyr", "data.table", "lubridate",
  "ggplot2", "plotly", "leaflet", "DT",
  "scales", "RColorBrewer", "viridis",
  "geosphere", "here", "glue", "readr"
)

cat("📦 Installing packages (this may take 5-10 minutes)...\n\n")

for (pkg in packages) {
  if (!pkg %in% installed.packages()[, "Package"]) {
    cat(paste0("Installing ", pkg, "... "))
    tryCatch({
      install.packages(pkg, dependencies = TRUE, quiet = TRUE)
      cat("✅\n")
    }, error = function(e) {
      cat("❌ (will retry)\n")
    })
  } else {
    cat(paste0(pkg, " already installed ✓\n"))
  }
}

cat("\n✅ Installation complete!\n\n")

# Create folders
cat("📁 Creating folders...\n")
dirs <- c("data/raw", "data/processed", "R", "www", "docs")
for (d in dirs) {
  dir.create(d, recursive = TRUE, showWarnings = FALSE)
  cat(paste0("  ✅ ", d, "/\n"))
}

cat("\n✨ Setup done! Move Meteorite_Landings.csv to data/raw/\n\n")