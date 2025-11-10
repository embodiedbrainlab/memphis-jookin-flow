# PLOTTING JOOKIN DATA
# The script below was used to generate the boxplots for Figures 2, 3, and 4.

# Load Libraries and Data -------------------------------------------------
library(tidyverse)
library(ggplot2)
library(svglite)
jookin <- read_csv('../../data/behavior/02_jookinscores.csv')

# MAIA --------------------------------------------------------------------

## Make Long Form
maia <- jookin %>%
  select(id, maia_noticing:maia_trust) %>%
  pivot_longer(cols = starts_with("maia"),
               names_to = "maia_subscales",
               names_pattern = "maia_(.*)",
               values_to = "score")

## Comparison data from Mehling et al. (2012)
comparison_data <- data.frame(
  maia_subscales = c("attnreg", "bodylisten", "emotionaware",
                     "notdistracting", "noticing", "notworry",
                     "selfreg", "trust"),
  mean = c(3.79,3.5,4.16,3.2,3.94,3.27,3.86,4.13),
  sd = c(0.64,0.87,0.64,0.87,0.59,0.84,0.74,0.74)
)

## Plot Subscales Through Boxplots
bar_width <- 0.8

ggplot(maia, aes(x = maia_subscales, y = score, fill = maia_subscales)) +
  geom_boxplot() +
  
  # Add the transparent grey rectangle for the standard deviation
  geom_rect(
    data = comparison_data,
    aes(
      xmin = as.numeric(factor(maia_subscales)) - bar_width / 2, 
      xmax = as.numeric(factor(maia_subscales)) + bar_width / 2, 
      ymin = mean - sd, 
      ymax = mean + sd
    ),
    fill = "grey",
    alpha = 0.5, # Controls transparency
    inherit.aes = FALSE # Prevents this layer from using the main aesthetics
  ) +
  
  # Add the dotted black lines for the standard deviation bounds using geom_segment
  geom_segment(
    data = comparison_data,
    aes(
      x = as.numeric(factor(maia_subscales)) - bar_width / 2, 
      xend = as.numeric(factor(maia_subscales)) + bar_width / 2,
      y = mean + sd,
      yend = mean + sd
    ),
    linetype = "dotted",
    color = "black",
    inherit.aes = FALSE
  ) +
  geom_segment(
    data = comparison_data,
    aes(
      x = as.numeric(factor(maia_subscales)) - bar_width / 2, 
      xend = as.numeric(factor(maia_subscales)) + bar_width / 2,
      y = mean - sd,
      yend = mean - sd
    ),
    linetype = "dotted",
    color = "black",
    inherit.aes = FALSE
  ) +
  
  # Add the blue line for the mean using geom_segment
  geom_segment(
    data = comparison_data,
    aes(
      x = as.numeric(factor(maia_subscales)) - bar_width / 2, 
      xend = as.numeric(factor(maia_subscales)) + bar_width / 2,
      y = mean,
      yend = mean
    ),
    color = "blue",
    linewidth = 0.7, # Making the line slightly thicker
    inherit.aes = FALSE
  ) +
  
  theme_minimal() +
  theme(legend.position = "none")
ggsave('../../figures/behavior/maia.svg')

# Flow Scales -------------------------------------------------------------

## Make Long Form
flow <- jookin %>%
  select(id, s_dfs:c_fss) %>% 
  pivot_longer(!id,
               names_to = "flow_scale",
               values_to = "score") %>%
  mutate(flow_scale = factor(flow_scale, levels = c("c_dfs","s_dfs",
                                                    "c_fss","s_fss")))

## Add Comparative Values from Flow Scale
external_stats <- data.frame(
  flow_scale = factor(c("c_dfs","s_dfs","c_fss","s_fss"),
                      levels = levels(flow$flow_scale)), # Ensures same factor levels & order
  external_mean = c(4.41, 3.82, 3.37, 3.77),      # Page 47 from manual, physical activity
  external_sd = c(0.59, 0.49, 0.74, 0.56)           # Standard Deviations
)

# Calculate lower and upper bounds for the SD region
external_stats$sd_lower <- external_stats$external_mean - external_stats$external_sd
external_stats$sd_upper <- external_stats$external_mean + external_stats$external_sd


