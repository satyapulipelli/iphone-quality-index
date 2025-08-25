# 1. Setup and Data Loading
library(dplyr)
library(ggplot2)
library(tidyr)
library(reshape2)
library(fmsb)
library(corrplot)
library(scales)
library(viridis)
library(readr)

# Load the calculated quality index data
normalized_specs <- read_csv("C:/Users/satya/OneDrive/Desktop/Iphone Project/Clean Data/iphone_quality_index.csv")
feature_cols <- colnames(normalized_specs)[which(colnames(normalized_specs) == "Display_pixels_Clean"):
                                             which(colnames(normalized_specs) == "Video_Playback_Clean")]

# A. Line Plot: Quality Index vs Year
quality_line_plot <- ggplot(normalized_specs, aes(x=Year, y=QualityIndex)) +
  geom_line() +
  geom_point(aes(color=Model)) +
  geom_text(aes(label=Model), hjust=-0.1, vjust=-0.5, size=3) +
  theme_minimal() +
  labs(title="iPhone Quality Index Progress Over Time",
       x="Year", y="Quality Index") +
  theme(legend.position="none",
        plot.title = element_text(hjust=0.5))
print(quality_line_plot)

# B. Stacked Area Chart: Feature Contributions
feature_contributions <- normalized_specs %>%
  select(Year, all_of(feature_cols)) %>%
  gather(key="Feature", value="Value", -Year)

stacked_area_plot <- ggplot(feature_contributions, aes(x=Year, y=Value, fill=Feature)) +
  geom_area() +
  theme_minimal() +
  labs(title="Feature Contributions to Quality Index",
       x="Year", y="Contribution") +
  scale_fill_viridis_d()
print(stacked_area_plot)

# C. Radar Chart for iPhone 10-16
radar_data <- normalized_specs %>%
  filter(grepl("^(iPhone 1[0-6]|iPhone X)", Model)) %>%
  select(Model, all_of(feature_cols))

# Add max/min rows required for radar chart
radar_data <- rbind(
  rep(1, ncol(radar_data)), # Max
  rep(0, ncol(radar_data)), # Min
  radar_data
)


# C. Improved Radar Chart for iPhone 10-16
# Filter and prepare data
radar_data <- normalized_specs %>%
  filter(grepl("^(iPhone 1[0-6]|iPhone X)", Model)) %>%
  select(Model, all_of(feature_cols))

# Add max/min rows required for radar chart
radar_data <- rbind(
  rep(1, ncol(radar_data)), # Max
  rep(0, ncol(radar_data)), # Min
  radar_data
)

# Create custom colors for better visibility
custom_colors <- brewer.pal(n=nrow(radar_data)-2, name="Set1")

# Create better labels for radar chart
radar_labels <- gsub("_Clean", "", colnames(radar_data)[-1])
radar_labels <- gsub("_", " ", radar_labels)
radar_labels <- tools::toTitleCase(radar_labels)

# Create radar chart in new window
dev.new(width=12, height=10)
par(mar=c(1, 1, 2, 1))
radarchart(
  radar_data[,-1],
  title="Feature Comparison Across iPhone Generations",
  pcol=custom_colors,
  pfcol=scales::alpha(custom_colors, 0.3),
  plwd=2,
  plty=1,
  cglcol="grey",
  cglty=1,
  axislabcol="darkgrey",
  caxislabels=seq(0, 1, 0.25),
  cglwd=0.8,
  vlcex=0.8,
  axistype=4,
  vlabels=radar_labels,
  seg=5
)

# Add a legend
legend(
  "topright",
  legend=radar_data$Model[3:nrow(radar_data)],
  col=custom_colors,
  lwd=2,
  lty=1,
  cex=0.7,
  bty="n"
)

# D. Year-over-Year Improvement
yoy_improvement <- normalized_specs %>%
  group_by(Year) %>%
  summarise(avg_quality = mean(QualityIndex)) %>%
  mutate(improvement = (avg_quality - lag(avg_quality))/lag(avg_quality) * 100)

yoy_plot <- ggplot(yoy_improvement, aes(x=Year, y=improvement)) +
  geom_bar(stat="identity") +
  theme_minimal() +
  labs(title="Year-over-Year Quality Improvement Rate",
       x="Year", y="Improvement (%)") +
  theme(plot.title = element_text(hjust=0.5))
print(yoy_plot)

# E. Improved Correlation Heatmap
dev.new(width=12, height=10)
correlation_matrix <- cor(normalized_specs[feature_cols], use="complete.obs")

# Create better labels
better_labels <- gsub("_Clean", "", feature_cols)
better_labels <- gsub("_", " ", better_labels)
better_labels <- tools::toTitleCase(better_labels)

corrplot(correlation_matrix,
         method="color",
         type="upper",
         order="hclust",
         addCoef.col="black",
         tl.col="black",
         tl.srt=45,
         tl.cex=0.8,
         number.cex=0.7,
         col=brewer.pal(n=8, name="RdYlBu"),
         title="Feature Correlation Heatmap",
         mar=c(0,0,2,0),
         tl.labels=better_labels,
         diag=FALSE)

# F. Price vs Quality Scatter Plot
price_quality_plot <- ggplot(normalized_specs, 
                             aes(x=Launch_Price_Clean, y=QualityIndex, label=Model)) +
  geom_point() +
  geom_text(hjust=-0.1, vjust=-0.1, size=3) +
  geom_smooth(method="lm", se=FALSE, color="blue") +
  theme_minimal() +
  labs(title="Price vs Quality Index",
       x="Launch Price", y="Quality Index") +
  theme(plot.title = element_text(hjust=0.5))
print(price_quality_plot)

# Add to the visualizations file (quality_index_plots.R) after the existing plots:

# G. Quality Index vs Year (Alternative Visualization)
quality_trend_plot <- ggplot(normalized_specs, aes(x=Year, y=QualityIndex)) +
  # Add trend line
  geom_smooth(method="loess", se=TRUE, color="blue", alpha=0.2) +
  # Add points
  geom_point(aes(color=Model, size=QualityIndex)) +
  # Add model labels
  geom_text(aes(label=Model), 
            check_overlap=TRUE, 
            vjust=1.5, 
            size=3) +
  # Customize theme
  theme_minimal() +
  # Add labels
  labs(title="iPhone Quality Index Progression",
       subtitle="Quality Index by Release Year with Trend Line",
       x="Release Year",
       y="Quality Index",
       color="iPhone Model") +
  # Customize theme elements
  theme(
    legend.position="none",
    plot.title = element_text(hjust=0.5, face="bold", size=14),
    plot.subtitle = element_text(hjust=0.5, size=12),
    axis.title = element_text(face="bold")
  ) +
  # Add grid lines
  scale_x_continuous(breaks=seq(min(normalized_specs$Year), 
                              max(normalized_specs$Year), 
                              by=1)) +
  # Rotate x-axis labels
  theme(axis.text.x = element_text(angle=45, hjust=1))

print(quality_trend_plot)