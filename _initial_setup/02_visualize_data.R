## 02_visualize_FINAL_GGIRAPH.R
## Final polished visualizations with all improvements

library(here)
library(dplyr)
library(ggplot2)
library(ggiraph)
library(ggdist)
library(leaflet)
library(scales)

cat("\n🎨 Creating Final Polished Visualizations...\n")
cat(paste(rep("=", 60), collapse = ""))
cat("\n\n")

# === COLOR PALETTE OPTIONS ===
# Try these alternative color schemes - uncomment the one you like!

# OPTION 1: Teal & Coral (warm, modern)
# colors_accent1 <- "#FF6B6B"  # Coral red
# colors_accent2 <- "#4ECDC4"  # Teal

# OPTION 2: Purple & Orange (bold, distinctive)
# colors_accent1 <- "#9B59B6"  # Purple
# colors_accent2 <- "#F39C12"  # Orange

# OPTION 3: Navy & Gold (professional, elegant)
# colors_accent1 <- "#34495E"  # Navy
# colors_accent2 <- "#F1C40F"  # Gold

# OPTION 4: Forest Green & Amber (natural, warm)
colors_accent1 <- "#27AE60"  # Forest green
colors_accent2 <- "#E67E22"  # Amber/burnt orange

# OPTION 5: Deep Blue & Warm Red (classic but softer than before)
# colors_accent1 <- "#C0392B"  # Deep red
# colors_accent2 <- "#2980B9"  # Deep blue

# Keep these the same
colors_primary <- "#2C3E50"
colors_neutral <- "#95A5A6"

cat("🎨 Color scheme: Forest Green & Amber\n")
cat(paste0("   Fell (observed): ", colors_accent1, "\n"))
cat(paste0("   Found (discovered): ", colors_accent2, "\n\n"))

# === THEME ===
theme_meteorite <- function() {
  theme_minimal(base_size = 14) +
    theme(
      text = element_text(family = "sans", color = colors_primary),
      plot.title = element_text(size = 18, face = "bold", color = colors_primary, margin = margin(b = 10)),
      plot.subtitle = element_text(size = 13, color = colors_neutral, margin = margin(b = 15)),
      axis.title = element_text(size = 13, face = "bold", color = colors_primary),
      axis.text = element_text(size = 12, color = colors_primary),
      panel.grid.major = element_line(color = "#E0E0E0", linewidth = 0.3),
      panel.grid.minor = element_blank(),
      plot.background = element_rect(fill = "white", color = NA),
      panel.background = element_rect(fill = "white", color = NA),
      legend.position = "top",
      legend.title = element_text(size = 12, face = "bold"),
      legend.text = element_text(size = 11)
    )
}

# === GGIRAPH OPTIONS ===
ggiraph_opts <- list(
  opts_hover(css = "fill:orange;stroke:black;stroke-width:2px;cursor:pointer;"),
  opts_tooltip(
    css = "background-color:white;padding:10px;border-radius:5px;box-shadow:0 2px 4px rgba(0,0,0,0.2);font-family:sans-serif;",
    opacity = 0.95
  ),
  opts_sizing(rescale = TRUE)
)

# Load data
cat("📂 Loading data...\n")
meteorites <- readRDS(here("data", "processed", "meteorites_clean.rds"))
cat(paste0("✅ Loaded ", format(nrow(meteorites), big.mark = ","), " meteorites\n\n"))

meteorites_mapped <- meteorites %>% filter(!is.na(reclat), !is.na(reclong))

# === 1. MAP ===
cat("🗺️  Creating map...\n")

map <- leaflet(meteorites_mapped) %>%
  addProviderTiles(providers$Esri.WorldGrayCanvas) %>%
  addCircleMarkers(
    lng = ~reclong,
    lat = ~reclat,
    radius = ~ifelse(is.na(mass), 2, pmin(log10(mass + 1) * 0.8, 8)),
    color = "#2C3E50",
    fillColor = ~ifelse(fall == "Fell", colors_accent1, colors_accent2),
    fillOpacity = 0.6,
    stroke = TRUE,
    weight = 0.3,
    opacity = 0.8,
    popup = ~paste0(
      "<div style='font-family: sans-serif; padding: 5px;'>",
      "<b style='font-size: 14px; color: ", colors_primary, ";'>", name, "</b><br>",
      "<hr style='margin: 5px 0; border: none; border-top: 1px solid #ddd;'>",
      "<table style='font-size: 12px;'>",
      "<tr><td><b>Type:</b></td><td>", recclass, "</td></tr>",
      "<tr><td><b>Mass:</b></td><td>", 
      ifelse(is.na(mass), "Unknown", 
             ifelse(mass < 1000, paste0(format(mass, big.mark = ","), " g"),
                    ifelse(mass < 1000000, paste0(format(mass/1000, big.mark = ",", digits = 1), " kg"),
                           paste0(format(mass/1000000, big.mark = ",", digits = 1), " tonnes")))),
      "</td></tr>",
      "<tr><td><b>Year:</b></td><td>", ifelse(is.na(year), "Unknown", year), "</td></tr>",
      "<tr><td><b>Status:</b></td><td>", fall, "</td></tr>",
      "</table></div>"
    )
  ) %>%
  addLegend(
    position = "bottomright",
    colors = c(colors_accent1, colors_accent2),
    labels = c("Fell (observed)", "Found (discovered)"),
    title = "Status",
    opacity = 1
  )

