% Crunch code in batch
clear 
% Directory for raw data
data_dir = 'C:\0_School\UC_Davis\Research\Schofield_Lab\Intentional_binding\Methods_paper_data\Old_control_unfiltered\';
% Directory for saving the crunched data
save_dir = 'C:\0_School\UC_Davis\Research\Schofield_Lab\Intentional_binding\Methods_paper_data\Old_control_filtered\';
% Find the folders inside data_dir
sub_folder = dir(data_dir);
data_folder = sub_folder(~ismember({sub_folder.name},{'.','..'})&[sub_folder.isdir]);
subject_num = length(data_folder);
% Crunch data for each subject
for i = 1:subject_num
    subject_dir = strcat(data_dir,data_folder(i).name);
    Crunch_Katie_Agency_Assessment_Fixed_Pert(subject_dir,save_dir);
    clear dat info;
end
