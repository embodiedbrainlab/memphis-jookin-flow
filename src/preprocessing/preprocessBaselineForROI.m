% BASELINE PRE-PROCESSING FOR ROICONNECT
% This script was solely designed to pre-process the baseline
% datasets so that we can retain as many independent components as possible
% for a better analysis through ROI connect.
% 
% NOTE: Datasets already needed to be split into their respective
% experiences. See createJookinDatasets.m

%% Set Data Path and Import EEGLAB Functions
dataPath = '../../data/raw/experiences/';
eeglab_path = fileparts(which('eeglab.m'));
[ALLEEG EEG CURRENTSET ALLCOM] = eeglab;
close;

%% MJ01
% Load EEG datasets
mj01_prebaseline = pop_loadset('mj01_pre_baseline.set',dataPath);
[ALLEEG EEG CURRENTSET] = eeg_store( ALLEEG, mj01_prebaseline, 1 );

mj01_endbaseline = pop_loadset('mj01_end_baseline.set',dataPath);
[ALLEEG EEG CURRENTSET] = eeg_store( ALLEEG, mj01_endbaseline, 2 );

mj01 = pop_mergeset(ALLEEG,[1 2]);
[ALLEEG EEG CURRENTSET] = eeg_store( ALLEEG, mj01, 3 );
EEG = pop_saveset(mj01, 'filename', 'mj01_BASELINE_compiled', 'filepath', [dataPath 'compiled/baseline']);

%% Pre-Processing
rawDataFiles = dir('../../data/raw/experiences/compiled/baseline/*.set');