cat("✅ Map created\n\n")

# === 2. TIMELINE - FIXED (add points!) ===
cat("📈 Creating timeline...\n")

timeline_data <- meteorites %>%
  filter(!is.na(year), year >= 1800) %>%
  count(year) %>%
  mutate(
    tooltip = paste0("<b>Year: ", year, "</b><br>Discoveries: ", format(n, big.mark = ","))
  )

p_timeline_gg <- ggplot(timeline_data, aes(x = year, y = n)) +
  # Line
  geom_line(color = colors_primary, linewidth = 1.2) +
  # Interactive points on top!
  geom_point_interactive(
    aes(tooltip = tooltip, data_id = year),
    color = colors_primary,
    size = 2,
    alpha = 0.6
  ) +
  # Trend line
  geom_smooth(method = "loess", color = colors_accent1, se = FALSE, linewidth = 0.8) +
  scale_y_continuous(labels = comma) +
  labs(
    title = "Meteorite Discoveries Over Time",
    subtitle = "Annual discoveries since 1800 with trend line",
    x = "Year",
    y = "Number of Discoveries"
  ) +
  theme_meteorite()

p_timeline_interactive <- girafe(
  ggobj = p_timeline_gg,
  width_svg = 10, height_svg = 6,
  options = ggiraph_opts
)

cat("✅ Timeline created\n\n")

# === 3. MASS DISTRIBUTION ===
cat("📊 Creating mass distribution...\n")

p_mass_gg <- meteorites %>%
  filter(!is.na(mass), mass > 0) %>%
  ggplot(aes(x = mass)) +
  geom_histogram_interactive(
    bins = 50,
    aes(
      tooltip = after_stat(paste0("<b>Count:</b> ", format(count, big.mark = ","), " meteorites")),
      data_id = after_stat(seq_along(count))  # UNIQUE ID for each bar!
    ),
    fill = colors_primary, 
    alpha = 0.8, 
    color = "white", 
    linewidth = 0.2
  ) +
  scale_x_log10(labels = comma) +
  scale_y_continuous(labels = comma) +
  labs(
    title = "Meteorite Mass Distribution",
    subtitle = "Most meteorites are small, with a few massive outliers",
    x = "Mass (grams, log scale)",
    y = "Count"
  ) +
  theme_meteorite()

p_mass_interactive <- girafe(
  ggobj = p_mass_gg,
  width_svg = 10, height_svg = 6,
  options = ggiraph_opts
)

cat("✅ Mass distribution created\n\n")

# === 4. TOP TYPES ===
cat("🏆 Creating top types...\n")

top_types <- meteorites %>%
  count(recclass, sort = TRUE) %>%
  head(10) %>%
  mutate(
    tooltip = paste0("<b>", recclass, "</b><br>Count: ", format(n, big.mark = ","))
  )

p_types_gg <- ggplot(top_types, aes(x = n, y = reorder(recclass, n))) +
  geom_col_interactive(
    aes(tooltip = tooltip, data_id = recclass),
    fill = colors_primary, 
    alpha = 0.9
  ) +
  geom_text(aes(label = comma(n)), hjust = -0.2, size = 4.5, color = colors_primary, fontface = "bold") +
  scale_x_continuous(labels = comma, expand = expansion(mult = c(0, 0.15))) +
  labs(
    title = "Top 10 Meteorite Classifications",
    subtitle = "Most common meteorite types in the dataset",
    x = "Count",
    y = NULL
  ) +
  theme_meteorite() +
  theme(
    panel.grid.major.y = element_blank(),
    axis.text.y = element_text(face = "bold", size = 13)
  )

p_types_interactive <- girafe(
  ggobj = p_types_gg,
  width_svg = 10, height_svg = 6,
  options = ggiraph_opts
)

cat("✅ Types created\n\n")

# === 5. RAINCLOUD - FIXED (add coord_flip!) ===
cat("⚖️  Creating raincloud...\n")

set.seed(42)
raincloud_data <- meteorites %>%
  filter(!is.na(fall), !is.na(mass), mass > 0)

if (nrow(raincloud_data) > 4000) {
  raincloud_data <- raincloud_data %>%
    group_by(fall) %>%
    slice_sample(n = 2000) %>%
    ungroup()
}

raincloud_data <- raincloud_data %>%
  mutate(
    tooltip = paste0(
      "<b>", name, "</b><br>",
      "Mass: ", format(mass, big.mark = ","), " g<br>",
      "Type: ", recclass, "<br>",
      "Year: ", ifelse(is.na(year), "Unknown", year)
    ),
    data_id = row_number()
  )

