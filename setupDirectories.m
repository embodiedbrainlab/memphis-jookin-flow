%% Setup Directories Script
% This script creates all required directories for the repository
% Run this script once after cloning the repository!

% Define all required directories
dirs = {
    'data/behavior'
    'data/preprocessed/AMICAwithAllData'
    'data/preprocessed/BaselineICprune90'
    'data/preprocessed/BaselineOnlyAMICA'
    'data/preprocessed/BaselinePrunedAndSplit'
    'data/preprocessed/ICprune50'
    'data/preprocessed/PrunedAndSplit'
    'data/raw/experiences/compiled/baseline'
    'data/raw/experiences/mj01'
    'data/raw/experiences/mj02'
    'results/specparam/afterCleaning/FlaggedPSDs/ErrorAbove0.10'
    'results/specparam/afterCleaning/FlaggedPSDs/R2Below0.80'
    'results/specparam/cleanModel/FlaggedPSDs/ErrorThreshold'
    'results/specparam/cleanModel/FlaggedPSDs/R2Threshold'
    'results/specparam/finalModel'
    'results/specparam/DIPFITclean_outputs'
};

% Create all directories
for i = 1:length(dirs)
    if ~exist(dirs{i}, 'dir')
        mkdir(dirs{i});
        fprintf('✓ Created: %s\n', dirs{i});
    else
        fprintf('✓ Already exists: %s\n', dirs{i});
    end
end

fprintf('\nAll directories ready!\n');

% Clear temporary variables
clear dirs i