% SPLIT PRE-PROCESSED BASELINE DATASETS
% The baseline datasets were pre-processed with pre and post-baseline
% appended to each other. This script splits the datasets up so that 
% they could be analyzed separately.

% Import eeglab functions
eeglab;
close; % close eeglab window

rawDataFiles = dir('../../data/preprocessed/BaselineICprune90/*.set');

for dataset_index = 1:length(rawDataFiles) 
    loadName = rawDataFiles(dataset_index).name;
    filepath = rawDataFiles(dataset_index).folder;
    EEG = pop_loadset('filename',loadName,'filepath',filepath);

    % Find indices where 'code' is 'Comment'
    commentIdx = find(strcmp({EEG.event.code}, 'Comment'));
    
    % Extract latency and type for these indices
    commentLatency = [EEG.event(commentIdx).latency];
    commentType = {EEG.event(commentIdx).type};
    
    % Store the extracted data in a new structure
    commentEvents = struct('latency', num2cell(commentLatency), 'type', commentType, 'code', repmat({'Comment'}, size(commentLatency)));
    
    % Find indices where 'code' is 'New Segment'
    newSegmentIdx = find(strcmp({EEG.event.code}, 'New Segment'));
    
    % Ensure we have at least two 'New Segment' entries
    if numel(newSegmentIdx) >= 2
        % Extract latency values for the first two instances
        preBaselineStartLatency = EEG.event(newSegmentIdx(1)).latency;
        preBaselineEndLatency = EEG.event(newSegmentIdx(2)).latency;
    
        % Create structure entries for these
        preBaselineStart = struct('latency', preBaselineStartLatency, 'type', {'pre_baseline_start'}, 'code', {'New Segment'});
        preBaselineEnd = struct('latency', preBaselineEndLatency, 'type', {'pre_baseline_end'}, 'code', {'New Segment'});
    
        % Combine all extracted events into a new structure array
        extractedEvents = [commentEvents, preBaselineStart, preBaselineEnd];
    else
        warning('Less than two "New Segment" events found. Skipping pre_baseline markers.');
        extractedEvents = commentEvents; % Only store comments if 'New Segment' events are insufficient
    end

    % Replace "end_baseline_stop" with "end_baseline_end"
    % This is just so this marker is consistent with the rest of the
    % markers when selecting data below
    idx = find(strcmp({extractedEvents.type}, 'end_baseline_stop'));
    if ~isempty(idx)
        [extractedEvents(idx).type] = deal('end_baseline_end');
    end

    % Used extracted events to select data and export
    % Make sure you add participant id and experience for easier import
    % into EEGLAB Study function
    for eventIdx = 1:2:(length(extractedEvents)-1)
        segmented_EEG = pop_select(EEG, 'point',[extractedEvents(eventIdx).latency extractedEvents(eventIdx+1).latency]);
        startMarker = split(extractedEvents(eventIdx).type,"_start");
        endMarker = split(extractedEvents(eventIdx+1).type,"_end");
        if startMarker{1} == endMarker{1}
            segmented_EEG.setname= append(loadName(1:4),'_',startMarker{1});
            segmented_EEG = pop_editset(segmented_EEG, 'subject', loadName(1:4), 'condition', startMarker{1});
            segmented_EEG = pop_saveset(segmented_EEG, 'filename',[loadName(1:4),'_',startMarker{1},'.set'],...
                'filepath','../../data/preprocessed/BaselinePrunedAndSplit/');
        else
            error('Start and End Markers do not match. Check extractedEvents data structure in your workspace.')
        end
    end
end