p_fell_found_gg <- ggplot(raincloud_data, aes(y = fall, x = mass, fill = fall, color = fall)) +  # Swapped x and y
  stat_halfeye(
    adjust = 0.5,
    width = 0.6,
    .width = 0,
    justification = -0.2,
    point_colour = NA,
    alpha = 0.7
  ) +
  geom_boxplot(
    width = 0.15,
    outlier.shape = NA,
    alpha = 0.5
  ) +
  geom_point_interactive(
    aes(tooltip = tooltip, data_id = data_id),
    size = 1.5,
    alpha = 0.3,
    position = position_jitter(seed = 42, height = 0.05)  # Changed width to height
  ) +
  scale_x_log10(labels = comma) +  # Now x is mass
  scale_fill_manual(values = c("Fell" = colors_accent1, "Found" = colors_accent2)) +
  scale_color_manual(values = c("Fell" = colors_accent1, "Found" = colors_accent2)) +
  labs(
    title = "Fell vs Found: Mass Distribution",
    subtitle = "Raincloud plot showing distribution, quartiles, and individual meteorites",
    y = NULL,  # Swapped
    x = "Mass (grams, log scale)"  # Swapped
  ) +
  theme_meteorite() +
  theme(legend.position = "none")

p_fell_found_interactive <- girafe(
  ggobj = p_fell_found_gg,
  width_svg = 10, height_svg = 6,
  options = ggiraph_opts
)

cat("✅ Raincloud created\n\n")

# === 6. MASS CATEGORIES ===
cat("📦 Creating mass categories...\n")

category_data <- meteorites %>%
  filter(!is.na(mass_category)) %>%
  count(mass_category) %>%
  mutate(
    mass_category = factor(mass_category, levels = c(
      "Massive (> 100kg)", "Large (10kg - 100kg)", "Medium (1kg - 10kg)",
      "Small (100g - 1kg)", "Tiny (< 100g)", "Unknown"
    )),
    tooltip = paste0("<b>", mass_category, "</b><br>Count: ", format(n, big.mark = ","))
  )

p_categories_gg <- ggplot(category_data, aes(x = n, y = mass_category)) +
  geom_col_interactive(
    aes(tooltip = tooltip, data_id = mass_category),
    fill = colors_primary, 
    alpha = 0.9
  ) +
  geom_text(aes(label = comma(n)), hjust = -0.2, size = 4.5, color = colors_primary, fontface = "bold") +
  scale_x_continuous(labels = comma, expand = expansion(mult = c(0, 0.12))) +
  labs(
    title = "Meteorites by Mass Category",
    subtitle = "Distribution across size categories",
    x = "Count",
    y = NULL
  ) +
  theme_meteorite() +
  theme(
    panel.grid.major.y = element_blank(),
    axis.text.y = element_text(face = "bold", size = 13)
  )

p_categories_interactive <- girafe(
  ggobj = p_categories_gg,
  width_svg = 10, height_svg = 6,
  options = ggiraph_opts
)

cat("✅ Categories created\n\n")

# === 7. DECADES ===
cat("📅 Creating decades...\n")

decade_data <- meteorites %>%
  filter(!is.na(decade), decade >= 1800) %>%
  count(decade) %>%
  mutate(
    tooltip = paste0("<b>", decade, "s</b><br>Discoveries: ", format(n, big.mark = ","))
  )

p_decades_gg <- ggplot(decade_data, aes(x = decade, y = n)) +
  geom_col_interactive(
    aes(tooltip = tooltip, data_id = decade),
    fill = colors_primary, 
    alpha = 0.9, 
    width = 8
  ) +
  scale_y_continuous(labels = comma) +
  scale_x_continuous(breaks = seq(1800, 2020, 20)) +
  labs(
    title = "Meteorite Discoveries by Decade",
    subtitle = "Dramatic increase starting in the 1970s",
    x = "Decade",
    y = "Number of Discoveries"
  ) +
  theme_meteorite() +
  theme(panel.grid.major.x = element_blank())

p_decades_interactive <- girafe(
  ggobj = p_decades_gg,
  width_svg = 10, height_svg = 6,
  options = ggiraph_opts
)

cat("✅ Decades created\n\n")

# === SUMMARY ===
cat(paste(rep("=", 60), collapse = ""))
cat("\n✨ Final visualizations complete!\n\n")

cat("🎨 Color Options Available:\n")
cat("  Edit the script to try different color schemes:\n")
cat("  • Teal & Coral (warm, modern)\n")
cat("  • Purple & Orange (bold)\n")
cat("  • Navy & Gold (elegant)\n")
cat("  • Forest Green & Amber (current) ✓\n")
cat("  • Deep Blue & Warm Red (classic)\n\n")

cat("✅ All fixes applied:\n")
cat("  • Timeline: Added interactive points\n")
cat("  • Histogram: Now fully interactive\n")
cat("  • Raincloud: Flipped horizontal!\n")
cat("  • Colors: Forest green & amber\n\n")

cat("🚀 Ready for Shiny!\n\n")

list(
  map = map,
  timeline = p_timeline_interactive,
  mass_dist = p_mass_interactive,
  types = p_types_interactive,
  fell_found = p_fell_found_interactive,
  categories = p_categories_interactive,
  decades = p_decades_interactive
)