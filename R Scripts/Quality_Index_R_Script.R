# 1. Setup and Data Loading
library(dplyr)
library(readr)
library(tidyr)

# 2. Load and prepare data
input_specs <- "C:/Users/satya/OneDrive/Desktop/Iphone Project/Clean Data/iphone_specs_cleaned.csv"
input_prefs <- "C:/Users/satya/OneDrive/Desktop/Iphone Project/Clean Data/iphone_preferences_cleaned.csv"

specs_data <- read_csv(input_specs)
prefs_data <- read_csv(input_prefs)

# 3. Handle missing values
specs_data <- specs_data %>%
  mutate(
    # Replace NA with 0 for features that didn't exist
    Biometrics = replace_na(Biometrics, 0),
    Water_Resistance_Clean = replace_na(Water_Resistance_Clean, 0),
    
    # For existing features, use minimum value of that era
    across(c(Display_pixels_Clean, Processor_Clock_rate_Clean, RAM_Clean,
             Base_Storage_Clean, Main_Camera_Score, Front_Camera_Score,
             Battery_Clean, Weight_Clean, Launch_Price_Clean, 
             Video_Playback_Clean),
           ~if_else(is.na(.), min(., na.rm = TRUE), .))
  )

# 4. Calculate and store feature weights from preferences
feature_weights <- prefs_data %>%
  select(-Model, -Year) %>%
  summarise(across(everything(), \(x) mean(x, na.rm = TRUE))) %>%
  unlist()

# Calculate normalized weights
total_weight <- sum(feature_weights)
normalized_weights <- feature_weights / total_weight

# Create weights dataframe
weights_df <- data.frame(
  Feature = names(normalized_weights),
  Raw_Weight = feature_weights,
  Normalized_Weight = normalized_weights
) %>%
  arrange(desc(Normalized_Weight))

# 5. Normalize specifications
normalize_feature <- function(x) {
  (x - min(x, na.rm = TRUE)) / (max(x, na.rm = TRUE) - min(x, na.rm = TRUE))
}

# Store original and normalized values
normalized_specs <- specs_data %>%
  mutate(
    across(c(Display_pixels_Clean:Video_Playback_Clean), 
           list(Normalized = normalize_feature), 
           .names = "{col}_Normalized")
  )

# 6. Calculate weighted scores for each feature
feature_cols <- names(normalized_weights)
for(col in feature_cols) {
  norm_col <- paste0(col, "_Normalized")
  weight_col <- paste0(col, "_Weighted")
  normalized_specs[[weight_col]] <- normalized_specs[[norm_col]] * normalized_weights[col]
}

# 7. Calculate Quality Index and other metrics
normalized_specs <- normalized_specs %>%
  mutate(
    QualityIndex = rowSums(across(ends_with("_Weighted"))),
    QualityIndex_Percentile = percent_rank(QualityIndex),
    Year_Normalized = normalize_feature(Year),
    Quality_Year_Ratio = QualityIndex / Year_Normalized,
    Price_Quality_Ratio = Launch_Price_Clean / (QualityIndex * 100)
  )

# 8. Create summary statistics by year
yearly_summary <- normalized_specs %>%
  group_by(Year) %>%
  summarise(
    Avg_Quality = mean(QualityIndex),
    Max_Quality = max(QualityIndex),
    Min_Quality = min(QualityIndex),
    Quality_StdDev = sd(QualityIndex),
    Num_Models = n(),
    Avg_Price = mean(Launch_Price_Clean),
    Avg_Price_Quality_Ratio = mean(Price_Quality_Ratio)
  )

# 9. Feature importance analysis
feature_importance <- data.frame(
  Feature = feature_cols,
  Weight = normalized_weights,
  Avg_Value = colMeans(normalized_specs[, paste0(feature_cols, "_Normalized")], na.rm = TRUE),
  Std_Dev = apply(normalized_specs[, paste0(feature_cols, "_Normalized")], 2, sd, na.rm = TRUE)
) %>%
  arrange(desc(Weight))

# Save all results
write_csv(normalized_specs, "C:/Users/satya/OneDrive/Desktop/Iphone Project/Clean Data/iphone_quality_index_detailed.csv")
write_csv(weights_df, "C:/Users/satya/OneDrive/Desktop/Iphone Project/Clean Data/feature_weights.csv")
write_csv(yearly_summary, "C:/Users/satya/OneDrive/Desktop/Iphone Project/Clean Data/yearly_summary.csv")
write_csv(feature_importance, "C:/Users/satya/OneDrive/Desktop/Iphone Project/Clean Data/feature_importance.csv")