%% Process the Agency Data
clear
clc
%function [bias] = Agency_Fixed_Psychometric(info_data)
group_data = 'C:\0_School\UC_Davis\Research\Schofield_Lab\Intentional_binding\Raw_data_real\Control_Processed\';
% Find the matlab files inside data_dir
subject_files = dir([group_data,'\*.mat']);
subject_num = length(subject_files);
%intitialize bias array
bias = [];
betas = [];
n_move_remembered = [];

%process data for each subject in folder
for l = 1:subject_num
    ID_num = subject_files(l).name;
    file = [group_data ID_num];
    load(file) 
    %initialize choice arrays
    move_choice = [];
    relax_choice = [];
    practice_choice = [];
    %test type arrays
    first_passive_index = [];
    second_passive_index = [];
    active_index = [];
    %perturbation arrays
    index_600 = [];
    index_400 = [];
    index_300 = [];
    index_200 = [];
    index_100 = [];
    index_50 = [];
    index_0 = [];
    index_n50 = [];
    index_n100 = [];
    index_n200 = [];
    index_n300 = [];
    index_n400 = [];
    index_n600 = [];
    %proportion arrays
    choice_proportion = [0,0,0,0,0,0,0,0,0,0,0,0,0];
    nCorrect = [0,0,0,0,0,0,0,0,0,0,0,0,0];

    %get index from active and passive tests
    for i=1:length(info.trial_type)
        if strcmp(info.trial_type(i), 'passive_test') && mod(i,2)~= 0 
            first_passive_index = [first_passive_index, i];
        elseif strcmp(info.trial_type(i), 'passive_test') && mod(i,2)== 0 
            second_passive_index = [second_passive_index, i];
        elseif strcmp(info.trial_type(i), 'active_test')
            active_index = [active_index, i];
        end
    end

    first_passive_index = first_passive_index(11:end);
    second_passive_index = second_passive_index(11:end);

    %get perturbation level for each passive test
    for i=1:length(second_passive_index)
        index = second_passive_index(i);
        if info.Z(index) == 600
           index_600 = [index_600, index];
           
        elseif info.Z(index) == 400
           index_400 = [index_400, index];

        elseif info.Z(index) == 300
            index_300 = [index_300, index];

        elseif info.Z(index) == 200
            index_200 = [index_200, index];

        elseif info.Z(index) == 100
            index_100 = [index_100, index];

        elseif info.Z(index) == 50
            index_50 = [index_50, index];

        elseif info.Z(index) == 0
            index_0 = [index_0, index];

        elseif info.Z(index) == -300
            index_n300 = [index_n300, index];

        elseif info.Z(index) == -200
            index_n200 = [index_n200, index];

        elseif info.Z(index) == -100
            index_n100 = [index_n100, index];

        elseif info.Z(index) == -50
            index_n50 = [index_n50, index];

        elseif info.Z(index) == -400
            index_n400 = [index_n400, index];
        
        elseif info.Z(index) == -600
            index_n600 = [index_n600, index];
        end
    end

    %put all perturbation levels together in table
    % each row is indexes for a different perterbation level
    all_perturbations = [index_n600; index_n400; index_n300; index_n200; index_n100; index_n50; index_0; index_50; index_100; index_200; index_300; index_400; index_600];


    for j=1:size(all_perturbations,1)
        move_count = 0;
        relax_count = 0;
        for k=1:length(all_perturbations(j,:))
            index_value = all_perturbations(j,k);
            if int32(info.choice(index_value)) == -1
                move_count = move_count+1;
            elseif int32(info.choice(index_value)) == 1
                relax_count = relax_count+1;
            end
            n_move(j) = move_count;
            choice_proportion(j) = move_count/12;
        end
    end

    %make columns for data matrix for psign function
    perturbation_levels = [-600; -400; -300; -200; -100; -50; 0; 50; 100; 200; 300; 400; 600];
    n_move_remembered = [n_move_remembered;n_move];
    n_move_vert = n_move';
    n_total = [12,12,12,12,12,12,12,12,12,12,12,12,12]';
    %data matrix for psign function
    mat_for_psign = [perturbation_levels, n_move_vert, n_total];

    options = struct;
    options.sigmoidName = 'norm';   % Cumulative Gauss link: https://github.com/wichmann-lab/psignifit/wiki/Basic-Usage 
    options.expType     = 'YesNo';
    options.threshPC = 0.5;
    options.fixedPars = [NaN,NaN,0,0,NaN]; %this should fix the assemtotes to 0 and 0 but not change any other parameters https://github.com/wichmann-lab/psignifit/wiki/How-to-Fix-Parameters
   
    result = psignifit(mat_for_psign, options);

    % Extract the bias - threshold
    bias = [bias, getThreshold(result,0.5)];
    % Extract the beta parameter (slope)
    % betas = [betas, result.Fit(2)];  % The second parameter is typically the slope in psignifit
    %
    betas = [betas, getSlopePC(result,0.75)];

    plotOptions.yLabel = 'Proportion of "Move" Responses';
    plotOptions.xLabel = 'Passive Stimulus Delay (ms)';
    figure(2);
    title(['Participant ' ID_num(3:11)]);
    plotPsych(result, plotOptions);
    hold on