## Plot Subscales through boxplots

# Define a width for the external annotation elements, e.g., 80% of the boxplot width
rect_width <- 0.4

final_flow_plot <- ggplot(flow, aes(x = flow_scale, y = score)) +
  # Original boxplot
  geom_boxplot(aes(fill = flow_scale), alpha = 0.7, width = 0.7) + # Added fill and reduced width slightly
  
  # Add the shaded rectangle for the external SD
  geom_rect(data = external_stats,
            aes(xmin = as.numeric(flow_scale) - rect_width, # Left edge of rectangle
                xmax = as.numeric(flow_scale) + rect_width, # Right edge of rectangle
                ymin = sd_lower,                           # Bottom edge of rectangle
                ymax = sd_upper,                           # Top edge of rectangle
                fill = "External Study SD"),               # For legend: separate fill
            alpha = 0.3,                                   # Transparency
            inherit.aes = FALSE) +                         # Crucial: Do not inherit aes from global ggplot
  
  # Add the horizontal line for the external mean
  geom_segment(data = external_stats,
               aes(x = as.numeric(flow_scale) - rect_width,    # Start x of line
                   xend = as.numeric(flow_scale) + rect_width, # End x of line
                   y = external_mean,                          # y position of line
                   yend = external_mean,                       # y position of line (makes it horizontal)
                   color = "External Study Mean"),             # For legend: separate color
               linewidth = 1.0,                                # Thickness of the mean line
               inherit.aes = FALSE) +
  
  # Add the lines for the external SD bounds
  geom_segment(data = external_stats,
               aes(x = as.numeric(flow_scale) - rect_width,
                   xend = as.numeric(flow_scale) + rect_width,
                   y = sd_lower,
                   yend = sd_lower,
                   color = "External Study SD Bounds"),        # For legend
               linetype = "dashed", linewidth = 0.6, inherit.aes = FALSE) +
  geom_segment(data = external_stats,
               aes(x = as.numeric(flow_scale) - rect_width,
                   xend = as.numeric(flow_scale) + rect_width,
                   y = sd_upper,
                   yend = sd_upper,
                   color = "External Study SD Bounds"),        # For legend
               linetype = "dashed", linewidth = 0.6, show.legend = FALSE, inherit.aes = FALSE) + # Hide duplicate legend entry
  
  
  # --- 4. Customize Scales and Labels ---
  scale_fill_manual(name = "Legend",
                    values = c("c_dfs" = "#5F9EA0",
                               "s_dfs" = "#AFE1AF",
                               "c_fss" = "#CC5500",
                               "s_fss" = "#E97451",
                               "External Study SD" = "grey50"),# Fill for SD rectangle
                    guide = guide_legend()) + # Adjust alpha in legend
  
  scale_color_manual(name = NULL, # No title for this part of legend, or integrate with fill
                     values = c("External Study Mean" = "blue",
                                "External Study SD Bounds" = "black")) +
  
  labs(title = "Scores by Flow Scale with External Study Comparison",
       x = "Flow Scale Category",
       y = "Score") +
  theme_minimal() +
  theme(legend.position = "top")

print(final_flow_plot)

# Save enhanced plot
ggsave('../../figures/behavior/flow_comparisons.svg', plot = final_flow_plot)

# Multidimensional Impacts of Movement ------------------------------------
# data in long format and refactor
mims <- jookin %>%
  select(id, mim_body:mim_intuition) %>%
  pivot_longer(!id,
               names_to = "mim_subscale",
               names_pattern = "mim_(.*)",
               values_to = "score")

mims$mim_subscale <- factor(mims$mim_subscale, levels = c("body", "energy", "mind", "intuition", "contentment"))
subscale_levels <- c("body", "energy", "mind", "intuition", "contentment")
# Input Data from Comparison Groups
# This summary data was retrieved from Lynn & Basso (2023):
# https://www.frontiersin.org/journals/psychology/articles/10.3389/fpsyg.2023.1078996/full

group_levels <- c("Yoga", "Running", "Weightlifting")

