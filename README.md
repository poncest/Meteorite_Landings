---
editor_options: 
  markdown: 
    wrap: 72
---

# NASA Meteorite Explorer

An interactive R Shiny dashboard for exploring NASA's comprehensive
dataset of 45,716 meteorite landings recorded from 860 CE to 2013. This
portfolio project demonstrates professional Shiny development, data
visualization best practices, and user-centered dashboard design.

![R](https://img.shields.io/badge/R-276DC3?style=flat&logo=r&logoColor=white)
![Shiny](https://img.shields.io/badge/Shiny-blue?style=flat&logo=RStudio&logoColor=white)
![Status](https://img.shields.io/badge/Status-Active-success)
![License](https://img.shields.io/badge/License-MIT-green)

------------------------------------------------------------------------

## 📊 Features

### **Global Overview**

-   **Interactive Map**: Visualize all meteorite landings worldwide with
    size-coded markers and clustering
-   **Discovery Timeline**: Explore how meteorite discoveries have
    increased since 1800
-   **Mass Distribution**: Compare observed falls vs. found meteorites
    using raincloud plots
-   **Year Filtering**: Focus on specific time periods to analyze
    discovery patterns

### **Deep Dive Analytics**

-   **Advanced Filtering**: Filter by year, mass, meteorite type, and
    discovery status
-   **Mass Distribution Analysis**: Interactive histogram showing the
    distribution of meteorite masses (log scale)
-   **Top 10 Meteorite Types**: Identify the most common meteorite
    classifications
-   **Mass Categories**: Explore meteorites grouped by size (Micro to
    Massive)
-   **Decade Analysis**: Visualize discovery trends by decade since 1800
-   **Real-time Statistics**: Value boxes showing filtered metrics
    (count, average mass, largest, % observed)

### **Data Explorer**

-   **Interactive Data Table**: Search, sort, and filter the complete
    dataset
-   **Export Functionality**: Download filtered data as CSV
-   **Summary Statistics**: Real-time summary of displayed data

### **About**

-   Dataset information and context
-   Data interpretation guide (Fell vs Found, Antarctica concentration)
-   Common meteorite types reference
-   Technical stack details

------------------------------------------------------------------------

## Live Demo

[**View Live Dashboard**](#) *(Add your deployed app URL here)*

------------------------------------------------------------------------

## Project Structure

```         
nasa-meteorite-explorer/
├── app.R                      # Main application file
├── R/
│   ├── global.R              # Global setup, data loading, theme
│   ├── ui_main.R             # Dashboard structure and styling
│   ├── ui_tabs.R             # Tab layouts and components
│   ├── server.R              # Server logic and reactive filtering
│   └── server_charts.R       # Chart rendering functions
├── data/
│   └── processed/
│       └── meteorites_clean.rds  # Processed dataset
└── README.md                 # Project documentation
```

------------------------------------------------------------------------

## Installation

### Prerequisites

-   R (≥ 4.0.0)
-   RStudio (recommended)

### Required Packages

``` r
install.packages(c(
  "shiny",
  "shinydashboard",
  "shinyWidgets",
  "shinyjs",
  "ggiraph",
  "ggdist",
  "leaflet",
  "DT",
  "dplyr",
  "ggplot2",
  "scales",
  "here",
  "forcats"
))
```

### Clone Repository

``` bash
git clone https://github.com/poncest/nasa-meteorite-explorer.git
cd nasa-meteorite-explorer
```

### Run Application

``` r
# In R or RStudio
shiny::runApp()
```

------------------------------------------------------------------------

## Data Source

**Dataset**: NASA Meteorite Landings\
**Source**: [Meteorite Landings -
Data.gov](https://catalog.data.gov/dataset/meteorite-landings)\
**Records**: 45,716 meteorite landings\
**Time Range**: 860 CE - 2013\
**Geographic Coverage**: Global (all continents)

### Data Processing

The raw NASA dataset was cleaned and processed to: - Remove records with
missing critical information - Standardize location coordinates - Create
derived fields (decade, century, mass categories) - Add fall/found
status flags

------------------------------------------------------------------------

## Key Insights

### Understanding the Data

**Fell vs Found** - **Fell (Observed)**: \~5% of dataset - Meteorites
whose fall was observed and recorded. More scientifically valuable. -
**Found (Recovered)**: \~95% of dataset - Meteorites discovered on the
ground, often long after they fell.

**Antarctica Concentration** Many modern discoveries come from
Antarctica where the ice sheet acts as a conveyor belt, concentrating
meteorites in certain areas. Dark rocks stand out clearly against white
ice, and cold, dry conditions preserve them exceptionally well.

**Common Meteorite Types** - **L6**: Low-iron ordinary chondrite (most
common) - **H5/H6**: High-iron ordinary chondrites - **LL6**: Low-iron,
low-metal chondrite - **Iron**: Metallic meteorites (easier to
recognize) - **Martian/Lunar**: Extremely rare specimens from other
worlds

------------------------------------------------------------------------

## Design Philosophy

This dashboard follows professional data visualization and UX
principles:

### **Visual Design**

-   Clean, modern interface with consistent color palette
-   Professional typography and spacing
-   Subtle shadows and borders for depth
-   Dark blue-gray primary color (#2C3E50) with green (#27AE60) and
    amber (#E67E22) accents

### **User Experience**

-   **Progressive Disclosure**: Key metrics visible first, then filters
    for exploration
-   **Consistent Layout**: Both main tabs follow the same pattern (Boxes
    → Filters → Charts)
-   **Interactive Visualizations**: All charts use ggiraph for hover
    tooltips and interactivity
-   **Responsive Filtering**: Real-time updates across all
    visualizations
-   **Export Capability**: Download filtered data for further analysis

### **Technical Approach**

-   **Modular Architecture**: Separate files for UI, server logic, and
    chart rendering
-   **Reactive Programming**: Efficient data filtering and chart updates
-   **Performance**: Sampling large datasets for smooth interactivity
-   **Accessibility**: Clean code structure for maintenance and
    extension

------------------------------------------------------------------------

## Technical Stack

| Technology         | Purpose                               |
|--------------------|---------------------------------------|
| **R Shiny**        | Interactive web application framework |
| **shinydashboard** | Dashboard layout and components       |
| **ggiraph**        | Interactive ggplot2 visualizations    |
| **leaflet**        | Interactive mapping                   |
| **DT**             | Interactive data tables               |
| **tidyverse**      | Data manipulation and visualization   |
| **ggdist**         | Raincloud plots and distributions     |

------------------------------------------------------------------------

## Screenshots

<details>

<summary>Click to view screenshots</summary>

### Global Overview

![Global Overview](screenshots/global-overview.png) *Interactive map
showing meteorite landings worldwide with year filtering*

### Deep Dive Analytics

![Analytics](screenshots/analytics.png) *Advanced filtering with
real-time statistics and multiple chart types*

### Data Explorer

![Data Explorer](screenshots/data-explorer.png) *Searchable data table
with export functionality*

</details>

------------------------------------------------------------------------

## Skills Demonstrated

This project showcases:

-   ✅ **R Shiny Development**: Building production-ready interactive
    dashboards
-   ✅ **Data Visualization**: Creating clear, insightful charts with
    ggplot2 and ggiraph
-   ✅ **UI/UX Design**: Professional interface design and user
    experience
-   ✅ **Reactive Programming**: Efficient data filtering and state
    management
-   ✅ **Code Organization**: Modular, maintainable code structure
-   ✅ **Data Processing**: Cleaning and transforming raw datasets
-   ✅ **Spatial Visualization**: Interactive maps with Leaflet
-   ✅ **Documentation**: Clear, comprehensive README and code comments

------------------------------------------------------------------------

## Author

**Steven Ponce**

-   💼 LinkedIn:
    [steven-ponce](https://www.linkedin.com/in/steven-ponce/)
-   🌐 Portfolio:
    [stevenponce.netlify.app](https://stevenponce.netlify.app/)

------------------------------------------------------------------------

## License

This project is licensed under the MIT License - see the
[LICENSE](LICENSE) file for details.

------------------------------------------------------------------------

## Acknowledgments

-   **NASA** for providing the comprehensive meteorite landings dataset
-   **Data.gov** for hosting and maintaining the open data portal
-   **R Shiny Community** for excellent documentation and examples
-   **Posit (RStudio)** for the Shiny framework and development tools

------------------------------------------------------------------------

## References

-   [NASA Meteorite Landings
    Dataset](https://catalog.data.gov/dataset/meteorite-landings)
-   [Meteorite Classification
    (Wikipedia)](https://en.wikipedia.org/wiki/Meteorite_classification)
-   [Shiny Documentation](https://shiny.posit.co/)
-   [R Graph Gallery](https://r-graph-gallery.com/)

------------------------------------------------------------------------

## Contributing

While this is primarily a portfolio project, suggestions and feedback
are welcome! Feel free to:

-   Open an issue for bugs or feature requests
-   Submit pull requests for improvements
-   Share your thoughts on the design and functionality

------------------------------------------------------------------------

## Show Your Support

If you found this project interesting or useful, please consider giving
it a star! It helps others discover the project and motivates continued
development.

------------------------------------------------------------------------

::: {align="center"}
**Built with ❤️ using R Shiny**

*Data current as of 2013 \| Portfolio Project 2025*
:::
