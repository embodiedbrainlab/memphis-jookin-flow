% PREPARING PREPROCESSED DATA FOR SPECPARAM ANALYSIS
% At this point, the EEG data has been run through AMICA, and only 50%
% Brain ICs remain.
%
% When the dataset is saved, each Independent Component has a time series.
% We will need to extract the ICs with a residual variance of less than
% 15% (according to dipfit) and then have their spectral values extracted
% for further analysis through SPECPARAM. 
%
% Note that SPECPARAM requires "spectra" and "freq" values. Meaning that we
% need a power value for each unit within a defined spectra.

%% Import EEGLAB Functions
% This assumes you already have EEGLAB set up on your list of MATLAB paths
eeglab %initiate EEGLAB
close %closes EEGLAB window

%% Final Datasets Directory

dataset_dir = '../../../data/preprocessed/PrunedAndSplit/';
datasets = dir(fullfile(dataset_dir, '*.set'));

%% Clean Dipoles for RV and Extract ICA PSDs

for i = 1:length(datasets)
    
    % Load Dataset
    filename = erase(datasets(i).name,'.set');
    EEG = pop_loadset([filename '.set'],dataset_dir);
    icaact = EEG.icaact;
    dipfit_params = EEG.dipfit.model;

    % Adding Component Numbers to DIPFIT
    % Once we transfer the data over to Python for SPECPARAM, we need a way to keep
    % track of our component numbers to compare our results back to the pruned
    % datasets.
    %
    % So we'll create a new column for IC# and add it to the dipfit_params
    % variable.
    
    for j = 1:length(dipfit_params)
        dipfit_params(j).component_number = j;
    end

    % Clean DIPFIT and ICA Timeseries using RV Threshold
    % Constants
    RV_THRESHOLD = 0.15;
    
    % Create a diary file to record all command window output
    diary_filename = ['../../../results/specparam/specparamPrep/DIPFITclean_outputs/' filename '_DIPFITclean.txt'];
    diary(diary_filename);
    
    % Print header to command window and diary
    fprintf('Component cleaning log - %s\n', datetime("now"));
    fprintf('=========================================\n\n');
    
    % Find indices of components with rv > threshold
    high_rv_indices = find([dipfit_params.rv] > RV_THRESHOLD);
    
    % Display which components will be removed
    if isempty(high_rv_indices)
        fprintf('No components need to be removed (all rv values <= %.2f)\n', RV_THRESHOLD);
    else
        fprintf('Components to be removed (rv > %.2f): ', RV_THRESHOLD);
        fprintf('%d ', high_rv_indices);
        fprintf('\n');
    end
    
    % Get the rv values for each component
    rv_values = [dipfit_params.rv];
    
    % Display rv values for all components in a clean format
    fprintf('\nRV values for all components:\n');
    for j = 1:length(rv_values)
        fprintf('Component %2d: %.4f', j, rv_values(j));
        if ismember(j, high_rv_indices)
            fprintf(' (will be removed)');
        end
        fprintf('\n');
    end
    
    % Store original dimensions
    original_components = length(dipfit_params);
    
    % Get indices of components to keep (rv <= threshold)
    keep_indices = find(rv_values <= RV_THRESHOLD);
    
    % Remove high rv components from dipfit_params
    dipfit_params = dipfit_params(keep_indices);
    
    % Remove corresponding rows from icaact
    icaact = icaact(keep_indices, :);
    
    % Display confirmation and summary information
    fprintf('\nRemoved %d of %d components with high residual variance.\n', ...
        length(high_rv_indices), original_components);
    fprintf('New dimensions:\n');
    fprintf('  dipfit_params: 1x%d structure (was 1x%d)\n', ...
        length(dipfit_params), original_components);
    fprintf('  icaact: %dx%d array\n', size(icaact, 1), size(icaact, 2));
    
    % Close the diary file
    fprintf('\n=========================================\n');
    fprintf('Log saved to: %s\n', diary_filename);
    diary off;
    
    % Clear temporary variables
    clear high_rv_indices keep_indices rv_values RV_THRESHOLD original_components diary_filename;

    % Using PWelch to Calculate PSD for each IC
    % Absolute Power is calculate in units of (muV^{2}/Hz)
    % A linear output for the spectra is needed in order to further analyze
    % through specparam. If you want to see the 1/f effect, power needs
    % to be plotted on a logarithmic scale. You can make this transformation by
    % plotting power as 10*log_{10}(muV^{2}/Hz)
    
    % Preallocate ICA spectra matrix using ICA Activation Time Series
    icaSpectra = zeros(size(icaact,1),EEG.srate/2+1);
    
    % Pwelch Parameters
    NFFT = EEG.srate;
    OVERLAP = EEG.srate/2;
    WINDOW = EEG.srate;
    
    % Calculate Spectra for Each Remaining Independent Component
    for j = 1:size(icaact,1)
        [spectra,freqs] = pwelch(icaact(j,:),WINDOW,OVERLAP,NFFT,EEG.srate);
        icaSpectra(j,:) = spectra;
    end

    % Save Variables to .mat structure for SciPy Import
    save(['../../../results/specparam/specparamPrep/' filename '_SpecParamPrep.mat'],"freqs","icaSpectra","icaact","dipfit_params","filename")

end