## R/01_load_and_clean.R
## Load and clean NASA Meteorite Landings data

library(here)
library(dplyr)
library(readr)
library(lubridate)
library(glue)

cat("\n🌠 Loading NASA Meteorite Landings Data...\n")
cat(paste(rep("=", 60), collapse = ""))
cat("\n\n")

# 1. Load the raw data ----
cat("📂 Loading raw CSV file...\n")

csv_file <- here("data", "raw", "Meteorite_Landings.csv")

if (!file.exists(csv_file)) {
  cat("❌ Error: Meteorite_Landings.csv not found!\n")
  cat("   Please place the file in: data/raw/\n\n")
  stop("Data file not found")
}

# Load data
meteorites_raw <- read_csv(csv_file, show_col_types = FALSE) |> janitor::clean_names()

cat(glue("✅ Loaded {format(nrow(meteorites_raw), big.mark = ',')} meteorites\n"))
cat(glue("   Columns: {ncol(meteorites_raw)}\n\n"))

# 2. Explore the data ----
cat("🔍 Data Structure:\n")
cat(paste(rep("-", 60), collapse = ""))
cat("\n")
print(glimpse(meteorites_raw))
cat("\n")

cat("📊 Column Names:\n")
print(names(meteorites_raw))
cat("\n")

# 3. Clean the data ----
cat("🧹 Cleaning data...\n\n")

meteorites <- meteorites_raw %>%
  # Already cleaned names with janitor, so no need to rename_with(tolower)
  
  # Remove meteorites with missing coordinates (0, 0 is invalid)
  mutate(
    reclat = ifelse(reclat == 0 & reclong == 0, NA, reclat),
    reclong = ifelse(is.na(reclat), NA, reclong)
  ) %>%
  
  # Fix year issues (some years are BCE coded incorrectly)
  mutate(
    year = as.numeric(year),
    year = ifelse(year < 860 | year > 2025, NA, year)
  ) %>%
  
  # mass_g is already numeric and properly named, just rename for consistency
  rename(mass = mass_g) %>%
  
  # Create mass categories
  mutate(
    mass_category = case_when(
      is.na(mass) ~ "Unknown",
      mass < 100 ~ "Tiny (< 100g)",
      mass < 1000 ~ "Small (100g - 1kg)",
      mass < 10000 ~ "Medium (1kg - 10kg)",
      mass < 100000 ~ "Large (10kg - 100kg)",
      TRUE ~ "Massive (> 100kg)"
    ),
    mass_category = factor(mass_category, levels = c(
      "Tiny (< 100g)", "Small (100g - 1kg)", "Medium (1kg - 10kg)",
      "Large (10kg - 100kg)", "Massive (> 100kg)", "Unknown"
    ))
  ) %>%
  
  # Clean fall/found field
  mutate(
    fall = as.factor(fall)
  ) %>%
  
  # Add decade for time analysis
  mutate(
    decade = floor(year / 10) * 10,
    century = floor(year / 100) * 100
  )

# 4. Data Quality Report ----
cat("📋 Data Quality Report:\n")
cat(paste(rep("-", 60), collapse = ""))
cat("\n\n")

cat(glue("Original records: {format(nrow(meteorites_raw), big.mark = ',')}\n"))
cat(glue("After cleaning: {format(nrow(meteorites), big.mark = ',')}\n\n"))

cat("Missing coordinates:\n")
missing_coords <- sum(is.na(meteorites$reclat))
cat(glue("  {format(missing_coords, big.mark = ',')} meteorites ({round(missing_coords/nrow(meteorites)*100, 1)}%)\n\n"))

cat("Missing mass:\n")
missing_mass <- sum(is.na(meteorites$mass))
cat(glue("  {format(missing_mass, big.mark = ',')} meteorites ({round(missing_mass/nrow(meteorites)*100, 1)}%)\n\n"))

cat("Missing year:\n")
missing_year <- sum(is.na(meteorites$year))
cat(glue("  {format(missing_year, big.mark = ',')} meteorites ({round(missing_year/nrow(meteorites)*100, 1)}%)\n\n"))

# 5. Quick Statistics ----
cat("📊 Quick Statistics:\n")
cat(paste(rep("-", 60), collapse = ""))
cat("\n\n")

# Fell vs Found
cat("Fell vs Found:\n")
print(table(meteorites$fall))
cat("\n")

