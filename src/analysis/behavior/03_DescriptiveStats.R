# DESCRIPTIVE STATISTICS FOR MEMPHIS JOOKIN
# Gathering summary statistics from behavioral variables and correlating values
# from MIMS and MAIA with Short Dispositional Flow to create Table 4.

# Load Libraries and Data -------------------------------------------------
library(tidyverse)
library(broom)
library(plotrix)
jookin <- read_csv('../../data/behavior/02_jookinscores.csv')

# Flow Summary ------------------------------------------------------------

flow <- jookin %>%
  summarize(
    cdfs_median = median(c_dfs),
    cdfs_IQR = IQR(c_dfs),
    sdfs_median = median(s_dfs),
    sdfs_IQR = IQR(s_dfs),
    cfss_median = median(c_fss),
    cfss_IQR = IQR(c_fss),
    sfss_median = median(s_fss),
    sfss_IQR = IQR(s_fss)
  )

## Mean and SD for Manuscript Stats
flow_MeanSD <- jookin %>%
  summarize(
    cdfs_mean = mean(c_dfs),
    cdfs_sd = sd(c_dfs),
    sdfs_mean = mean(s_dfs),
    sdfs_sd = sd(s_dfs),
    cfss_mean = mean(c_fss),
    cfss_sd = sd(c_fss),
    sfss_mean = mean(s_fss),
    sfss_sd = sd(s_fss)
  )
# MAIA Summary ------------------------------------------------------------

maia <- jookin %>%
  summarise(across(maia_noticing:maia_trust, 
                   list(median = ~median(.x, na.rm = TRUE), 
                        iqr = ~IQR(.x, na.rm = TRUE)),
                   .names = "{.col}_{.fn}"))

## Mean and SD for Manuscript Stats
maia_MeanSD <- jookin %>%
  summarise(across(maia_noticing:maia_trust, 
                   list(mean = ~mean(.x, na.rm = TRUE), 
                        sd = ~sd(.x, na.rm = TRUE)),
                   .names = "{.col}_{.fn}"))

# MIM Summary -------------------------------------------------------------

mim <- jookin %>%
  summarise(across(mim_body:mim_intuition, 
                   list(median = ~median(.x, na.rm = TRUE), 
                        iqr = ~IQR(.x, na.rm = TRUE)),
                   .names = "{.col}_{.fn}"))

## Mean,SD,SEM for Manuscript Stats


mim_MeanSD <- jookin %>%
  summarise(across(mim_body:mim_intuition, 
                   list(mean = ~mean(.x, na.rm = TRUE), 
                        sd = ~sd(.x, na.rm = TRUE),
                        sem = ~std.error(.x, na.rm = TRUE)),
                   .names = "{.col}_{.fn}"))


# Association between S-DFS, MAIA, and MIMS -------------------------------

# subset data needed for correlations
correlationsData <- jookin %>%
  select(s_dfs,maia_noticing:maia_trust,mim_body:mim_intuition) %>%
  select(-maia_trust) # will be NA because everyone reported the same score

# Create the summary table using the magrittr pipe
summary_correlations <- correlationsData %>%
  pivot_longer(
    cols = -s_dfs,
    names_to = "variable",
    values_to = "value") %>%
  group_by(variable) %>%
  summarize(tidy(cor.test(s_dfs, value, method = "spearman")),
    .groups = 'drop') %>%
  mutate(adjusted_p_value = p.adjust(p.value, method = "holm")) %>%
  select(
    Variable = variable,
    S_Statistic = statistic,
    Rho = estimate,
    P_Value = p.value,
    Adjusted_P_Value = adjusted_p_value
  )

write_csv(summary_correlations,"../../results/Table4_summary_correlations.csv")
