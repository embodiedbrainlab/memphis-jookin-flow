% Calculate ROI MIM FC for MJ Baseline Datasets

%% Import EEGLAB Functions
eeglab;
close
clear

%% Calculate Connectivity Matrices
% Theta
mj01_prebaseline_theta = MJ_roiConnect('mj01_pre_baseline.set',4,8);
mj01_endbaseline_theta = MJ_roiConnect('mj01_end_baseline.set',4,8);

% Alpha
mj01_prebaseline_alpha = MJ_roiConnect('mj01_pre_baseline.set',8,12);
mj01_endbaseline_alpha = MJ_roiConnect('mj01_end_baseline.set',8,12);

% Beta
mj01_prebaseline_beta = MJ_roiConnect('mj01_pre_baseline.set',12,30);
mj01_endbaseline_beta = MJ_roiConnect('mj01_end_baseline.set',12,30);

% Low Gamma (30-35)
mj01_prebaseline_gamma = MJ_roiConnect('mj01_pre_baseline.set',30,35);
mj01_endbaseline_gamma = MJ_roiConnect('mj01_end_baseline.set',30,35);

%% Save Connectivity Matrices

save ../../results/connectivitymatrices.mat mj01_prebaseline_theta mj01_endbaseline_theta...
    mj01_prebaseline_alpha mj01_endbaseline_alpha mj01_prebaseline_beta mj01_endbaseline_beta...
    mj01_prebaseline_gamma mj01_endbaseline_gamma