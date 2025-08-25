# Load required libraries
library(dplyr)
library(readr)
library(stringr)

# Function to clean display pixels
clean_display_pixels <- function(pixels) {
  sapply(pixels, function(x) {
    if(is.na(x) || x == "None") return(NA)
    # Extract numbers before 'x' and after it until 'pixels'
    nums <- str_extract_all(x, "\\d+")[[1]]
    if(length(nums) >= 2) {
      return(as.numeric(nums[1]) * as.numeric(nums[2]))
    }
    return(NA)
  })
}

# Function to clean processor clock rate
clean_clock_rate <- function(clock) {
  sapply(clock, function(x) {
    if(is.na(x) || x == "None") return(NA)
    # Extract the first number (including decimals)
    num <- str_extract(x, "\\d+\\.?\\d*")
    return(as.numeric(num))
  })
}

# Function to clean RAM/Storage
clean_memory <- function(mem) {
  sapply(mem, function(x) {
    if(is.na(x) || x == "None") return(NA)
    # Extract the number
    num <- str_extract(x, "\\d+")
    return(as.numeric(num))
  })
}

# Function to clean battery
clean_battery <- function(battery) {
  sapply(battery, function(x) {
    if(is.na(x) || x == "None") return(NA)
    # Extract number before mAh
    num <- str_extract(x, "\\d+")
    return(as.numeric(num))
  })
}

# Function to clean water resistance time
clean_water_resistance <- function(wr) {
  sapply(wr, function(x) {
    if(is.na(x) || x == "None") return(NA)
    # Extract time in format like "2m30s" and convert to seconds
    minutes <- as.numeric(str_extract(x, "\\d+(?=m)") %||% "0")
    seconds <- as.numeric(str_extract(x, "\\d+(?=s)") %||% "0")
    return(minutes * 60 + seconds)
  })
}

# Function to clean dimensions
clean_dimensions <- function(dim) {
  sapply(dim, function(x) {
    if(is.na(x) || x == "None") return(NA)
    # Extract all numbers (including decimals)
    nums <- str_extract_all(x, "\\d+\\.?\\d*")[[1]]
    if(length(nums) >= 3) {
      return(prod(as.numeric(nums[1:3])))
    }
    return(NA)
  })
}

# Function to clean weight
clean_weight <- function(weight) {
  sapply(weight, function(x) {
    if(is.na(x) || x == "None") return(NA)
    # Extract number
    num <- str_extract(x, "\\d+\\.?\\d*")
    return(as.numeric(num))
  })
}

# Function to clean launch price
clean_price <- function(price) {
  sapply(price, function(x) {
    if(is.na(x) || x == "None") return(NA)
    # Extract first number
    num <- str_extract(x, "\\d+")
    return(as.numeric(num))
  })
}

# Function to clean video playback
clean_video_playback <- function(video) {
  sapply(video, function(x) {
    if(is.na(x) || x == "None") return(NA)
    # Extract number before "hours" or "hour"
    num <- str_extract(x, "\\d+(?=\\s*(hour|hours))")
    return(as.numeric(num))
  })
}

# Read the CSV file
input_file <- "C:/Users/satya/OneDrive/Desktop/Iphone Project/Iphone_Specs_Data.csv"
iphone_data <- read_csv(input_file)

# Clean all columns
cleaned_data <- iphone_data %>%
  mutate(
    Display_pixels_Clean = clean_display_pixels(Display_pixels),
    Processor_Clock_rate_Clean = clean_clock_rate(Processor_Clock_rate),
    RAM_Clean = clean_memory(RAM),
    Base_Storage_Clean = clean_memory(Base_Storage),
    Battery_Clean = clean_battery(Battery),
    Water_Resistance_Clean = clean_water_resistance(`Water Resistance`),
    Dimensions_Clean = clean_dimensions(Dimensions),
    Weight_Clean = clean_weight(Weight),
    Launch_Price_Clean = clean_price(`Launch Price`),
    Video_Playback_Clean = clean_video_playback(`Video Playback`)
  )

# Write to a new file
output_file <- "C:/Users/satya/OneDrive/Desktop/Iphone Project/iphone_specs_cleaned.csv"
write_csv(cleaned_data, output_file)

# Print success message
cat("Data has been cleaned and saved to:", output_file, "\n")