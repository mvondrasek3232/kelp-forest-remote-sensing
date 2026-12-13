# Kelp! I Need Somebody! Kelp Forest Change & Climate Variability in California 

A remote sensing study that uses Landsat-derived kelp canopy data to compare how northern and southern California kelp forests responded to the 2014-2016 marine heatwave, and how closely canopy loss tracks sea surface temperature.


## Overview

Kelp forests are among the most productive ecosystems on Earth, and they are sensitive to warming ocean temperatures, especially the prolonged marine heatwave of 2014-2016 known as "the Blob." This project uses satellite remote sensing to measure how kelp canopy extent changed in two contrasting regions of the California coast: bull kelp (*Nereocystis luetkeana*) off **Mendocino** in the north, and giant kelp (*Macrocystis pyrifera*) off **Point Loma-La Jolla** in the south. It compares a 2009-2013 baseline, the 2015 heatwave peak and the 2023-2025 recovery period, and relates the changes to sea surface temperature (SST) anomalies.

**Question:** How did kelp canopy in northern and southern California change before, during and after the 2014-2016 marine heatwave, and how strongly is canopy area linked to sea surface temperature anomalies in each region?

## Data

| Dataset | Source | Resolution | Use |
|---|---|---|---|
| Landsat kelp canopy (Landsat 5, 7, 8, 9) | [SBC LTER, knb-lter-sbc.74](https://portal.edirepository.org/nis/mapbrowse?packageid=knb-lter-sbc.74.35) | 30 m, quarterly | Canopy maps and percent-change grid |
| Regional kelp canopy totals | [Kelpwatch.org](https://kelpwatch.org) | Regional aggregates, quarterly | Canopy time series for correlation |
| Daily SST anomaly (OISST v2.1) | [NOAA via CoastWatch ERDDAP](https://coastwatch.pfeg.noaa.gov/erddap/griddap/ncdcOisst21Agg_LonPM180.html) | 0.25°, daily | SST anomaly maps and time series |
| Coastline, states, islands | [Natural Earth](https://www.naturalearthdata.com) | 1:10m | Basemap and land mask |

- **Study areas:** Mendocino (northern California) and Point Loma-La Jolla (San Diego County)
- **Study periods:** baseline 2004-2013 (for percent of normal); before 2009-2013; heatwave peak 2015; recent 2023-2025
- **SST anomalies** are relative to NOAA's 1971-2000 climatology.

## Methods

1. **Kelp canopy detection.** I used the published SBC LTER/Kelpwatch canopy product rather than classifying the imagery myself. In that product, kelp canopy is mapped from cloud-masked Landsat surface reflectance using multiple endmember spectral mixture analysis (MESMA), which gives the fraction of each 30 m pixel covered by floating canopy.
2. **Preprocessing (Python).** Extracted the station pixels for each region from the statewide netCDF, took the annual maximum of the quarterly canopy area, averaged each period (2009-2013, 2015, 2023-2025), and wrote the results to a GeoPackage of 30 m pixel squares in EPSG:3310 (NAD83 / California Albers).
3. **Mapping (QGIS).** Built the study area map, SST anomaly maps, a 2 x 3 grid of kelp canopy (region x period), and a 5 km grid of percent change in canopy. Grid cells with less than 0.27 ha of baseline canopy were excluded so that small areas don't produce misleading percentages.
4. **Statistics (R).** Expressed each year's maximum canopy as a percent of the 2004-2013 mean, averaged SST anomalies by region and year, and tested the relationship with Spearman and Pearson correlations, using both same-year and previous-year SST.

![Methods flowchart](images/fig5_methods_flowchart.png)

## Tools

- **Languages:** Python (netCDF4, geopandas, shapely) and R (ggplot2, patchwork)
- **Geospatial:** QGIS 3 (print layouts, Processing Toolbox, Esri basemaps)
- **Poster:** Microsoft PowerPoint (30" x 40")

## Repository structure

```
├── README.md
├── scripts/
│   ├── kelp_sst_analysis.R      # correlations and Figure 4
│   └── flowchart.py             # methods flowchart (Figure 5)
├── data/
│   ├── kelp_sst_yearly.csv      # yearly canopy (% of baseline) and SST anomaly
│   └── kelp_sst_correlations.csv
├── images/                      # poster figures
└── poster/
    └── Kelp_Poster_VonDrasek.pdf
```

The raw Landsat netCDF (~2.3 GB) and the derived GeoPackage (~137 MB) are too large for GitHub. Download them from the sources above. 

## Results 

Northern bull kelp collapsed almost completely during the heatwave, falling to about **4% of its 2004-2013 average in 2015**, and it has stayed between 1% and 5% in most years since. Southern giant kelp declined less (31-46% of baseline during 2014-2016) and has partly recovered, even though southern SST anomalies were larger (about +2.0 °C vs. +0.8 °C in 2015). Canopy was negatively correlated with SST in both regions, more strongly in the north (Spearman ρ = -0.68, p < 0.001) than in the south (ρ = -0.45, p = 0.003). This suggests that factors beyond temperature, such as the purple urchin outbreak that followed sea star wasting disease, help explain the northern collapse. 

![Kelp canopy before, during and after the marine heatwave](images/fig3_kelp_canopy_grid.png)
*Kelp canopy extent in Mendocino (top) and Point Loma-La Jolla (bottom) for 2009-2013, 2015 and 2023-2025. Data: SBC LTER Landsat kelp canopy (30 m).*

![Kelp canopy vs. SST anomaly](images/fig4_kelp_vs_sst.png)
*Annual kelp canopy (% of the 2004-2013 mean) and mean SST anomaly for each region, with Spearman correlations.*

## About 

Created by Marisa Von Drasek as the final research project for GISC 24800,
Introduction to Remote Sensing Analysis (Autumn 2026), at the University of Chicago.
