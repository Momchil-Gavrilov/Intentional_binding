% Crunch code in batch
clear; clc; close all;

% Directory for raw data
script_dir = fileparts(matlab.desktop.editor.getActiveFilename);
% data_dir = fullfile(script_dir, 'Raw_data_real', 'Control');
data_dir = fullfile(script_dir, 'Raw_data_real', 'Experimental');

% Directory for saving the crunched data
% save_dir = fullfile(script_dir, 'Raw_data_real', 'Control_Processed');
save_dir = fullfile(script_dir, 'Raw_data_real', 'Experimental_Processed');

% Find the folders inside data_dir
sub_folder = dir(data_dir);
data_folder = sub_folder(~ismember({sub_folder.name},{'.','..'})&[sub_folder.isdir]);
subject_num = length(data_folder);

addpath(genpath(fullfile(script_dir, 'Bkin_Toolbox_3.8')))

% Crunch data for each subject
for i = 1:subject_num
    subject_dir = strcat(data_dir,'/', data_folder(i).name);
    Processing_Crunch_Agency_Assessment_Fixed_Pert(subject_dir,save_dir);
    clear dat info;
end
