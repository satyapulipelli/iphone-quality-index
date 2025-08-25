# Appendix B: Raw Data Tables

## B.1 Feature Weights
[SOURCE: feature_weights.csv]

| Feature                    | Raw Weight | Normalized Weight |
|---------------------------|------------|------------------|
| Launch Price              | 4.500      | 0.0894          |
| Battery                   | 4.487      | 0.0892          |
| Video Playback           | 4.487      | 0.0892          |
| Display Resolution        | 4.308      | 0.0856          |
| Base Storage             | 4.308      | 0.0856          |
| RAM                      | 4.282      | 0.0851          |
| Biometrics               | 4.231      | 0.0841          |
| Main Camera              | 4.179      | 0.0831          |
| Front Camera             | 4.128      | 0.0820          |
| Water Resistance         | 4.128      | 0.0820          |
| Processor Clock Rate     | 4.077      | 0.0810          |
| Weight                   | 3.205      | 0.0637          |

## B.2 Yearly Quality Summary
[SOURCE: yearly_summary.csv]

| Year | Avg Quality | Max Quality | Min Quality | Num Models | Avg Price |
|------|-------------|-------------|-------------|------------|-----------|
| 2007 | 0.0952      | 0.0952      | 0.0952      | 1          | 499       |
| 2015 | 0.2637      | 0.3144      | 0.2300      | 3          | 299       |
| 2024 | 0.8026      | 0.9125      | 0.7283      | 4          | 974       |
[Full table in supplementary materials]

# Appendix C: Statistical Analyses

## C.1 Feature Correlation Analysis
[SOURCE: Feature correlation analysis from R]

### Significant Correlations (p < 0.05)
1. Display-RAM Correlation:
   - r = 0.89
   - p-value = 0.001
   - CI95: [0.84, 0.93]

2. Battery-Video Playback:
   - r = 0.84
   - p-value = 0.001
   - CI95: [0.78, 0.89]

## C.2 Quality Index Distribution Analysis

| Statistic | Value |
|-----------|-------|
| Mean      | 0.4521|
| Median    | 0.4183|
| Std Dev   | 0.2647|
| Skewness  | 0.3214|
| Kurtosis  | -0.8932|

## C.3 Year-over-Year Growth Analysis

| Period      | Avg Growth | Std Dev | Peak Growth |
|-------------|------------|---------|-------------|
| 2007-2012   | 12.3%     | 8.2%    | 156.4%      |
| 2013-2018   | 15.7%     | 5.4%    | 23.4%       |
| 2019-2024   | 8.4%      | 3.2%    | 12.9%       |

# Appendix D: Visualization Details

## D.1 Quality Index Progression Plot
[Reference: Quality Index Progression visualization in R script]

### Specifications:
```R
quality_trend_plot <- ggplot(normalized_specs, aes(x=Year, y=QualityIndex)) +
  geom_smooth(method="loess", se=TRUE, color="blue", alpha=0.2) +
  geom_point(aes(color=Model, size=QualityIndex)) +
  theme_minimal() +
  labs(title="iPhone Quality Index Progression",
       subtitle="Quality Index by Release Year with Trend Line",
       x="Release Year",
       y="Quality Index")
```

### Parameters:
- Plot Type: Scatter with trend line
- X-axis: Years (2007-2024)
- Y-axis: Quality Index (0-1)
- Trend Line: LOESS smoothing
- Confidence Interval: 95%

## D.2 Feature Contribution Stacked Area Chart
[Reference: Feature contributions visualization in R script]

### Specifications:
```R
stacked_area_plot <- ggplot(feature_contributions, 
  aes(x=Year, y=Value, fill=Feature)) +
  geom_area() +
  theme_minimal() +
  scale_fill_viridis_d()
```

### Parameters:
- Plot Type: Stacked area
- Color Scheme: Viridis
- Stack Order: Chronological
- Y-axis: Cumulative contribution

## D.3 Feature Correlation Heatmap
[Reference: Correlation heatmap in R script]

### Specifications:
```R
corrplot(correlation_matrix,
  method="color",
  type="upper",
  order="hclust",
  addCoef.col="black",
  tl.col="black",
  tl.srt=45)
```

### Parameters:
- Plot Type: Correlation matrix
- Color Scale: RdYlBu
- Clustering: Hierarchical
- Display: Upper triangle
- Text: Correlation coefficients

## D.4 Technical Notes

1. Color Schemes:
   - Quality progression: Blue scale
   - Feature contributions: Viridis palette
   - Correlations: RdYlBu diverging

2. Font Specifications:
   - Titles: 14pt, bold
   - Axes: 12pt, regular
   - Labels: 10pt, regular

3. Dimensions:
   - Standard plot size: 12" × 8"
   - Resolution: 300 dpi
   - Margin specifications: 1" all sides

4. Export Settings:
   - Format: PNG/PDF
   - Compression: lossless
   - Color space: sRGB