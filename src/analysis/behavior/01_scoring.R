# Scoring Memphis Jooking QuestionPro Export
# The data columns for the export from QuestionPro had already been fixed. 
# This script totals the scores for each subscale.

# Import Libraries and Data -----------------------------------------------
library(tidyverse)
jookin <- read_csv("../../data/behavior/01_behaviorQuestionProExportCleaned.csv")

# Multidimensional Assessment of Interoceptive Awareness ------------------
maia <- jookin %>%
  select(id,maia_1:maia_32)

## Replace Never (0) and Always (5) Values
maia[maia == "Never (0)"] <- "0"
maia[maia == "Always (5)"] <- "5"

# Change data columns to numeric
maia <- maia %>% mutate(across(where(~ all(.x %in% as.character(0:5))), as.numeric))

## Scoring MAIA
maia_scores <- maia %>%
  mutate(maia_noticing = (maia_1 + maia_2 + maia_3 + maia_4)/4,
         maia_notdistracting = ((5-maia_5) + (5-maia_6) + (5-maia_7))/3,
         maia_notworry = ((5-maia_8) + (5-maia_9) + maia_10)/3,
         maia_attnreg = (maia_11 + maia_12 + maia_13 + maia_14 + maia_15 + maia_16 + maia_17)/7,
         maia_emotionaware = (maia_18 + maia_19 + maia_20 + maia_21 + maia_22)/5,
         maia_selfreg = (maia_23 + maia_24 + maia_25 + maia_26)/4,
         maia_bodylisten = (maia_27 + maia_28 + maia_29)/3,
         maia_trust = (maia_30 + maia_31 + maia_32)/3) %>%
  select(id,maia_noticing:maia_trust) #just keep calculated scores


# Flow Scales -------------------------------------------------------------

flow <- jookin %>%
  select(id,s_dfs_1:c_dfs_10,s_fss_1:c_fss_10)

## Dispositional Scale
flow[flow == "Never"] <- "1"
flow[flow == "Rarely"] <- "2"
flow[flow == "Sometimes"] <- "3"
flow <- flow %>% mutate(across(everything(), ~ ifelse(str_trim(.x) == "Frequently", 4, .x))) # original value was "Frequency "
flow[flow == "Always"] <- "5"

## Flow Scale
flow[flow == "Strongly Disagree"] <- "1"
flow[flow == "Disagree"] <- "2"
flow[flow == "Neither agree or disagree"] <- "3"
flow[flow == "Agree"] <- "4"
flow[flow == "Strongly Agree"] <- "5"

## Turn Character Values intro Numeric 
flow <- flow %>% mutate(across(where(~ all(.x %in% as.character(1:5))), as.numeric))

## Scoring all Flow Scales
flow_scores <- flow %>%
  mutate(s_dfs = (s_dfs_1 + s_dfs_2 + s_dfs_3 + s_dfs_4 + s_dfs_5 + s_dfs_6 + s_dfs_7 + s_dfs_8 + s_dfs_9)/9,
         c_dfs = (c_dfs_1 + c_dfs_2 + c_dfs_3 + c_dfs_4 + c_dfs_5 + c_dfs_6 + c_dfs_7 + c_dfs_8 + c_dfs_9 + c_dfs_10)/10,
         s_fss = (s_fss_1 + s_fss_2 + s_fss_3 + s_fss_4 + s_fss_5 + s_fss_6 + s_fss_7 + s_fss_8 + s_fss_9)/9,
         c_fss = (c_fss_1 + c_fss_2 + c_fss_3 + c_fss_4 + c_fss_5 + c_fss_6 + c_fss_7 + c_fss_8 + c_fss_9 + c_fss_10)/10) %>%
select(id,s_dfs,c_dfs,s_fss,c_fss)

# Sports Mental Toughness Questionnaire (SMTQ) ----------------------------
smtq <- jookin %>%
  select(id, smtq_1:smtq_14)

# Replace Faulty Character Values