# Mass statistics (for non-NA values)
cat("Mass statistics (grams):\n")
mass_stats <- meteorites %>%
  filter(!is.na(mass)) %>%
  summarise(
    min = min(mass),
    median = median(mass),
    mean = mean(mass),
    max = max(mass)
  )
print(mass_stats)
cat("\n")

# Year range
cat("Year range:\n")
cat(glue("  Earliest: {min(meteorites$year, na.rm = TRUE)}\n"))
cat(glue("  Latest: {max(meteorites$year, na.rm = TRUE)}\n\n"))

# Top 5 meteorite types
cat("Top 5 meteorite types:\n")
top_types <- meteorites %>%
  count(recclass, sort = TRUE) %>%
  head(5)
print(top_types)
cat("\n")

# 6. Top 10 Largest Meteorites ----
cat("🏆 Top 10 Largest Meteorites:\n")
cat(paste(rep("-", 60), collapse = ""))
cat("\n")

top_10 <- meteorites %>%
  filter(!is.na(mass)) %>%
  arrange(desc(mass)) %>%
  select(name, mass, year, fall, recclass, reclat, reclong) %>%
  head(10)

print(top_10)
cat("\n")

# 7. Geographic Distribution ----
cat("🗺️  Geographic Distribution:\n")
cat(paste(rep("-", 60), collapse = ""))
cat("\n")

# Count by hemisphere
geo_stats <- meteorites %>%
  filter(!is.na(reclat), !is.na(reclong)) %>%
  summarise(
    northern_hemisphere = sum(reclat > 0),
    southern_hemisphere = sum(reclat < 0),
    eastern_hemisphere = sum(reclong > 0),
    western_hemisphere = sum(reclong < 0)
  )

cat("By hemisphere:\n")
cat(glue("  Northern: {format(geo_stats$northern_hemisphere, big.mark = ',')}\n"))
cat(glue("  Southern: {format(geo_stats$southern_hemisphere, big.mark = ',')}\n"))
cat(glue("  Eastern: {format(geo_stats$eastern_hemisphere, big.mark = ',')}\n"))
cat(glue("  Western: {format(geo_stats$western_hemisphere, big.mark = ',')}\n\n"))

# 8. Time Trends ----
cat("📈 Discoveries Over Time:\n")
cat(paste(rep("-", 60), collapse = ""))
cat("\n")

time_trend <- meteorites %>%
  filter(!is.na(year), year >= 1800) %>%
  count(decade) %>%
  arrange(desc(n)) %>%
  head(5)

cat("Top 5 decades for discoveries (since 1800):\n")
print(time_trend)
cat("\n")

# 9. Save cleaned data ----
cat("💾 Saving cleaned data...\n")

output_file <- here("data", "processed", "meteorites_clean.rds")
saveRDS(meteorites, output_file)

cat(glue("✅ Saved to: {output_file}\n\n"))

# Also save as CSV for easy viewing
csv_output <- here("data", "processed", "meteorites_clean.csv")
write_csv(meteorites, csv_output)
cat(glue("✅ Also saved as CSV: {csv_output}\n\n"))

# 10. Summary ----
cat(paste(rep("=", 60), collapse = ""))
cat("\n✨ Data loading and cleaning complete!\n\n")

cat("📊 Dataset Summary:\n")
cat(glue("  Total meteorites: {format(nrow(meteorites), big.mark = ',')}\n"))
cat(glue("  With coordinates: {format(sum(!is.na(meteorites$reclat)), big.mark = ',')}\n"))
cat(glue("  With mass data: {format(sum(!is.na(meteorites$mass)), big.mark = ',')}\n"))
cat(glue("  Year range: {min(meteorites$year, na.rm = TRUE)} - {max(meteorites$year, na.rm = TRUE)}\n"))
cat(glue("  Fell (observed): {sum(meteorites$fall == 'Fell', na.rm = TRUE)}\n"))
cat(glue("  Found (discovered): {sum(meteorites$fall == 'Found', na.rm = TRUE)}\n\n"))

cat("🎯 Next steps:\n")
cat("  1. Review the statistics above\n")
cat("  2. I'll create a visualization script to explore the data\n")
cat("  3. Then we'll build the Shiny app!\n\n")

cat("💡 Interesting findings to explore in the app:\n")
cat("  • Where do most meteorites land?\n")
cat("  • How has discovery rate changed over time?\n")
cat("  • What are the most common types?\n")
cat("  • Fell vs Found patterns\n\n")

