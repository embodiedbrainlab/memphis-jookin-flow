% GENERATE SUMMARY STATISTICS FROM ROICONNECT
% At this point, the matrices of interest have already been plotted from
% ROIconnect. However, we'll need to generate some summary statistics from
% the matrices presented in the manuscript.
%
% INDICES FOR ROWS IN A 34X34 MATRIX
%   Rows 1-4 - Cingulate
%   Rows 5-8 - Prefrontal
%   Rows 9-13 - Frontal
%   Rows 14-23 - Temporal
%   Rows 24-27 - Parietal
%   Rows 28-30 - Central
%   Rows 31-34 - Occipital

%% Load matrices needed for analysis

load ../../results/connectivitymatrices.mat...
    mj01_prebaseline_theta mj01_prebaseline_alpha mj01_prebaseline_beta...
    mj01_prebaseline_gamma mj01_endbaseline_theta mj01_endbaseline_alpha...
    mj01_endbaseline_beta mj01_endbaseline_gamma

%% Theta
% Pre-Baseline - LL
pre_theta_LL = mj01_prebaseline_theta(1:34,1:34);
pre_theta_LL_unique  = pre_theta_LL(triu(true(size(pre_theta_LL)), 1));
pre_theta_LL_mean = mean(pre_theta_LL_unique);
pre_theta_LL_sd = std(pre_theta_LL_unique);

% Post-Baseline - LL
post_theta_LL = mj01_endbaseline_theta(1:34,1:34);
post_theta_LL_unique  = post_theta_LL(triu(true(size(post_theta_LL)), 1));
post_theta_LL_mean = mean(post_theta_LL_unique);
post_theta_LL_sd = std(post_theta_LL_unique);

% Pre-Baseline - RR
pre_theta_RR = mj01_prebaseline_theta(35:68,35:68);
pre_theta_RR_unique  = pre_theta_RR(triu(true(size(pre_theta_RR)), 1));
pre_theta_RR_mean = mean(pre_theta_RR_unique);
pre_theta_RR_sd = std(pre_theta_RR_unique);

% Post-Baseline - RR
post_theta_RR = mj01_endbaseline_theta(35:68,35:68);
post_theta_RR_unique  = post_theta_RR(triu(true(size(post_theta_RR)), 1));
post_theta_RR_mean = mean(post_theta_RR_unique);
post_theta_RR_sd = std(post_theta_RR_unique);

% Pre-Baseline - LR
pre_theta_LR = mj01_prebaseline_theta(1:34,35:68);
pre_theta_LR_mean = mean(pre_theta_LR(:));
pre_theta_LR_sd = std(pre_theta_LR(:));

% Post-Baseline - LR
post_theta_LR = mj01_endbaseline_theta(1:34,35:68);
post_theta_LR_mean = mean(post_theta_LR(:));
post_theta_LR_sd = std(post_theta_LR(:));

%% Alpha
% Pre-Baseline - LL
pre_alpha_LL = mj01_prebaseline_alpha(1:34,1:34);
pre_alpha_LL_unique  = pre_alpha_LL(triu(true(size(pre_alpha_LL)), 1));
pre_alpha_LL_mean = mean(pre_alpha_LL_unique);
pre_alpha_LL_sd = std(pre_alpha_LL_unique);

% Post-Baseline - LL
post_alpha_LL = mj01_endbaseline_alpha(1:34,1:34);
post_alpha_LL_unique  = post_alpha_LL(triu(true(size(post_alpha_LL)), 1));
post_alpha_LL_mean = mean(post_alpha_LL_unique);
post_alpha_LL_sd = std(post_alpha_LL_unique);

% Pre-Baseline - RR
pre_alpha_RR = mj01_prebaseline_alpha(35:68,35:68);
pre_alpha_RR_unique  = pre_alpha_RR(triu(true(size(pre_alpha_RR)), 1));
pre_alpha_RR_mean = mean(pre_alpha_RR_unique);
pre_alpha_RR_sd = std(pre_alpha_RR_unique);

% Post-Baseline - RR
post_alpha_RR = mj01_endbaseline_alpha(35:68,35:68);
post_alpha_RR_unique  = post_alpha_RR(triu(true(size(post_alpha_RR)), 1));
post_alpha_RR_mean = mean(post_alpha_RR_unique);
post_alpha_RR_sd = std(post_alpha_RR_unique);

% Pre-Baseline - LR
pre_alpha_LR = mj01_prebaseline_alpha(1:34,35:68);
pre_alpha_LR_mean = mean(pre_alpha_LR(:));
pre_alpha_LR_sd = std(pre_alpha_LR(:));

% Post-Baseline - LR
post_alpha_LR = mj01_endbaseline_alpha(1:34,35:68);
post_alpha_LR_mean = mean(post_alpha_LR(:));
post_alpha_LR_sd = std(post_alpha_LR(:));

%% Beta
% Pre-Baseline - LL
pre_beta_LL = mj01_prebaseline_beta(1:34,1:34);
pre_beta_LL_unique  = pre_beta_LL(triu(true(size(pre_beta_LL)), 1));
pre_beta_LL_mean = mean(pre_beta_LL_unique);
pre_beta_LL_sd = std(pre_beta_LL_unique);

