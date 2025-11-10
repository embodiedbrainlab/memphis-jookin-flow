function [EEG] = MJ_split(la_file,part_id)
% CREATING SEGMENTED DATASETS
%
% This function creates separate datasets for difference experiences
% recorded during Memphis Jookin's visit. It starts with importing the 
% LiveAmp binary files into EEGLAB format and adds markers that were 
% calculated by matching the LiveAmp recording start times to the video 
% recording during the participants' visits.
%
% For more details regarding timing of the events, refer to the docs
% directory.
%
% IMPORTANT: Because Pre-Baseline was recorded separately, please use the
% function MJ_createPreBaseline to create datasets from their respective
% LiveAmp binary files.

%   INPUTS
%       [la_file] = Binary LiveAmp File of Dataset
%       [part_id] = Participant ID

%% Import EEGLAB functions and structures
[ALLEEG EEG CURRENTSET ALLCOM] = eeglab;
close % close EEGLAB GUI

%% Load .vhdr file onto EEGLAB
EEG = pop_loadbv(append('../../data/raw/',part_id), append(la_file,'.vhdr'));
EEG.setname=part_id;

%% Load Markers
mj_markers = readtable(append('../../docs/',part_id,'_markers.csv'));
marker_labels = string(mj_markers{:,1});
marker_latencies = mj_markers{:,2};

%% Add Markers
    
for i = 1:length(marker_latencies)
    EEG = pop_editeventvals(EEG,'insert',{1,[],[],[],[],[],[],[],[],[]}, ...
        'changefield',{1,'latency',marker_latencies(i)},'changefield',{1,'duration',0.002}, ...
        'changefield',{1,'channel',0},'changefield',{1,'type',marker_labels(i)}, ...
        'changefield',{1,'code','Comment'});
end

%% Save Dataset
EEG = pop_saveset(EEG,'filename',append(part_id,'_AddedEvents.set'),'filepath',append('../../data/raw/',part_id,'/'));

%% Import Markers from docs/ directory
mj_markers = readtable(append('../../docs/',part_id,'_markers.csv'));
marker_labels = string(mj_markers{:,1});

%% Extract based on markers for exerperiences

for i = 4:2:(length(marker_labels)-1)
    segmented_EEG = pop_select( EEG, 'point',[EEG.event(strcmp({EEG.event.type},marker_labels(i))).latency EEG.event(strcmp({EEG.event.type},marker_labels(i+1))).latency] );
    parts = split(marker_labels(i), "_start");
    experience = parts{1};
    segmented_EEG.setname= append(part_id,'_',experience);
    segmented_EEG = pop_editset(segmented_EEG, 'setname', segmented_EEG.setname ,'subject', part_id, 'condition', experience);
    segmented_EEG = pop_saveset(segmented_EEG, 'filename',append(part_id,'_',experience,'.set'),'filepath','../../data/raw/experiences/');
end

end