% PRE-PROCESSING SCRIPT
% The first two sections of this script combine the split datasets of MJ01
% and MJ02. 
%
% Once complete datasets are compiled and stored in 
% '../../data/raw/experiences/compiled/', they are pre-processed and saved
% to '../../data/preprocessed/'
%
% Note that most of these pre-processing functions are pulled from EEGLAB.

% Set Paths
dataPath = '../../data/raw/experiences/';
eeglab_path = fileparts(which('eeglab.m'));

% Import EEGLAB Functions
[ALLEEG EEG CURRENTSET ALLCOM] = eeglab;
close;

%% MJ01
% Load EEG datasets
mj01_prebaseline = pop_loadset('mj01_pre_baseline.set',dataPath);
[ALLEEG EEG CURRENTSET] = eeg_store(ALLEEG, mj01_prebaseline, 1 );

mj01_choreosync1 = pop_loadset('mj01_choreoSync1.set',dataPath);
[ALLEEG EEG CURRENTSET] = eeg_store( ALLEEG, mj01_choreosync1, 2 );
mj01_choreosync2 = pop_loadset('mj01_choreoSync2.set',dataPath);
[ALLEEG EEG CURRENTSET] = eeg_store( ALLEEG, mj01_choreosync2, 3 );

mj01_freestylemirror = pop_loadset('mj01_freestyleMirror.set',dataPath);
[ALLEEG EEG CURRENTSET] = eeg_store( ALLEEG, mj01_freestylemirror, 4 );

mj01_watchingcypher1 = pop_loadset('mj01_watchingCypher1.set',dataPath);
[ALLEEG EEG CURRENTSET] = eeg_store( ALLEEG, mj01_watchingcypher1, 5 );

mj01_cypher = pop_loadset('mj01_mj01Cypher.set',dataPath); %dancing in 
[ALLEEG EEG CURRENTSET] = eeg_store( ALLEEG, mj01_cypher, 6 );

mj01_watchingcypher2 = pop_loadset('mj01_watchingCypher2.set', dataPath);
[ALLEEG EEG CURRENTSET] = eeg_store( ALLEEG, mj01_watchingcypher2, 7 );

mj01_mj02battle1 = pop_loadset('mj01_mj02Battle1.set', dataPath);
[ALLEEG EEG CURRENTSET] = eeg_store( ALLEEG, mj01_mj02battle1, 8 );

mj01_battle = pop_loadset('mj01_mj01Battle.set',dataPath); %dancing in battle
[ALLEEG EEG CURRENTSET] = eeg_store( ALLEEG, mj01_battle, 9 );

mj01_mj02battle2 = pop_loadset('mj01_mj02Battle2.set', dataPath);
[ALLEEG EEG CURRENTSET] = eeg_store( ALLEEG, mj01_mj02battle2, 10 );

mj01_endbaseline = pop_loadset('mj01_end_baseline.set',dataPath);
[ALLEEG EEG CURRENTSET] = eeg_store( ALLEEG, mj01_endbaseline, 11 );

% Merge MJ01's datasets
mj01 = pop_mergeset(ALLEEG,[1:11]);
[ALLEEG EEG CURRENTSET] = eeg_store( ALLEEG, mj01, 12 );
EEG = pop_saveset(mj01, 'filename', 'mj01_compiled', 'filepath', '../../data/raw/experiences/compiled/');

%% MJ02
% Clear Variables for MJ02's Data
clearvars -except dataPath;
[ALLEEG EEG CURRENTSET ALLCOM] = eeglab;
close;

% Load EEG Datasets
mj02_prebaseline = pop_loadset('mj02_pre_baseline.set',dataPath);
[ALLEEG EEG CURRENTSET] = eeg_store( ALLEEG, mj02_prebaseline, 1 );

mj02_watchingcypher1 = pop_loadset('mj02_watchingCypher1.set',dataPath);
[ALLEEG EEG CURRENTSET] = eeg_store( ALLEEG, mj02_watchingcypher1, 2 );

mj02_mj01cypher = pop_loadset('mj02_mj01Cypher.set',dataPath);
[ALLEEG EEG CURRENTSET] = eeg_store( ALLEEG, mj02_mj01cypher, 3 );

mj02_watchingcypher2 = pop_loadset('mj02_watchingCypher2.set',dataPath);
[ALLEEG EEG CURRENTSET] = eeg_store( ALLEEG, mj02_watchingcypher2, 4 );

mj02_endbaseline = pop_loadset('mj02_end_baseline.set',dataPath);
[ALLEEG EEG CURRENTSET] = eeg_store( ALLEEG, mj02_endbaseline, 5 );

% Merge EEG Data
mj02 = pop_mergeset(ALLEEG,[1:5]);
[ALLEEG EEG CURRENTSET] = eeg_store( ALLEEG, mj02, 6 );
EEG = pop_saveset(mj02, 'filename', 'mj02_compiled', 'filepath', '../../data/raw/experiences/compiled/');

%% Pre-Processing
rawDataFiles = dir('../../data/raw/experiences/compiled/*.set');

for dataset_index = 1:length(rawDataFiles) 

    % Gather Dataset Metadata
    loadName = rawDataFiles(dataset_index).name;
    dataName = loadName(1:end-4);

    % Import data and remove ACC/Occipital channels
    EEG = pop_loadset('filename',loadName,'filepath','../data/eeg/experiences/compiled/');
    EEG.setname = dataName;
    EEG = pop_select( EEG, 'nochannel',{'x_dir','y_dir','z_dir','O1','Oz','O2'}); % remove ACC and Occipital channels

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
    output_file = '../../docs/removed_channels.csv';
    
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

    % Load Temporary AMICA Output to Save with Dataset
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

    % Save the dataset with IC weights
    EEG = pop_saveset(EEG, 'filename', dataName, 'filepath', '../../data/preprocessed/AMICAwithAllData');

    % Flag and remove ICs that have brain labels below 50%
    EEG = pop_icflag(EEG,[0 0.5;NaN NaN;NaN NaN;NaN NaN;NaN NaN;NaN NaN;NaN NaN]); % flag <50% for brain
    EEG = pop_subcomp(EEG, [], 0); % remove components flagged for rejection

    % Save Dataset with pruned independent components
    EEG = pop_saveset(EEG, 'filename', dataName, 'filepath', '../../data/preprocessed/ICprune50/');

end