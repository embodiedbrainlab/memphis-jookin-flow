%% ========================================================================
% EEG ROI CONNECTIVITY Matrix Heatmap Generator
% ========================================================================
%
% PURPOSE:
%   This script generates heatmap visualizations of EEG connectivity
%   matrices derived from ROI Connect, and EEGLAB plugin.
%   It creates plots showing functional connectivity between brain regions 
%   across different frequency bands, hemispheres, and experimental conditions.
%
% -------------------------------------------------------------------------
% INPUT DATA:
% -------------------------------------------------------------------------
%   1. Connectivity Matrices (.mat file):
%      - Location: ../../results/connectivitymatrices.ma
%      - Format: 68x68 matrices with naming convention: mj01_{experience}_{frequencyBand}
%      - Experiences: prebaseline, endbaseline
%      - Frequency Bands: theta, alpha, beta, gamma
%
%   2. ROI Labels (CSV files):
%      - roiConnectAtlasWHOLE.csv: All 68 regions of interest
%      - roiConnectAtlasLEFT.csv: Left hemisphere ROIs (34 regions)
%      - roiConnectAtlasRIGHT.csv: Right hemisphere ROIs (34 regions)
%
% -------------------------------------------------------------------------
% CONNECTIVITY TYPES:
% -------------------------------------------------------------------------
%   LL (Left-Left):     Connectivity within left hemisphere (indices 1:34, 1:34)
%   RR (Right-Right):   Connectivity within right hemisphere (indices 35:68, 35:68)
%   LR (Left-Right):    Connectivity between hemispheres (indices 1:34, 35:68)
%                       Multivariate interaction measure (MIM) does not
%                       have directionality. So we can use either corner of
%                       the 68x68 matrix for inter-hemispheric connectivity
%
% -------------------------------------------------------------------------
% FREQUENCY BANDS & COLOR SCALES:
% -------------------------------------------------------------------------
%   Theta:  Color limit = 0.2
%   Alpha:  Color limit = 0.35
%   Beta:   Color limit = 0.12
%   Gamma:  Color limit = 0.18
%
% -------------------------------------------------------------------------
% OUTPUT:
% -------------------------------------------------------------------------
%   - Generates 24 total heatmap plots (4 frequency bands × 3 connectivity 
%     types × 2 time points)
%   - Format: SVG vector graphics
%   - Location: roiconnect_baselineOnly_results/roiconnect_heatmaps/
%   - Naming: mj01_{pre|end}_{frequencyBand}_{LL|RR|LR}.svg
%
% -------------------------------------------------------------------------
% SCRIPT STRUCTURE:
% -------------------------------------------------------------------------
%   1. Load connectivity matrices and ROI labels
%   2. Define parameters (frequency bands, color limits, connectivity types)
%   3. Triple nested loop:
%      - Outer: Iterate through frequency bands
%      - Middle: Iterate through connectivity types (LL, RR, LR)
%      - Inner: Iterate through time points (pre, end baseline)
%   4. For each combination:
%      - Extract appropriate submatrix
%      - Create heatmap with specified color scale
%      - Apply ROI labels to axes
%      - Save as SVG file
%
% -------------------------------------------------------------------------
% USAGE NOTES:
% -------------------------------------------------------------------------
%   - Ensure all input files exist before running
%   - Output directory must exist or MATLAB will throw an error
%   - Each plot is closed after saving to prevent memory issues
%   - Progress is printed to console for monitoring
%

%% Load Matrices and Labels
load ../../results/connectivitymatrices.mat...
    mj01_prebaseline_theta mj01_endbaseline_theta mj01_prebaseline_alpha mj01_endbaseline_alpha...
    mj01_prebaseline_beta mj01_endbaseline_beta mj01_prebaseline_gamma mj01_endbaseline_gamma
rois = readtable("../../docs/roiConnectAtlasWHOLE.csv");
left_rois = readtable("../../docs/roiConnectAtlasLEFT.csv");
right_rois = readtable("../../docs/roiConnectAtlasRIGHT.csv");

%% Define Parameters

% Frequency bands and their color limits
freq_bands = {'theta', 'alpha', 'beta', 'gamma'};
color_limits = [0.2, 0.35, 0.12, 0.18];

% Connectivity types with indices and labels
connectivity_types = struct();
connectivity_types(1).name = 'LL';
connectivity_types(1).row_idx = 1:34;
connectivity_types(1).col_idx = 1:34;
connectivity_types(1).x_labels = left_rois.roi;
connectivity_types(1).y_labels = left_rois.roi;

connectivity_types(2).name = 'RR';
connectivity_types(2).row_idx = 35:68;
connectivity_types(2).col_idx = 35:68;
connectivity_types(2).x_labels = right_rois.roi;
connectivity_types(2).y_labels = right_rois.roi;

connectivity_types(3).name = 'LR';
connectivity_types(3).row_idx = 1:34;
connectivity_types(3).col_idx = 35:68;
connectivity_types(3).x_labels = right_rois.roi;
connectivity_types(3).y_labels = left_rois.roi;

% Experiences
experiences = {'pre', 'end'};
experience_full = {'prebaseline', 'endbaseline'};

%% Generate All Plots

for f = 1:length(freq_bands)
    freq_band = freq_bands{f};
    clim = color_limits(f);
    
    fprintf('Processing %s band...\n', freq_band);
    
    for c = 1:length(connectivity_types)
        conn_type = connectivity_types(c);
        
        for e = 1:length(experiences)
            % Construct matrix variable name
            matrix_name = sprintf('mj01_%s_%s', experience_full{e}, freq_band);
            
            % Load the appropriate matrix
            full_matrix = eval(matrix_name);
            
            % Extract submatrix based on connectivity type
            submatrix = full_matrix(conn_type.row_idx, conn_type.col_idx);
            
            % Create heatmap
            a = heatmap(submatrix, 'Colormap', jet, 'ColorLimits', [0 clim]);
            a.XDisplayLabels = conn_type.x_labels;
            a.YDisplayLabels = conn_type.y_labels;
            
            % Construct output filename
            output_name = sprintf('../../../figures/roiconnect/mj01_%s_%s_%s', ...
                experiences{e}, freq_band, conn_type.name);
            
            % Save and close
            print(output_name, '-dsvg', '-vector');
            close;
            
            fprintf('Saved: mj01_%s_%s_%s\n', experiences{e}, freq_band, conn_type.name);
        end
    end
end

fprintf('All plots generated successfully!\n');