for dataset_index = 1:length(rawDataFiles)
    % Dataset Metdata
    loadName = rawDataFiles(dataset_index).name;
    dataName = loadName(1:end-4);

    % Import data and remove ACC channels
    EEG = pop_loadset('filename',loadName,'filepath','../../data/raw/experiences/compiled/baseline/');
    EEG.setname = dataName;
    EEG = pop_select( EEG, 'nochannel',{'x_dir','y_dir','z_dir'}); % remove ACC channels only

    % Bandpass filter 1-45 Hz
    EEG = pop_eegfiltnew(EEG, 'locutoff',1,'hicutoff',45);

    % Import Channel Locations
    EEG = pop_chanedit(EEG, 'lookup',[eeglab_path '/plugins/dipfit/standard_BEM/elec/standard_1005.elc'],'eval','chans = pop_chancenter( chans, [],[]);');
    chanlocs = EEG.chanlocs; % saving channel locations for later use
 
    % Remove Bad Channels
    EEG = pop_clean_rawdata(EEG, 'FlatlineCriterion',5,'ChannelCriterion',0.8,...
        'LineNoiseCriterion',4,'Highpass','off','BurstCriterion','off',...
        'WindowCriterion','off','BurstRejection','off','Distance','Euclidian');

    % Save list of removed channels to .csv file compiling removed channels for all datasets
    % Initialize removed_channels
    if length(EEG.chaninfo.removedchans) > 3
        removed_channels = cell(length(EEG.chaninfo.removedchans) - 3, 1);
        for i = 1:(length(EEG.chaninfo.removedchans) - 3) % Exclude 3 acc channels
            removed_channels{i} = EEG.chaninfo.removedchans(i + 3).labels;
        end
        removed_channels_str = strjoin(removed_channels, ';'); % Combine into a single string
    else
        disp('EEGLAB did not identify any bad channels.');
        removed_channels_str = '';
        removed_channels = {};
    end
    
    % Create a table for appending
    data_to_append = table({dataName}, {removed_channels_str}, ...
        'VariableNames', {'id', 'removed_channels'});

    % Define output file path
    output_file = '../../docs/baslineOnly_removed_channels.csv';
    
    % Check if the file exists
    if isfile(output_file)
        % Append data
        writetable(data_to_append, output_file, 'WriteMode', 'append', 'QuoteStrings', true);
    else
        % Create the file and write headers
        writetable(data_to_append, output_file, 'WriteMode', 'overwrite', 'QuoteStrings', true);
    end

    % Correct Data with ASR
    EEG = pop_clean_rawdata(EEG, 'FlatlineCriterion','off','ChannelCriterion','off',...
        'LineNoiseCriterion','off','Highpass','off','BurstCriterion',20,...
        'WindowCriterion','off','BurstRejection','off','Distance','Euclidian');

    % Interpolate all the removed channels if channel rejection is applied. Otherwise, this line does not do anything.
    EEG = pop_interp(EEG, chanlocs, 'spherical');
 
    % Re-reference the data to average
    EEG.nbchan = EEG.nbchan+1;
    EEG.data(end+1,:) = zeros(1, EEG.pnts);
    EEG.chanlocs(1,EEG.nbchan).labels = 'initialReference';
    EEG = pop_reref(EEG, []);
    EEG = pop_select( EEG,'nochannel',{'initialReference'}); % removes the zero channel we created
 
    % Run AMICA using calculated data rank with 'pcakeep' option
    dataRank = sum(eig(cov(double(EEG.data'))) > 1E-6); % 1E-6 follows pop_runica() line 531, changed from 1E-7.
    numprocs = 1; % # of nodes
    max_threads = 7; % # of threads
    num_models = 1; % # of models of mixture ICA

    % run amica - will iterate 2000 times (default value)
    [weights,sphere,mods] = runamica15(EEG.data, 'num_models',num_models,...
        'numprocs', numprocs, 'max_threads',max_threads,'outdir',dataName,'pcakeep',dataRank,...
        'do_reject', 1, 'numrej', 15, 'rejsig', 3, 'rejint', 1);

    % Load Tmeporary AMICA Output to Save with Dataset
    EEG.etc.amica  = loadmodout15(dataName);
    EEG.icaweights = weights;
    EEG.icasphere  = sphere;
    EEG = eeg_checkset(EEG, 'ica');

    % Estimate single equivalent current dipoles
    templateChannelFilePath = [eeglab_path '/plugins/dipfit/standard_BEM/elec/standard_1005.elc'];
    hdmFilePath = [eeglab_path '/plugins/dipfit/standard_BEM/standard_vol.mat'];
    EEG = pop_dipfit_settings(EEG, 'hdmfile', hdmFilePath, 'coordformat', 'MNI',...
        'mrifile', [eeglab_path '/plugins/dipfit/standard_BEM/standard_mri.mat'],...
        'chanfile', templateChannelFilePath, 'coord_transform',...
        [0.885926 -15.7509 0.726516 4.74214e-08 -7.41516e-08 -1.5708 1 1 1],...
        'chansel', 1:EEG.nbchan);
    EEG = pop_multifit(EEG, 1:EEG.nbchan,'threshold', 100, 'dipplot','off','plotopt',{'normlen' 'on'});

    % Search for and estimate symmetrically constrained bilateral dipoles
    EEG = fitTwoDipoles(EEG, 'LRR', 35);

    % Run ICLabel (Pion-Tonachini et al., 2019)
    EEG = iclabel(EEG, 'default');

    % Save the dataset
    EEG = pop_saveset(EEG, 'filename', dataName, 'filepath', '../../data/preprocessed/BaselineOnlyAMICA/');

    % Flag and remove ICs that have brain labels below 50%
    EEG = pop_icflag(EEG,[NaN NaN;0.9 1;0.9 1;0.9 1;0.9 1;0.9 1;0.9 1]); % flag >90% for noise/artifacts
    EEG = pop_subcomp(EEG, [], 0); % remove components flagged for rejection

    % Save Dataset with pruned independent components
    EEG = pop_saveset(EEG, 'filename', dataName, 'filepath', '../../data/preprocessed/BaselineICprune90/');

end