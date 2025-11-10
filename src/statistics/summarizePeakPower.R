# Summarizing Power Across Experiences and ICs

# Load Libraries ----------------------------------------------------------
library(tidyverse)
library(ggplot2)

# Load Data ---------------------------------------------------------------
mj_peaks <- read_csv('../../results/specparam/finalModel/peaks.csv')

# MJ01
mj01_peaks <- mj_peaks %>%
  filter(id == 'mj01') %>%
  filter(component_number >= 1 & component_number <= 7) %>%
  mutate(
    experience_group = case_when(
      experience %in% c("pre_baseline") ~ "pre_baseline",
      experience %in% c("mj02Battle1", "mj02Battle2", "watchingCypher1", "watchingCypher2") ~ "watching_dance",
      experience %in% c("choreoSync1", "choreoSync2") ~ "choreographed_dance",
      experience %in% c("mj01Battle", "freestyleMirror", "mj01Cypher") ~ "improvised_dance",
      experience %in% c("end_baseline") ~ "end_baseline",
      TRUE ~ NA_character_  # Handle any unexpected values
    )
  )
# MJ02
mj02_peaks <- mj_peaks %>%
  filter(id == 'mj02') %>%
  filter(component_number >= 3 & component_number <= 4) %>%
  mutate(
    experience_group = case_when(
      experience %in% c("pre_baseline") ~ "pre_baseline",
      experience %in% c("watchingCypher1", "watchingCypher2", "mj01Cypher") ~ "watching_dance",
      experience %in% c("end_baseline") ~ "end_baseline",
      TRUE ~ NA_character_  # Handle any unexpected values
    )
  )

# Stack Dataframes for Analysis -------------------------------------------
combined_peaks <- bind_rows(mj01_peaks, mj02_peaks)

# Remove rows for Delta -----------------------------------------------------
combined_peaks <- combined_peaks[!is.na(combined_peaks$freq_band),]

# Convert Log Power to Decibels -------------------------------------------
combined_peaks <- combined_peaks %>%
  mutate(pw_db = pw*10)

# Changing Order of Categorical Variables ---------------------------------

combined_peaks <- combined_peaks %>%
  mutate(
    experience_group = factor(
      experience_group,
      levels = c(
        "pre_baseline",
        "watching_dance",
        "choreographed_dance",
        "improvised_dance",
        "end_baseline")),
    freq_band = factor(
      freq_band,
      levels = c(
        "theta","alpha","beta","gamma"
      )
    ))

# Summarizing SpecParam Outputs by Group ----------------------------------
# We will report these results before presenting the summary graphs below in
# our manuscript

summary_statistics <- combined_peaks %>%
  group_by(experience_group, freq_band) %>%
  summarise(
    n_rows = n(),
    n_unique_components = n_distinct(component_number),
    
    # Calculate median and IQR for pw_db, cf, and bw
    # These are more robust to outliers and small sample sizes
    across(
      .cols = c(pw_db, cf, bw),
      .fns = list(
        median = ~median(.x, na.rm = TRUE),
        iqr = ~IQR(.x, na.rm = TRUE)
      ),
      .names = "{.col}_{.fn}"
    ),
    
    # Drop the grouping structure after summarising
    .groups = 'drop'
  )


# Data Exports for Statistical Analysis  -----------------------------------------------
## Pre-Baseline
prebaseline <- combined_peaks %>%
  filter(experience_group == "pre_baseline")
write_csv(prebaseline,"../../results/specparam/finalModel/prebaseline_peaks.csv")

## Choreographed Dance
choreo <- combined_peaks %>%
  filter(experience_group == "choreographed_dance")
write_csv(choreo,"../../results/specparam/finalModel/choreo_peaks.csv")

## Watching Dance
watch <- combined_peaks %>%
  filter(experience_group == "watching_dance")
write_csv(watch,"../../results/specparam/finalModel/watch_peaks.csv")

## Improvised Dance
improv <- combined_peaks %>%
  filter(experience_group == "improvised_dance")
write_csv(improv, "../../results/specparam/finalModel/improv_peaks.csv")

## End Baseline
endbaseline <- combined_peaks %>%
  filter(experience_group == "end_baseline")
write_csv(endbaseline, "../../results/specparam/finalModel/endbaseline_peaks.csv")

# Print the resulting summary table
print(summary_statistics)
write_csv(summary_statistics,"../../results/specparam/finalModel/final_summary_stats.csv")
