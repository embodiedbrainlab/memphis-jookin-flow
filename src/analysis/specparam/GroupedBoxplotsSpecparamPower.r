# ==============================================================================
# EEG Independent Component Analysis - Spectral Peak Power Visualization
# ==============================================================================
#
# Purpose:
# This script analyzes and visualizes spectral peak power data from EEG 
# Independent Component Analysis (ICA) for participant MJ01. It generates 
# summary plots showing mean power (in dB) across different frequency bands 
# and experience conditions for components 1-7.
#
# Input:
# - peaks.csv: Contains ICA spectral parameterization results with frequency 
#   band peaks for each component
#
# Output:
# - 7 SVG files (component1.svg through component7.svg) showing bar plots of
#   mean power by experience group and frequency band for each component
#
# Main Processing Steps:
# 1. Import and preprocess data (capitalize frequency band names)
# 2. Filter data for participant MJ01 and components 1-7
# 3. Categorize experimental conditions into experience groups:
#    - Pre-Baseline
#    - Watching Dance (observing others)
#    - Choreographed Dance (synchronized movement)
#    - Improvised Dance (freestyle movement)
#    - Post-Baseline
# 4. Remove Delta band data and convert power to decibels (dB)
# 5. Generate grouped bar plots with error bars for each component showing:
#    - Mean power by experience group and frequency band (Theta, Alpha, Beta, Gamma)
#    - Standard error bars
#    - Sample size (n) and SE labels on each bar
#    - Matplotlib tab20 color scheme for frequency bands
#
# Visualization Features:
# - Dodged bar charts with SE error bars
# - 30° angled x-axis labels for readability
# - Horizontal legend at bottom
# - Customized text sizes for publication quality
# - Minimal theme with clean aesthetics
#
# Author: Noor Tasnim
# Date: October 6, 2025
# ==============================================================================


# Import Libraries and Data -----------------------------------------------
library(tidyverse)
peaks <- read_csv("../../../results/specparam/finalModel/peaks.csv")

# Capitalize first letter of frequency bands ------------------------------
peaks$freq_band <- str_to_title(peaks$freq_band)

# Extract MJ01's Data and Transform ---------------------------------------
mj01 <- peaks %>%
  filter(id == 'mj01') %>%
  filter(component_number >= 1 & component_number <= 7) %>%
  mutate(
    experience_group = case_when(
      experience %in% c("pre_baseline") ~ "Pre-Baseline",
      experience %in% c("mj02Battle1", "mj02Battle2", "watchingCypher1", "watchingCypher2") ~ "Watching Dance",
      experience %in% c("choreoSync1", "choreoSync2") ~ "Choreographed Dance",
      experience %in% c("mj01Battle", "freestyleMirror", "mj01Cypher") ~ "Improvised Dance",
      experience %in% c("end_baseline") ~ "Post-Baseline",
      TRUE ~ NA_character_  # Handle any unexpected values
    )
  )

# Remove Delta and Calculate Power in Db ----------------------------------
# Peaks.csv file had delta bands marked as "NA"
mj01_noDelta <- mj01[!is.na(mj01$freq_band),]
# convert log power to db
mj01_final <- mj01_noDelta %>%
  mutate(pw_db = pw*10)

# Changing Order of Categorical Variables for Plotting ---------------------------------

mj01_final <- mj01_final %>%
  mutate(
    experience_group = factor(
      experience_group,
      levels = c(
        "Pre-Baseline",
        "Watching Dance",
        "Choreographed Dance",
        "Improvised Dance",
        "Post-Baseline")),
    freq_band = factor(
      freq_band,
      levels = c(
        "Theta","Alpha","Beta","Gamma"
      )
    ))

# Loop through Components for Plotting ------------------------------------------------

for (i in 1:7) {
  # Plot with labels
  summary_data <- mj01_final %>%
    filter(component_number == i) %>%
    group_by(experience_group, freq_band) %>%
    summarise(
      mean_pw = mean(pw_db, na.rm = TRUE),
      se_pw = sd(pw_db, na.rm = TRUE) / sqrt(n()),
      n = n(),
      .groups = "drop"
    ) %>%
    mutate(
      label = if_else(n > 1, 
                      paste0("n=", n, "\nSE=", round(se_pw, 2)), 
                      paste0("n=", n)),
      # Set SE to 0 for groups with n=1 to avoid NA issues
      se_pw = if_else(n > 1, se_pw, 0)
    )
  
  # Plot with labels
  p <- summary_data %>%
    ggplot(aes(x = experience_group, y = mean_pw, fill = freq_band)) + 
    geom_bar(position = position_dodge(width = 0.8), stat = "identity") +
    geom_errorbar(
      aes(ymin = mean_pw - se_pw, ymax = mean_pw + se_pw),
      position = position_dodge(width = 0.8), 
      width = 0.25
    ) +
    geom_text(
      aes(label = label, y = mean_pw + se_pw),
      position = position_dodge(width = 0.8),
      vjust = -0.5,
      size = 16/.pt
    ) +
    ylim(0,20) +
    labs(
      title = "Average Power of Identified Peaks",
      y = "Mean Power (dB)",
      x = NULL,
      fill = NULL,
    ) +
    scale_fill_manual(values = c("#1f77b4", "#ff7f0e", "#2ca02c", "#d62728")) +
    theme_minimal() +
    theme(
      axis.title = element_text(size = 36, face = "bold"),
      axis.text.x = element_text(size = 20, color = "black", angle = 30, hjust = 1),  # Rotated
      axis.text.y = element_text(size = 20, color = "black"),
      legend.text = element_text(size = 25),
      plot.title = element_text(size = 36, face = "bold", hjust = 0.5),
      legend.position = "bottom",
      legend.direction = "horizontal",
      panel.grid.minor = element_blank()
    )
  
  # Save Plot as SVG
  ggsave(filename = paste0("../../../figures/specparam/mj01_components_peaks_summary/component",i,".svg"),
         plot = p,
         width = 11,
         height = 9)
}