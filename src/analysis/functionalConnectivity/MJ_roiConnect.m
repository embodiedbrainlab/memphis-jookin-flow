function [FCmatrixdata] = MJ_roiConnect(filename,lowFreq,highFreq)
%MJ_ROICONNECT Use ROIconnect EEGLAB Add-On to calculate MIM FC
%   Dipoles within the remaining independent components of our baseline
%   datasets are used for functional connectivity analysis
%   through the ROIconnect EEGLAB plugin. 

%% Load Dataset
EEG = pop_loadset('filepath','../../../data/preprocessed/BaselinePrunedAndSplit/','filename',filename);
dataName = filename(1:end-4);

%% Calculate Leadfield
eeglab_path = fileparts(which('eeglab.m'));
EEG = pop_leadfield(EEG, 'sourcemodel',[eeglab_path '/functions/supportfiles/head_modelColin27_5003_Standard-10-5-Cap339.mat'],...
    'sourcemodel2mni',[0 -24 -45 0 0 -1.5708 1000 1000 1000] ,'downsample',1);

%% ROI Activity (Source Reconstruction)
EEG = pop_roi_activity(EEG, 'resample',100,'model','LCMV','modelparams',...
    {0.05},'atlas','Desikan-Kilianny','nPCA',3);

%% ROI Connectivity
EEG = pop_roi_connect(EEG, 'morder',20,'methods',{'MIM'});

%% Visualizations - Connectivity
% FC as region-to-region matrix
% We will plot whole connectome as a 68 x 68 matrix
% Once the matrix is plotted, we'll extract the data as FCmatrixdata for
% analysis

pop_roi_connectplot(EEG, 'measure', 'mim', 'plotcortex', 'off',...
    'plotmatrix', 'on', 'freqrange', [lowFreq highFreq], 'grouphemispheres', 'on');
saveas(gcf,append('../../../figures/roiconnect/',dataName,'_',num2str(lowFreq),'-',num2str(highFreq),'.png'))
fig = gcf;
ax = fig.CurrentAxes;
img = findobj(ax, 'Type', 'Image');
FCmatrixdata = img.CData;
close

end