# --- Yoga Practitioners ---
# Means: (body, energy, mind, intuition, contentment)
yoga_means <- c(38.42, 36.24, 36.32, 35.84, 36.32)
# SEMs: (body, energy, mind, intuition, contentment)
yoga_sems  <- c(0.437, 0.514, 0.520, 0.510, 0.507)

# --- Runners ---
# Means: (body, energy, mind, intuition, contentment)
runners_means <- c(34.63, 33.37, 33.07, 32.30, 33.81)
# SEMs: (body, energy, mind, intuition, contentment)
runners_sems  <- c(0.475, 0.514, 0.493, 0.479, 0.590)

# --- Weightlifters ---
# Means: (body, energy, mind, intuition, contentment)
weightlifters_means <- c(38, 35.50, 35.13, 35.47, 35.29)
# SEMs: (body, energy, mind, intuition, contentment)
weightlifters_sems  <- c(0.505, 0.629, 0.612, 0.557, 0.632)

# Consolidate into a data frame
# This structure assumes your means/SEMs vectors above are ordered corresponding to 'subscale_levels'
comparison_data <- data.frame(
  mim_subscale = factor(rep(subscale_levels, times = length(group_levels)), levels = subscale_levels),
  group = factor(rep(group_levels, each = length(subscale_levels)), levels = group_levels)
)

# Assign means and SEMs based on the order
means_vector <- c(yoga_means, runners_means, weightlifters_means)
sems_vector  <- c(yoga_sems, runners_sems, weightlifters_sems)

comparison_data$mean_score <- means_vector
comparison_data$sem <- sems_vector

# Calculate ymin and ymax for the rectangles (SEM bands)
comparison_data$ymin_rect <- comparison_data$mean_score - comparison_data$sem
comparison_data$ymax_rect <- comparison_data$mean_score + comparison_data$sem

# --- STEP 3: Define Colors and Widths for Plotting ---
# Colors for the comparison groups
group_colors <- c("Yoga" = "#1b9e77", "Running" = "#d95f02", "Weightlifting" = "#7570b3")

# Width for the dodged elements (tiles and error bars for comparison groups)
dodge_width <- 0.75 # How much to spread out the group elements
element_width <- 0.23 # Width of individual tiles/error bars (adjust so they don't overlap too much)
# Max useful is dodge_width / number_of_groups, e.g., 0.75/3 = 0.25

# --- STEP 4: Create the Plot ---
final_mim_plot <- ggplot(mims, aes(x = mim_subscale, y = score)) +
  
  # Your main boxplot (make it slightly transparent or give a neutral fill if desired)
  geom_boxplot(fill = "grey85", alpha = 0.7, width = 0.6) + # Added width
  
  # Add transparent rectangles for SEM for comparison groups
  # Using geom_tile: y is mean, height is 2*SEM
  geom_tile(data = comparison_data,
            aes(x = mim_subscale, 
                y = mean_score, # Center of the tile is the mean
                height = 2 * sem, # Total height of the tile is mean + SEM to mean - SEM
                width = element_width, 
                fill = group),
            alpha = 0.3, # Transparency for the SEM rectangles
            position = position_dodge(width = dodge_width)) +
  
  # Add lines for the mean for comparison groups
  # geom_errorbar is used to draw a horizontal line by setting ymin=ymax=mean
  geom_errorbar(data = comparison_data,
                aes(x = mim_subscale, 
                    y = mean_score, 
                    ymin = mean_score, 
                    ymax = mean_score,
                    color = group),
                width = element_width, # Width of the horizontal line segment
                linewidth = 0.8,      # Thickness of the mean line
                position = position_dodge(width = dodge_width)) +
  
  # Manual color scales for fill (rectangles) and color (lines)
  scale_fill_manual(name = "Comparison Groups", values = group_colors) +
  scale_color_manual(name = "Comparison Groups", values = group_colors) +
  
  # Add labels and title
  labs(title = "Multidimensional Impacts of Movement Scale Scores",
       subtitle = "Comparison with Yoga, Runner, and Weightlifter Means (+/- SEM)",
       x = "MIMS Subscale",
       y = "Score") + 
  
  # Use Minimalistic Theme
  theme_minimal()

print(final_mim_plot)
ggsave('../../figures/behavior/MIM_comparisons.svg', plot = final_mim_plot)