function [EEG] = MJ_createPreBaseline(la_file,part_id,start_time,end_time)
%CREATE PRE-BASELINE DATASET
%   Pre-baseline datasets were recorded separately from the rest of the
%   experiences. This function loads the pre-baseline datasets and can be
%   used to extract a specific segment of the dataset using time points in
%   seconds.
%
%   INPUTS
%       [la_file] = STRING: Binary LiveAmp File of Dataset
%       [part_id] = STRING: Participant ID
%       [start_time] = DOUBLE: Start time of baseline (seconds)
%       [end_time] = DOUBLE: End time of baseline (seconds)

%% Import EEGLAB functions and structure
[ALLEEG EEG CURRENTSET ALLCOM] = eeglab; % initiate EEGLAB
close % close EEGLAB GUI

%% Load .vhdr file onto EEGLAB
EEG = pop_loadbv(append('../../data/raw/',part_id), append(la_file,'.vhdr'));

%% Select Data and Save to Segments Folder
% make sure you make a specific file and add subject id and experience to
% the dataset information
EEG = pop_select( EEG, 'time',[start_time end_time]);
EEG.setname = append(part_id,'_prebaseline');
EEG = pop_editset(EEG, 'setname', EEG.setname ,'subject', part_id, 'condition', 'pre_baseline');
EEG = pop_saveset(EEG, 'filename',append(part_id,'_pre_baseline.set'),'filepath','../../data/raw/experiences/');

end