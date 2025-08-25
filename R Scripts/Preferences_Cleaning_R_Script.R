# Load required libraries
library(dplyr)
library(readr)
library(stringr)

# Function to clean preference ratings
clean_rating <- function(rating) {
  sapply(rating, function(x) {
    if(is.na(x) || x == "") return(NA)
    # Extract the first number from the string
    num <- str_extract(x, "\\d+")
    return(as.numeric(num))
  })
}

# Read the CSV file
input_file <- "C:/Users/satya/OneDrive/Desktop/Iphone Project/iPhone_Pref.csv"
pref_data <- read_csv(input_file)

# Clean and rename columns
cleaned_data <- pref_data %>%
  # Remove unnecessary columns
  select(-`Timestamp`, 
         -`Are there any other specifications or features that significantly influence your iPhone selection that weren't mentioned above?`) %>%
  # Rename columns
  rename(
    "Model" = `Which iPhone model are you currently using?`
  ) %>%
  # Convert all columns except 'Model' to numeric
  mutate(across(!Model, clean_rating)) %>%
  # Add Launch_Price_Clean with constant value of 4.5
  mutate(
    Launch_Price_Clean = 4.5,
    Year = NA  # Add Year column as before
  ) %>%
  # Select columns in the specified order
  select(
    Model,
    Year,
    Display_pixels_Clean,
    Processor_Clock_rate_Clean,
    RAM_Clean,
    Base_Storage_Clean,
    Main_Camera_Score,
    Front_Camera_Score,
    Battery_Clean,
    Biometrics,
    Water_Resistance_Clean,
    Weight_Clean,
    Launch_Price_Clean,
    Video_Playback_Clean
  )

# Write to a new file
output_file <- "C:/Users/satya/OneDrive/Desktop/Iphone Project/iphone_preferences_cleaned.csv"
write_csv(cleaned_data, output_file)

# Print success message
cat("Data has been cleaned and saved to:", output_file, "\n")

# Print the first few rows to verify
print(head(cleaned_data))