% Post-Baseline - LL
post_beta_LL = mj01_endbaseline_beta(1:34,1:34);
post_beta_LL_unique  = post_beta_LL(triu(true(size(post_beta_LL)), 1));
post_beta_LL_mean = mean(post_beta_LL_unique);
post_beta_LL_sd = std(post_beta_LL_unique);

% Pre-Baseline - RR
pre_beta_RR = mj01_prebaseline_beta(35:68,35:68);
pre_beta_RR_unique  = pre_beta_RR(triu(true(size(pre_beta_RR)), 1));
pre_beta_RR_mean = mean(pre_beta_RR_unique);
pre_beta_RR_sd = std(pre_beta_RR_unique);

% Post-Baseline - RR
post_beta_RR = mj01_endbaseline_beta(35:68,35:68);
post_beta_RR_unique  = post_beta_RR(triu(true(size(post_beta_RR)), 1));
post_beta_RR_mean = mean(post_beta_RR_unique);
post_beta_RR_sd = std(post_beta_RR_unique);

% Pre-Baseline - LR
pre_beta_LR = mj01_prebaseline_beta(1:34,35:68);
pre_beta_LR_mean = mean(pre_beta_LR(:));
pre_beta_LR_sd = std(pre_beta_LR(:));

% Post-Baseline - LR
post_beta_LR = mj01_endbaseline_beta(1:34,35:68);
post_beta_LR_mean = mean(post_beta_LR(:));
post_beta_LR_sd = std(post_beta_LR(:));

%% Gamma
% Pre-Baseline - LL
pre_gamma_LL = mj01_prebaseline_gamma(1:34,1:34);
pre_gamma_LL_unique  = pre_gamma_LL(triu(true(size(pre_gamma_LL)), 1));
pre_gamma_LL_mean = mean(pre_gamma_LL_unique);
pre_gamma_LL_sd = std(pre_gamma_LL_unique);

% Post-Baseline - LL
post_gamma_LL = mj01_endbaseline_gamma(1:34,1:34);
post_gamma_LL_unique  = post_gamma_LL(triu(true(size(post_gamma_LL)), 1));
post_gamma_LL_mean = mean(post_gamma_LL_unique);
post_gamma_LL_sd = std(post_gamma_LL_unique);

% Pre-Baseline - RR
pre_gamma_RR = mj01_prebaseline_gamma(35:68,35:68);
pre_gamma_RR_unique  = pre_gamma_RR(triu(true(size(pre_gamma_RR)), 1));
pre_gamma_RR_mean = mean(pre_gamma_RR_unique);
pre_gamma_RR_sd = std(pre_gamma_RR_unique);

% Post-Baseline - RR
post_gamma_RR = mj01_endbaseline_gamma(35:68,35:68);
post_gamma_RR_unique  = post_gamma_RR(triu(true(size(post_gamma_RR)), 1));
post_gamma_RR_mean = mean(post_gamma_RR_unique);
post_gamma_RR_sd = std(post_gamma_RR_unique);

% Pre-Baseline - LR
pre_gamma_LR = mj01_prebaseline_gamma(1:34,35:68);
pre_gamma_LR_mean = mean(pre_gamma_LR(:));
pre_gamma_LR_sd = std(pre_gamma_LR(:));

% Post-Baseline - LR
post_gamma_LR = mj01_endbaseline_gamma(1:34,35:68);
post_gamma_LR_mean = mean(post_gamma_LR(:));
post_gamma_LR_sd = std(post_gamma_LR(:));

%% Create Matrix of unique values for Julia to calculate averages

pre_theta = [pre_theta_LL_unique; pre_theta_RR_unique; pre_theta_LR(:)];
post_theta = [post_theta_LL_unique; post_theta_RR_unique; post_theta_LR(:)];
pre_alpha = [pre_alpha_LL_unique; pre_alpha_RR_unique; pre_alpha_LR(:)];
post_alpha = [post_alpha_LL_unique; post_alpha_RR_unique; post_alpha_LR(:)];
pre_beta = [pre_beta_LL_unique; pre_beta_RR_unique; pre_beta_LR(:)];
post_beta = [post_beta_LL_unique; post_beta_RR_unique; post_beta_LR(:)];
pre_gamma = [pre_gamma_LL_unique; pre_gamma_RR_unique; pre_gamma_LR(:)];
post_gamma = [post_gamma_LL_unique; post_gamma_RR_unique; post_gamma_LR(:)];

final_data = [pre_theta post_theta pre_alpha post_alpha pre_beta post_beta pre_gamma post_gamma];

% Create the categorical/string column
labels = [repmat("left", 561, 1); 
          repmat("right", 561, 1); 
          repmat("inter", 1156, 1)];

% Create table 
final_table = array2table(final_data, ...
                         'VariableNames', {'Pre_Theta', 'Post_Theta', 'Pre_Alpha',...
                         'Post_Alpha','Pre_Beta','Post_Beta','Pre_Gamma','Post_Gamma'});

% Add the labels column
final_table.Connectivity = labels;

writetable(final_table,'../../results/roiconnect_values.csv')