smtq[smtq == "1 (Not at all True)"] <- "1"
smtq[smtq == "4 (Very True)"] <- "4"
smtq <- smtq %>% mutate(across(everything(), ~ ifelse(str_trim(.x) == "2", 2, .x)))
smtq <- smtq %>% mutate(across(everything(), ~ ifelse(str_trim(.x) == "3", 3, .x))) 

## Turn Character Values intro Numeric 
smtq <- smtq %>% mutate(across(where(~ all(.x %in% as.character(1:4))), as.numeric))

smtq_score <- smtq %>%
  mutate(smtq_confidence = smtq_13 + smtq_5 + smtq_11 + smtq_6 + smtq_14 + smtq_1,
         smtq_constancy = smtq_3 + smtq_12 + smtq_8 + smtq_10,
         smtq_control = smtq_2 + smtq_4 + smtq_9 + smtq_7,
         smtq_total = smtq_confidence + smtq_constancy + smtq_control
         ) %>%
  select(id,smtq_confidence:smtq_total)

# Subjective Exercise Experience Scale (SEES) ----------------------------
sees <- jookin %>%
  select(id, sees_1:sees_12)

# Replace Character Values
sees[sees == "Not at all (1)"] <- "1"
sees[sees == "Very much so (7)"] <- "7"
sees[sees == "Moderatel (4)"] <- "4"

# Transform character values to numeric
sees <- sees %>% mutate(across(where(~ all(.x %in% as.character(1:7))), as.numeric))

# Calculate Subscales
## Subscales are positive well-being, psychological distress, fatigue

sees_scores <- sees %>%
  mutate(sees_pwb = sees_1 + sees_4 + sees_7 + sees_10,
         sees_pd = sees_2 + sees_5 + sees_8 + sees_11,
         sees_fat = sees_3 + sees_6 + sees_9 + sees_12) %>%
  select(id, sees_pwb, sees_pd, sees_fat)

# Multidimensional Impacts of Movement Scale (MIMS) -----------------------

mims <- jookin %>%
  select(id, mim_1:mim_50)

# Convert Characters in Numeric Values
mims[mims == "Disagree (1)"] <- "1"
mims[mims == "Agree (5)"] <- "5"
mims <- mims %>% mutate(across(where(~ all(.x %in% as.character(1:5))), as.numeric))

# Calculate Subscales
mims_scores <- mims %>%
  mutate(mim_body = mim_1 + mim_6 + mim_11 + mim_16 + mim_21 + mim_26 + mim_36 + mim_41 + mim_46,
         mim_mind = mim_3 + mim_7 + mim_15 + mim_18 + mim_24 + mim_34 + mim_38 + mim_44 + mim_47,
         mim_contentment = mim_4 + mim_9 + mim_19 + mim_23 + mim_30 + mim_35 + mim_39 + mim_42 + mim_48,
         mim_energy = mim_2 + mim_8 + mim_13 + mim_17 + mim_22 + mim_29 + mim_40 + mim_43 + mim_49,
         mim_intuition = mim_5 + mim_10 + mim_12 + mim_20 + mim_25 + mim_28 + mim_33 + mim_37 + mim_50,
         mim_total = mim_body + mim_mind + mim_contentment + mim_energy + mim_intuition) %>%
  select(id, mim_body:mim_total)

# Extract Demographics and Quotes  ----------------------------------------

demographics <- jookin %>%
  select(id:sit_leisure_weekend_hrs,describe_flow_improv...173,describe_flow_improv...174)

## Rename Quotes Columns
demographics <- rename(demographics, describe_flow_improv = describe_flow_improv...173)
demographics <- rename(demographics, describe_flow_choreo = describe_flow_improv...174)

# Merge Demographics with all scores and export ---------------------------

jookin_score <- demographics %>%
  left_join(maia_scores) %>%
  left_join(flow_scores) %>% 
  left_join(smtq_score) %>% 
  left_join(sees_scores) %>% 
  left_join(mims_scores)

write_csv(jookin_score,'../../data/behavior/02_jookinscores.csv')