end

n_move_avg = mean(n_move_remembered,1);
n_move_avg_vert = n_move_avg';
mat_for_psign_avg = [perturbation_levels, n_move_avg_vert, n_total];
result_avg = psignifit(mat_for_psign_avg, options);
figure(2)
plotPsych(result_avg);
hold on

% Change the color of the plotted line to red
hFig = gcf; % Get the current figure
hAxes = gca; % Get the current axes

% Find line objects in axes
lines = findobj(hAxes, 'Type', 'line'); % Find line objects
set(lines(1), 'Color', 'r'); % Change the color of the 19th line to red
set(lines(2), 'Color', 'r'); % Change the color of the 19th line to red
set(lines(3), 'Color', 'r'); % Change the color of the 19th line to red
set(lines(4), 'Color', 'r'); % Change the color of the 19th line to red
set(lines(5), 'Color', 'r'); % Change the color of the 19th line to red
set(lines(6), 'Color', 'r'); % Change the color of the 19th line to red
set(lines(7), 'Color', 'r'); % Change the color of the 19th line to red
set(lines(8), 'Color', 'r'); % Change the color of the 19th line to red
set(lines(9), 'Color', 'r'); % Change the color of the 19th line to red
set(lines(10), 'Color', 'r'); % Change the color of the 19th line to red
set(lines(11), 'Color', 'r'); % Change the color of the 19th line to red
set(lines(12), 'Color', 'r'); % Change the color of the 19th line to red
set(lines(13), 'Color', 'r'); % Change the color of the 19th line to red
set(lines(14), 'Color', 'r'); % Change the color of the 19th line to red
set(lines(15), 'Color', 'r'); % Change the color of the 19th line to red
set(lines(16), 'Color', 'r'); % Change the color of the 19th line to red
set(lines(17), 'Color', 'r'); % Change the color of the 19th line to red
set(lines(18), 'Color', 'r'); % Change the color of the 19th line to red
set(lines(19), 'Color', 'r'); % Change the color of the 19th line to red

hold off; % Release the hold on the current axes

%% Calculate and plot biases
average_bias = sum(bias)/subject_num;
fprintf('Average bias is %f \n', average_bias)
figure(l+1);
boxplot(bias)
hold on 
scatter([1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1], bias,'filled');
ylim([-200 200]);
hold off
stan_dev = std(bias);
fprintf('Standard deviation is %f \n', stan_dev)

%% Power analysis
n_needed = sampsizepwr('t',[average_bias stan_dev],[-57 58],0.90);
fprintf('Number of subjects needed for power of 0.9 is %.0f \n', n_needed)

%plot power analysis
nn = 1:50;
pwr_curve = sampsizepwr('t',[average_bias stan_dev],-57,[],nn);

figure(l+2);
plot(nn,pwr_curve,'b-',n_needed,0.9,'ro')
title('Power versus Sample Size')
xlabel('Sample Size')
ylabel('Power')

%% Normality Test and determining outliers
bias
% shapiro-wilk
normal = swtest(bias, 0.05)
% outlier determination
bias_outliers = isoutlier(bias,"percentiles", [5 95])
inverted_outliers = ~bias_outliers
bias_control = bias.*inverted_outliers

bias_control(bias_control == 0) = []; 
disp(bias_control); 

average_control_bias = sum(bias_control) / 10
std_control = std(bias_control)

% Display the slope (beta) value
fprintf('Slope parameter (beta): %.4f\n', betas);
betas_mean = mean(betas);
fprintf('Slope parameter mean (beta_mean): %.4f\n', betas_mean);

% Coefficient of Variation
betas_std = std(betas);
CV_beta = (betas_std / betas_mean) * 100;

% Display the CV
fprintf('Coefficient of Variation (CV) for the slope (beta): %.4f%%\n', CV_beta);
