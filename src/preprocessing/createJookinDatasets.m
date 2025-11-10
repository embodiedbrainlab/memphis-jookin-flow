% CREATE SEPARATE DATASETS FOR MEMPHIS JOOKIN EXPERIENCES
% Use MJ_split and MJ_createPreBaseline to create unique .set files for
% each experience recorded during Memphis Jookin's visit to the Embodied
% Brain Lab. 
%
% Both functions transform original LiveAmp binary .DAT files into .set
% files.
%
% The datasets are segmented so removed periods of noise in between
% experiences. They will eventually be merged before pre-processing.

%% Pre-Baseline Recordings
MJ_createPreBaseline('LA000005','mj01',146,326)
clear
MJ_createPreBaseline('LA000008','mj02',124,304)
clear

%% All Experiences after Pre-Baseline
MJ_split('LA000007','mj01');
clear
MJ_split('LA000010','mj02');
clear