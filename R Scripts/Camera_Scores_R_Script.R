# Load required libraries
library(dplyr)
library(readr)
library(stringr)

# Function to extract numeric value from MP string
clean_mp <- function(mp_str) {
  sapply(mp_str, function(x) {
    if (is.na(x) || x == "None") {
      return(NA)
    } else {
      # Extract just the number before "MP"
      num <- as.numeric(str_extract(x, "\\d+(?=\\s*MP)"))
      return(num)
    }
  })
}

# Function to extract numeric value from focal length
clean_focal <- function(focal_str) {
  sapply(focal_str, function(x) {
    if (is.na(x) || x == "None") {
      return(NA)
    } else {
      # Extract just the number after "f/"
      num <- as.numeric(str_extract(x, "(?<=f/)\\d+\\.\\d+"))
      return(num)
    }
  })
}

# Function to calculate composite score
calculate_score <- function(mp, focal) {
  mapply(function(m, f) {
    if (is.na(m) || is.na(f) || f == 0) return(NA)
    return(m / f)
  }, mp, focal)
}

# Read the input CSV file
input_file <- "C:/Users/satya/OneDrive/Desktop/Iphone Project/camera_specs.csv"
camera_data <- read_csv(input_file)

# Clean and calculate scores
camera_data <- camera_data %>%
  mutate(
    # Clean MP values
    Main_Camera_MP_Clean = clean_mp(Main_Camera_MP),
    Front_Camera_MP_Clean = clean_mp(Front_Camera),
    
    # Clean focal values
    Main_Camera_Focal_Clean = clean_focal(Main_Camera_Focal),
    Front_Camera_Focal_Clean = clean_focal(Front_Camera_Focal),
    
    # Calculate scores
    Main_Camera_Score = calculate_score(Main_Camera_MP_Clean, Main_Camera_Focal_Clean),
    Front_Camera_Score = calculate_score(Front_Camera_MP_Clean, Front_Camera_Focal_Clean)
  )

# Write to a new file
output_file <- "C:/Users/satya/OneDrive/Desktop/Iphone Project/camera_scores_new.csv"
write_csv(camera_data, output_file)

# Print success message
cat("Camera scores have been calculated and saved to:", output_file, "\n")