# NASA Meteorite Explorer

[**View Live Dashboard**](https://0l6jpd-steven-ponce.shinyapps.io/Meteorite_Landings/)

An interactive R Shiny dashboard for exploring NASA's comprehensive dataset of **45,716 meteorite landings** recorded from **860 CE to 2013**. This portfolio project demonstrates professional Shiny development, data visualization best practices, and user-centered dashboard design.

This project was built as a **portfolio-quality example** of how to design, deploy, and document a production-ready Shiny dashboard using real-world data and professional UX principles.

![R](https://img.shields.io/badge/R-276DC3?style=flat\&logo=r\&logoColor=white)
![Shiny](https://img.shields.io/badge/Shiny-blue?style=flat\&logo=RStudio\&logoColor=white)
![Status](https://img.shields.io/badge/Status-Active-success)
![License](https://img.shields.io/badge/License-MIT-green)

---

## Features

### **Global Overview**

* **Interactive Map**: Visualize meteorite landings worldwide with size-coded markers and clustering
* **Discovery Timeline**: Explore how meteorite discoveries have increased since 1800
* **Mass Distribution**: Compare observed falls vs. found meteorites using raincloud plots
* **Year Filtering**: Focus on specific time periods to analyze discovery patterns

### **Deep Dive Analytics**

* **Advanced Filtering**: Filter by year, mass, meteorite type, and discovery status
* **Mass Distribution Analysis**: Interactive histogram showing meteorite masses (log scale)
* **Top 10 Meteorite Types**: Identify the most common meteorite classifications
* **Mass Categories**: Explore meteorites grouped by size (Micro to Massive)
* **Decade Analysis**: Visualize discovery trends by decade since 1800
* **Real-time Statistics**: Value boxes showing filtered metrics (count, average mass, largest, % observed)

### **Data Explorer**

* **Interactive Data Table**: Search, sort, and filter the complete dataset
* **Export Functionality**: Download filtered data as CSV
* **Summary Statistics**: Real-time summary of displayed data

### **About**

* Dataset information and context
* Data interpretation guide (Fell vs Found, Antarctica concentration)
* Common meteorite types reference
* Technical stack details

---

## Project Structure

```
Meteorite_Landings/
├── app.R
├── R/
│   ├── global.R
│   ├── ui_main.R
│   ├── ui_tabs.R
│   ├── server.R
│   └── server_charts.R
├── data/
│   └── processed/
│       └── meteorites_clean.rds
└── README.md
```

---

## Installation (Local Development)

### Prerequisites

* R (≥ 4.0.0)
* RStudio (recommended)

### Dependencies

All required packages are assumed to be available at runtime. For local development only, install missing packages as needed.

```r
install.packages(c(
  "shiny", "shinydashboard", "shinyWidgets", "shinyjs",
  "ggiraph", "ggdist", "leaflet", "DT",
  "dplyr", "ggplot2", "scales", "forcats"
))
```

### Clone Repository

```bash
git clone https://github.com/poncest/Meteorite_Landings.git
cd Meteorite_Landings
```

### Run Application

```r
shiny::runApp()
```

---

## Data Source

**Dataset**: NASA Meteorite Landings  
**Source**: [https://catalog.data.gov/dataset/meteorite-landings](https://catalog.data.gov/dataset/meteorite-landings)  
**Records**: 45,716  
**Time Range**: 860 CE – 2013

---

## Design Philosophy

* Clean, modern UI with consistent layout
* Interactive charts and maps
* Modular, maintainable code
* Performance-aware design

---

## Author

**Steven Ponce**  
LinkedIn: [https://www.linkedin.com/in/steven-ponce/](https://www.linkedin.com/in/steven-ponce/)  
Portfolio: [https://stevenponce.netlify.app/](https://stevenponce.netlify.app/)

---

<p align="center"><strong>Built with ❤️ using R Shiny</strong><br/>
<em>Portfolio Project · 2025</em></p>
