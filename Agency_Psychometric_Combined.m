%% Experimental Group
clear
clc
%function [bias] = Agency_Fixed_Psychometric(info_data)
group_dataEXP = 'C:\0_School\UC_Davis\Research\Schofield_Lab\Intentional_binding\Raw_data_real\Experimental_Processed\';
% Find the matlab files inside data_dir
subject_filesEXP = dir([group_dataEXP,'/*.mat']);
subject_numEXP = length(subject_filesEXP);
%intitialize bias array
biasEXP = [];
betasEXP = [];
betas2EXP = [];
slopeEXP = [];
n_move_rememberedEXP = [];

muEXP = [];
sigmaEXP = [];
gammaEXP = [];
lambdaEXP = [];

mu = [];
sigma = [];
gamma = [];
lambda = [];

% MSE
MSE_experimental = [];
MSE_control = [];

%process data for each subject in folder
for l = 1:subject_numEXP
    ID_numEXP = subject_filesEXP(l).name;
    fileEXP = [group_dataEXP ID_numEXP];
    load(fileEXP) 
    %initialize choice arrays
    move_choiceEXP = [];
    relax_choiceEXP = [];
    practice_choiceEXP = [];
    %test type arrays
    passive_indexEXP = [];
    active_indexEXP = [];
    %perturbation arrays
    index_600EXP = [];
    index_400EXP = [];
    index_300EXP = [];
    index_200EXP = [];
    index_100EXP = [];
    index_50EXP = [];
    index_0EXP = [];
    index_n50EXP = [];
    index_n100EXP = [];
    index_n200EXP = [];
    index_n300EXP = [];
    index_n400EXP = [];
    index_n600EXP = [];
    %proportion arrays
    choice_proportionEXP = [0,0,0,0,0,0,0,0,0,0,0,0,0];
    nCorrectEXP = [0,0,0,0,0,0,0,0,0,0,0,0,0];

    %get index from active and passive tests
    for i=1:length(info.trial_type)
        if strcmp(info.trial_type(i), 'passive_test')
            passive_indexEXP = [passive_indexEXP, i];
        elseif strcmp(info.trial_type(i), 'active_test')
            active_indexEXP = [active_indexEXP, i];
        end
    end

    active_indexEXP = active_indexEXP(11:end);
    passive_indexEXP = passive_indexEXP(11:end);

    %get perturbation level for each passive test
    for i=1:length(passive_indexEXP)
        indexEXP = passive_indexEXP(i);
        if info.Z(indexEXP) == 600
           index_600EXP = [index_600EXP, indexEXP];
           
        elseif info.Z(indexEXP) == 400
           index_400EXP = [index_400EXP, indexEXP];

        elseif info.Z(indexEXP) == 300
            index_300EXP = [index_300EXP, indexEXP];

        elseif info.Z(indexEXP) == 200
            index_200EXP = [index_200EXP, indexEXP];

        elseif info.Z(indexEXP) == 100
            index_100EXP = [index_100EXP, indexEXP];

        elseif info.Z(indexEXP) == 50
            index_50EXP = [index_50EXP, indexEXP];

        elseif info.Z(indexEXP) == 0
            index_0EXP = [index_0EXP, indexEXP];

        elseif info.Z(indexEXP) == -300
            index_n300EXP = [index_n300EXP, indexEXP];

        elseif info.Z(indexEXP) == -200
            index_n200EXP = [index_n200EXP, indexEXP];

        elseif info.Z(indexEXP) == -100
            index_n100EXP = [index_n100EXP, indexEXP];

        elseif info.Z(indexEXP) == -50
            index_n50EXP = [index_n50EXP, indexEXP];

        elseif info.Z(indexEXP) == -400
            index_n400EXP = [index_n400EXP, indexEXP];
            
        elseif info.Z(indexEXP) == -600
            index_n600EXP = [index_n600EXP, indexEXP];
        end
    end

    %put all perturbation levels together in table
    % each row is indexes for a different perterbation level
    all_perturbationsEXP = [index_n600EXP; index_n400EXP; index_n300EXP; index_n200EXP; index_n100EXP; index_n50EXP; index_0EXP; index_50EXP; index_100EXP; index_200EXP; index_300EXP; index_400EXP; index_600EXP];


    for j=1:size(all_perturbationsEXP,1)
        move_countEXP = 0;
        relax_countEXP = 0;
        for k=1:length(all_perturbationsEXP(j,:))
            index_valueEXP = all_perturbationsEXP(j,k);
            if int32(info.choice(index_valueEXP)) == -1
                move_countEXP = move_countEXP+1;
            elseif int32(info.choice(index_valueEXP)) == 1
                relax_countEXP = relax_countEXP+1;
            end
            n_moveEXP(j) = move_countEXP;
            choice_proportionEXP(j) = move_countEXP/12;
        end
    end

    %make columns for data matrix for psign function
    perturbation_levelsEXP = [-600; -400; -300; -200; -100; -50; 0; 50; 100; 200; 300; 400; 600];
    n_move_rememberedEXP = [n_move_rememberedEXP;n_moveEXP];
    n_move_vertEXP = n_moveEXP';
    n_totalEXP = [12,12,12,12,12,12,12,12,12,12,12,12,12]';
    %data matrix for psign function
    mat_for_psignEXP = [perturbation_levelsEXP, n_move_vertEXP, n_totalEXP];

    options = struct;
    options.sigmoidName = 'norm';   % Cumulative Gauss link: https://github.com/wichmann-lab/psignifit/wiki/Basic-Usage 
    options.expType     = 'YesNo';
    options.threshPC = 0.5;
    options.fixedPars = [NaN,NaN,0,0,NaN]; %this should fix the assemtotes to 0 and 0 but not change any other parameters https://github.com/wichmann-lab/psignifit/wiki/How-to-Fix-Parameters
   
    resultEXP = psignifit(mat_for_psignEXP, options);

    % %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% %%%%%%%%%%%%%%%%% Calculate MSE_experimental
    % Extract input and observed proportion
    xxEXP = resultEXP.data(:,1);                      % stimulus levels
    n_posEXP = resultEXP.data(:,2);               % number of positive responses
    n_totalEXP = resultEXP.data(:,3);             % number of trials
    p_obsEXP = (n_posEXP ./ n_totalEXP) * 100;                     % observed proportions

    % Predict from fitted psychometric function
    p_fitEXP = normcdf(xxEXP, getThreshold(resultEXP,0.5), getSlope(resultEXP,0.5)) * 100;     % since we have a options.sigmoidName = 'norm'

    % Compute MSE
    MSE_experimental = [MSE_experimental, mean((p_fitEXP - p_obsEXP).^2)];

    % Extract the bias - threshold
    biasEXP = [biasEXP, getThreshold(resultEXP,0.5)];
    % Extract the beta parameter (slope)
    % betas = [betas, result.Fit(2)];  % The second parameter is typically the slope in psignifit
    
    % Make sure to bring back !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    betasEXP = [betasEXP, getThreshold(resultEXP,0.75)];
    betas2EXP = [betas2EXP, getThreshold(resultEXP,0.25)];
    slopeEXP = [slopeEXP, getSlopePC(resultEXP,0.5)];

    muEXP = [muEXP, getThreshold(resultEXP,0.5)];
    sigmaEXP = [sigmaEXP, getSlope(resultEXP,0.5)];
    gammaEXP = [gammaEXP, resultEXP.Fit(4)]; % fit 4 is correct!!
    lambdaEXP = [lambdaEXP, resultEXP.Fit(3)]; % fit 3 is correct here!!


    plotOptions.yLabel = 'Proportion of "Move" Responses';
    plotOptions.xLabel = 'Passive Stimulus Delay (ms)';
    figure(1); % !!! Change to 'l' when wanting to print all individually again !!!
    title(['Participant ' ID_numEXP(3:11)]);
    plotPsych(resultEXP, plotOptions);
    hold on
end

n_move_avgEXP = mean(n_move_rememberedEXP,1);
n_move_avg_vertEXP = n_move_avgEXP';
mat_for_psign_avgEXP = [perturbation_levelsEXP, n_move_avg_vertEXP, n_totalEXP];
result_avgEXP = psignifit(mat_for_psign_avgEXP, options);
figure(1)
plotPsych(result_avgEXP);
hold on

% Change the color of the plotted line to red
hFig = gcf; % Get the current figure
hAxes = gca; % Get the current axes

% Find line objects in axes
lines = findobj(hAxes, 'Type', 'line'); % Find line objects
% plotOptions.yLabel = 'Proportion of Votes for Shorter Active Motion Delay';
% plotOptions.xLabel = 'Passive Motion Sound Delay (ms)';
nLines = numel(lines);
blockSize = 19;

% ----- First block -----
if nLines >= 1,  set(lines(1),  'Color', 'r'); end
if nLines >= 2,  set(lines(2),  'Color', 'r'); end
if nLines >= 3,  set(lines(3),  'Color', 'r'); end
if nLines >= 4,  set(lines(4),  'Color', 'r'); end
if nLines >= 5,  set(lines(5),  'Color', 'r'); end
if nLines >= 6,  set(lines(6),  'Color', 'r', 'LineWidth', 3); end  % main red line thicker

if nLines >= 7,  set(lines(7),  'Color', 'none'); end
if nLines >= 8,  set(lines(8),  'Color', 'none'); end
if nLines >= 9,  set(lines(9),  'Color', 'none'); end
if nLines >= 10, set(lines(10), 'Color', 'none'); end
if nLines >= 11, set(lines(11), 'Color', 'none'); end
if nLines >= 12, set(lines(12), 'Color', 'none'); end
if nLines >= 13, set(lines(13), 'Color', 'none'); end
if nLines >= 14, set(lines(14), 'Color', 'none'); end
if nLines >= 15, set(lines(15), 'Color', 'none'); end
if nLines >= 16, set(lines(16), 'Color', 'none'); end
if nLines >= 17, set(lines(17), 'Color', 'none'); end
if nLines >= 18, set(lines(18), 'Color', 'none'); end
if nLines >= 19, set(lines(19), 'Color', 'none'); end

% ----- Remaining blocks -----
nBlocks = floor(nLines / blockSize);

for nnn = 1:(nBlocks-1)
    base = blockSize * nnn;

    if base+1  <= nLines, set(lines(base+1),  'Color', 'black'); end
    if base+2  <= nLines, set(lines(base+2),  'Color', 'black'); end
    if base+3  <= nLines, set(lines(base+3),  'Color', 'black'); end
    if base+4  <= nLines, set(lines(base+4),  'Color', 'black'); end
    if base+5  <= nLines, set(lines(base+5),  'Color', 'black'); end
    if base+6  <= nLines, set(lines(base+6),  'Color', 'black'); end

    if base+7  <= nLines, set(lines(base+7),  'Color', 'none'); end
    if base+8  <= nLines, set(lines(base+8),  'Color', 'none'); end
    if base+9  <= nLines, set(lines(base+9),  'Color', 'none'); end
    if base+10 <= nLines, set(lines(base+10), 'Color', 'none'); end
    if base+11 <= nLines, set(lines(base+11), 'Color', 'none'); end
    if base+12 <= nLines, set(lines(base+12), 'Color', 'none'); end
    if base+13 <= nLines, set(lines(base+13), 'Color', 'none'); end
    if base+14 <= nLines, set(lines(base+14), 'Color', 'none'); end
    if base+15 <= nLines, set(lines(base+15), 'Color', 'none'); end
    if base+16 <= nLines, set(lines(base+16), 'Color', 'none'); end
    if base+17 <= nLines, set(lines(base+17), 'Color', 'none'); end
    if base+18 <= nLines, set(lines(base+18), 'Color', 'none'); end
    if base+19 <= nLines, set(lines(base+19), 'Color', 'none'); end
end

% ----- Legend -----
if nLines >= 25
    legend([lines(6) lines(25)], 'mean', 'participant');
elseif nLines >= 6
    legend(lines(6), 'mean');
end

hold off;

%% Control Group
%function [bias] = Agency_Fixed_Psychometric(info_data)
group_data = 'C:\0_School\UC_Davis\Research\Schofield_Lab\Intentional_binding\Raw_data_real\Control_Processed\';
% Find the matlab files inside data_dir
subject_files = dir([group_data,'\*.mat']);
subject_num = length(subject_files);
%intitialize bias array
bias = [];
betas = [];
betas2 = [];
slope = [];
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

    % %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% %%%%%%%%%%%%%%%%% Calculate MSE_control
    % Extract input and observed proportion
    xx = result.data(:,1);                      % stimulus levels
    n_pos = result.data(:,2);               % number of positive responses
    n_total = result.data(:,3);             % number of trials
    p_obs = (n_pos ./ n_total) * 100;                     % observed proportions

    % Predict from fitted psychometric function
    p_fit = normcdf(xx, getThreshold(result,0.5), getSlope(result,0.5)) * 100;     % since we have a options.sigmoidName = 'norm'

    % Compute MSE
    MSE_control = [MSE_control, mean((p_fit - p_obs).^2)];

    % Extract the bias - threshold
    bias = [bias, getThreshold(result,0.5)];
    % Extract the beta parameter (slope)
    % betas = [betas, result.Fit(2)];  % The second parameter is typically the slope in psignifit
    %
    % make sure to bring back !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    betas = [betas, getThreshold(result,0.75)];
    betas2 = [betas2, getThreshold(result,0.25)];
    slope = [slope, getSlopePC(result,0.5)];

    mu = [mu, getThreshold(result,0.5)];
    sigma = [sigma, getSlope(result,0.5)];
    gamma = [gamma, result.Fit(4)]; % correct!
    lambda = [lambda, result.Fit(3)]; % correct!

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

lines = findobj(hAxes, 'Type', 'line'); % Find line objects
% Find line objects in axes
set(lines(1), 'Color', 'r'); % 
set(lines(2), 'Color', 'r'); % 
set(lines(3), 'Color', 'r'); % 
set(lines(4), 'Color', 'r'); % This changes the color of the bias line
set(lines(5), 'Color', 'r'); % These are the colors of the edge lines
set(lines(6), 'Color', 'r', 'LineWidth', 3); % This is the line!
set(lines(7), 'Color', 'none'); % 
set(lines(8), 'Color', 'none'); % 
set(lines(9), 'Color', 'none'); % 
set(lines(10), 'Color', 'none'); % 
set(lines(11), 'Color', 'none'); % 
set(lines(12), 'Color', 'none'); % 
set(lines(13), 'Color', 'none'); % 
set(lines(14), 'Color', 'none'); % 
set(lines(15), 'Color', 'none'); % 
set(lines(16), 'Color', 'none'); % 
set(lines(17), 'Color', 'none'); %
set(lines(18), 'Color', 'none'); % 
set(lines(19), 'Color', 'none'); % This is where it restarts

for nnn = 1:19
    set(lines(19*nnn +1), 'Color', 'black'); % 
    set(lines(19*nnn +2), 'Color', 'black'); %
    set(lines(19*nnn +3), 'Color', 'black'); % 
    set(lines(19*nnn +4), 'Color', 'black'); % This changes the color of the bias line
    set(lines(19*nnn +5), 'Color', 'black'); % These are the colors of the edge lines
    set(lines(19*nnn +6), 'Color', 'black'); % This is the line!
    set(lines(19*nnn +7), 'Color', 'none'); % 
    set(lines(19*nnn +8), 'Color', 'none'); % 
    set(lines(19*nnn +9), 'Color', 'none'); % 
    set(lines(19*nnn +10), 'Color', 'none'); % 
    set(lines(19*nnn +11), 'Color', 'none'); % 
    set(lines(19*nnn +12), 'Color', 'none'); % 
    set(lines(19*nnn +13), 'Color', 'none'); % 
    set(lines(19*nnn +14), 'Color', 'none'); % 
    set(lines(19*nnn +15), 'Color', 'none'); % 
    set(lines(19*nnn +16), 'Color', 'none'); %
    set(lines(19*nnn +17), 'Color', 'none'); % 
    set(lines(19*nnn +18), 'Color', 'none'); %
    set(lines(19*nnn +19), 'Color', 'none'); % This is where it restarts
end
legend([lines(6) lines(6+19)],'mean','participant')

hold off; % Release the hold on the current axes

%% Make sure to bring back!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
sensitivityEXP = betasEXP - betas2EXP
sensitivity = betas - betas2

average_sensitivity = mean(sensitivity);
average_sensitivityEXP = mean(sensitivityEXP);

sensitivity_decEXP = sort(sensitivityEXP, "descend");
sensitivity_dec = sort(sensitivity, "descend");

sensitivity_comparison = sensitivity - sensitivityEXP
sensitivity_comparison2 = min(sensitivity) - max(sensitivityEXP)

participant_number = [1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19];
participant_number2 = [21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39];

figure(202)
bar(participant_number, sensitivity_dec)
hold on
bar(participant_number2, sensitivity_decEXP)
hold on
bar(42, average_sensitivityEXP)
hold on
bar(41, average_sensitivity)
hold off

average_bias = mean(bias);
average_biasEXP = mean(biasEXP);

bias_dec = sort(bias,'descend')
bias_decEXP = sort(biasEXP,'descend')

figure(203)
bar(participant_number, bias_dec)
hold on
bar(participant_number2, bias_decEXP)
hold on
bar(42, average_biasEXP)
hold on
bar(41, average_bias)
hold off

% Combine data into one vector
data3 = [sensitivity, sensitivityEXP];

% Create group labels
groupLabels3 = [repmat({'Control'}, 1, length(sensitivity)), repmat({'Experimental'}, 1, length(sensitivityEXP))];

% Plot
figure(1002);
boxplot(data3, groupLabels3, 'Colors', 'br', 'Widths', 0.5);
set(gca, 'FontSize', 12);
ylabel('Resolution');
title('Resolution Differences Between Groups');
hold on
scatter(ones(1,19), sensitivity, 'ko', 'filled', 'jitter','on', 'jitterAmount',0.05)
scatter(2*ones(1,19), sensitivityEXP, 'ko', 'filled', 'jitter','on', 'jitterAmount',0.05)
hold off

[h, p] = ttest(bias)
[h2, p2] = ttest(biasEXP)
[h13, p13] = ttest(bias,biasEXP)

%% Levene's test on the resolution values
group4 = [ones(1,length(sensitivity)), 2*ones(1,length(sensitivityEXP))];
data4 = [sensitivityEXP, sensitivity];  % e.g., sigma values or bias values
p4 = vartestn(data4', group4', 'TestType', 'LeveneAbsolute', 'Display', 'off')


%% Trying a More Intuitive Acuity Figure
% Combine data into one vector

Acuity_Score = [];
Acuity_ScoreEXP = [];

for i = 1:length(sensitivity)
    Acuity_Score(i) = 1200/sensitivity(i);
    Acuity_ScoreEXP(i) = 1200/sensitivityEXP(i);
end

data7 = [Acuity_Score, Acuity_ScoreEXP];

% Create group labels
groupLabels7 = [repmat({'Control'}, 1, length(sensitivity)), repmat({'Experimental'}, 1, length(sensitivityEXP))];

% Plot
figure(1007);
boxplot(data7, groupLabels7, 'Colors', 'br', 'Widths', 0.5);
set(gca, 'FontSize', 12);
ylabel('Acuity Score');
title('Acuity Differences Between Groups');
hold on
scatter(ones(1,19), Acuity_Score, 'ko', 'filled', 'jitter','on', 'jitterAmount',0.05)
scatter(2*ones(1,19), Acuity_ScoreEXP, 'ko', 'filled', 'jitter','on', 'jitterAmount',0.05)
hold off

%% Levene's test on the acuity scores
group5 = [ones(1,length(Acuity_Score)), 2*ones(1,length(Acuity_ScoreEXP))];
data5 = [Acuity_ScoreEXP, Acuity_Score];  % e.g., sigma values or bias values
p5 = vartestn(data5', group5', 'TestType', 'LeveneAbsolute', 'Display', 'off')

[p12, h12] = ranksum(Acuity_Score,Acuity_ScoreEXP)

%% Power Analysis for bias and acuity score
alpha = 0.05;
n = 19;

meanBias = mean(bias);
meanBiasEXP = mean(biasEXP);
sdBias = std(bias);
sdBiasEXP = std(biasEXP);

s_pooledBias = sqrt((sdBias^2 + sdBiasEXP^2) / 2);  % Pooled standard deviation
cohen_dBias = abs(meanBias - meanBiasEXP) / s_pooledBias

powerBias = sampsizepwr('t2', [meanBias, sdBias], meanBiasEXP, [], n, 'Alpha', alpha);
fprintf('Post hoc power Bias: %.3f\n', powerBias);

meanAcuity = mean(Acuity_Score);
meanAcuityEXP = mean(Acuity_ScoreEXP);
sdAcuity = std(Acuity_Score);
sdAcuityEXP = std(Acuity_ScoreEXP);

s_pooledAcuity = sqrt((sdAcuity^2 + sdAcuityEXP^2) / 2);  % Pooled standard deviation
cohen_dAcuity = abs(meanAcuity - meanAcuityEXP) / s_pooledAcuity

powerAcuity = sampsizepwr('t2', [meanAcuity, sdAcuity], meanAcuityEXP, [], n, 'Alpha', alpha);
fprintf('Post hoc power Acuity: %.3f\n', powerAcuity);

%%
power_target = 0.80;
d = 0.047;  % smallest effect worth detecting

required_n = sampsizepwr('t2', [meanBias, sdBias], d, power_target, [], 'Alpha', alpha);
fprintf('Required n per group to detect d = 0.2: %.1f\n', required_n);

%% Using all psychometric curve values (biases (mu), slopes (sigma), lapse rate (lambda), and guess rate (gamma))

muEXP
sigmaEXP
gammaEXP
lambdaEXP

mu
sigma
gamma
lambda

%% Testing for difference

swtest(gamma)
swtest(gammaEXP)
swtest(lambda)
swtest(lambdaEXP)
swtest(sigma)
swtest(sigmaEXP)
swtest(mu)
swtest(muEXP)

[p, h] = ranksum(gamma,gammaEXP)
[p, h] = ranksum(lambda,lambdaEXP) % Need just a few more participants!!!
[p, h] = ranksum(sigma,sigmaEXP)
[p, h] = ranksum(mu,muEXP)

%%
[p, h] = ttest(mu)
[p, h] = ttest(muEXP)

%% looking at the average curves

AVGmuEXP = result_avgEXP.Fit(1)
AVGsigmaEXP = result_avgEXP.Fit(2)
AVGgammaEXP = result_avgEXP.Fit(3)
AVGlambdaEXP = result_avgEXP.Fit(4)

AVGmu = result_avg.Fit(1)
AVGsigma = result_avg.Fit(2)
AVGgamma = result_avg.Fit(3)
AVGlambda = result_avg.Fit(4)

%% Making box plots

% Combine data into one vector
data = [mu, muEXP];

% Create group labels
groupLabels = [repmat({'Control'}, 1, length(mu)), repmat({'Experimental'}, 1, length(muEXP))];

% Plot
figure(1000);
boxplot(data, groupLabels, 'Colors', 'br', 'Widths', 0.5);
set(gca, 'FontSize', 12);
ylabel('Bias (ms)');
title('Bias Differences Between Groups');
hold on
scatter(ones(1,19), mu, 'ko', 'filled', 'jitter','on', 'jitterAmount',0.05)
scatter(2*ones(1,19), muEXP, 'ko', 'filled', 'jitter','on', 'jitterAmount',0.05)
hold off

% Combine data into one vector
data2 = [sigma, sigmaEXP];

% Create group labels
groupLabels2 = [repmat({'Control'}, 1, length(sigma)), repmat({'Experimental'}, 1, length(sigmaEXP))];

% Plot
figure(1001);
boxplot(data2, groupLabels2, 'Colors', 'br', 'Widths', 0.5);
set(gca, 'FontSize', 12);
ylabel('Slope');
title('Slope Differences Between Groups');
hold on
scatter(ones(1,19), sigma, 'ko', 'filled', 'jitter','on', 'jitterAmount',0.05)
scatter(2*ones(1,19), sigmaEXP, 'ko', 'filled', 'jitter','on', 'jitterAmount',0.05)
hold off


%%
% % Combine data into one vector
% data3 = [lambda, lambdaEXP];
% 
% % Create group labels
% groupLabels3 = [repmat({'Control'}, 1, length(lambda)), repmat({'Experimental'}, 1, length(lambdaEXP))];
% 
% % Plot
% figure(1002);
% boxplot(data3, groupLabels3, 'Colors', 'br', 'Widths', 0.5);
% set(gca, 'FontSize', 12);
% ylabel('Lapse Rate');
% title('Lapse Rate Differences Between Groups');
% hold on
% scatter(ones(1,19), lambda, 'ko', 'filled', 'jitter','on', 'jitterAmount',0.05)
% scatter(2*ones(1,19), lambdaEXP, 'ro', 'filled', 'jitter','on', 'jitterAmount',0.05)
% hold off
% 
% % Combine data into one vector
% data4 = [gamma, gammaEXP];
% 
% % Create group labels
% groupLabels3 = [repmat({'Control'}, 1, length(gamma)), repmat({'Experimental'}, 1, length(gammaEXP))];
% 
% % Plot
% figure(1003);
% boxplot(data3, groupLabels3, 'Colors', 'br', 'Widths', 0.5);
% set(gca, 'FontSize', 12);
% ylabel('Guess Rate');
% title('Guess Rate Differences Between Groups');
% hold on
% scatter(ones(1,19), gamma, 'ko', 'filled', 'jitter','on', 'jitterAmount',0.05)
% scatter(2*ones(1,19), gammaEXP, 'ro', 'filled', 'jitter','on', 'jitterAmount',0.05)
% hold off
% %% Creating normal distribution curves based on group data from modeling 
% % Example input data (to be replaced with real data)
% n_participants = 19;
% n_participants_control = 19;
% bias_control = mu;
% slope_control = sigma;
% slope_control(6) = [];
% bias_control(6) = [];
% 
% bias_experimental = muEXP;
% slope_experimental = sigmaEXP;
% 
% % Constants
% alpha = 0.05;
% C = norminv(1 - alpha) - norminv(alpha);   % ~3.2898
% normpdf0 = 1 / sqrt(2 * pi);               % ~0.3989
% 
% % Inputs
% sigma_experimental = normpdf0 * C ./ slope_experimental
% sigma_control = normpdf0 * C ./ slope_control
% 
% % X values for plotting
% x = linspace(-6000, 6000, 1000);
% 
% figure(19); 
% hold on;
% 
% % Plot individual Gaussians for control group (light blue)
% for i = 1:length(bias_control)
%     mu2 = bias_control(i);
%     sigma2 = sigma_control(i);
%     y = (1 / (sigma2 * sqrt(2 * pi))) * exp(-0.5 * ((x - mu2) / sigma2).^2);
%     plot(x, y, 'Color', [0.6 0.8 1], 'LineWidth', 1); % light blue
% end
% 
% % Plot individual Gaussians for experimental group (light red)
% for i = 1:length(bias_experimental)
%     mu3 = bias_experimental(i);
%     sigma3 = sigma_experimental(i);
%     y = (1 / (sigma3 * sqrt(2 * pi))) * exp(-0.5 * ((x - mu3) / sigma3).^2);
%     plot(x, y, 'Color', [1 0.6 0.6], 'LineWidth', 1); % light red
% end
% 
% % Plot group average for control group (dark blue)
% mu_c_avg = mean(bias_control);
% sigma_c_avg = mean(sigma_control);
% y_c_avg = (1 / (sigma_c_avg * sqrt(2 * pi))) * exp(-0.5 * ((x - mu_c_avg) / sigma_c_avg).^2);
% plot(x, y_c_avg, 'b-', 'LineWidth', 2); % dark blue
% 
% % Plot group average for experimental group (dark red)
% mu_e_avg = mean(bias_experimental);
% sigma_e_avg = mean(sigma_experimental);
% y_e_avg = (1 / (sigma_e_avg * sqrt(2 * pi))) * exp(-0.5 * ((x - mu_e_avg) / sigma_e_avg).^2);
% plot(x, y_e_avg, 'r-', 'LineWidth', 2); % dark red
% 
% xlabel('Perturbation Delay (ms)');
% ylabel('Probability Density');
% title('Participant Temporal Acuity Distributions');
% legend({'Control (indiv)', 'Experimental (indiv)', 'Control (avg)', 'Experimental (avg)'});
% grid on;
% 
% %% finding the effect size difference between my two normal curves
% 
% dx = mean(diff(x));  % Step size (should be uniform)
% 
% % Normalize curves so area under each = 1
% y_exp_norm = y_e_avg / sum(y_e_avg * dx);
% y_ctrl_norm = y_c_avg / sum(y_c_avg * dx);
% 
% eps_val = 1e-10;
% y_exp_norm = y_exp_norm + eps_val;
% y_ctrl_norm = y_ctrl_norm + eps_val;
% 
% % Renormalize again (optional but safe)
% y_exp_norm = y_exp_norm / sum(y_exp_norm * dx);
% y_ctrl_norm = y_ctrl_norm / sum(y_ctrl_norm * dx);
% 
% KL_exp_ctrl = sum(y_exp_norm .* log(y_exp_norm ./ y_ctrl_norm));
% 
% w_distance = sum(abs(cumsum(y_exp_norm) - cumsum(y_ctrl_norm))) * mean(diff(x));
% 
% %% Plot normalized normal distributions
% figure(2020)
% plot(x,y_exp_norm)
% hold on
% plot(x,y_ctrl_norm)
% 
% %% Levene's test on the normal distribution curves
% group = [ones(1,length(y_exp_norm)), 2*ones(1,length(y_ctrl_norm))];
% data = [y_exp_norm, y_ctrl_norm];  % e.g., sigma values or bias values
% p = vartestn(data', group', 'TestType', 'LeveneAbsolute', 'Display', 'off');

%% Levene's test on the bias values
group2 = [ones(1,length(mu)), 2*ones(1,length(muEXP))];
data2 = [muEXP, mu];  % e.g., sigma values or bias values
p2 = vartestn(data2', group2', 'TestType', 'LeveneAbsolute', 'Display', 'off')
%% Levene's test on the slope values
group3 = [ones(1,length(sigma)), 2*ones(1,length(sigmaEXP))];
data3 = [sigmaEXP, sigma];  % e.g., sigma values or bias values
p3 = vartestn(data3', group3', 'TestType', 'LeveneAbsolute', 'Display', 'off')

%% Evaluating the model quality using root mean square error
RMSE = sqrt(MSE_control);
RMSE_EXP = sqrt(MSE_experimental);

% Combine data into one vector
data5 = [RMSE, RMSE_EXP];

% Create group labels
groupLabels = [repmat({'Control'}, 1, length(RMSE)), repmat({'Experimental'}, 1, length(RMSE_EXP))];

figure(1005);
boxplot(data5, groupLabels, 'Colors', 'br', 'Widths', 0.5);
set(gca, 'FontSize', 12);
ylabel('RMSE');
title('RMSE Differences Between Groups');
hold on
scatter(ones(1,19), RMSE, 'ko', 'filled', 'jitter','on', 'jitterAmount',0.05)
scatter(2*ones(1,19), RMSE_EXP, 'ko', 'filled', 'jitter','on', 'jitterAmount',0.05)
hold off

%% Levene's test on the RMSE
group6 = [ones(1,length(RMSE)), 2*ones(1,length(RMSE_EXP))];
p6 = vartestn(data5', group6', 'TestType', 'LeveneAbsolute', 'Display', 'off')

[p13, h13] = ranksum(RMSE,RMSE_EXP)

%%
[h100, p100] = swtest(bias)
[h101, p101] = swtest(biasEXP)

[h102, p102] = swtest(Acuity_Score)
[h103, p103] = swtest(Acuity_ScoreEXP)

%% Coefficient of variation (CVs) - defined as half the difference between the upper and lower thresholds divided by the Bias Point (BP)/point of subjective equality (PSE)
CV = [];
CVEXP = [];
Diff = [];
DiffEXP = [];
DiffHalf = [];
DiffHalfEXP = [];

Diff = betas - betas2
DiffEXP = betasEXP - betas2EXP

DiffHalf = Diff / 2
DiffHalfEXP = DiffEXP / 2

CV = DiffHalf ./ mu
CVEXP = DiffHalfEXP ./ muEXP

%% CV data cleaning
minValue = -11;
maxValue = 10;

Keep = (CV >= minValue) & (CV <= maxValue);
KeepEXP = (CVEXP >= minValue) & (CVEXP <= 12);

%filtered CVs
CV = CV(Keep)
CVEXP = CVEXP(KeepEXP)

%% CV data analysis
[h2001, p2001] = ranksum(CV,CVEXP)
[p2002, h2002] = ttest(CV)
[p2003, h2003] = ttest(CVEXP)

groupCV = [ones(1,length(CV)), 2*ones(1,length(CVEXP))];
dataCV = [CVEXP, CV];  % e.g., sigma values or bias values
p2004 = vartestn(dataCV', groupCV', 'TestType', 'LeveneAbsolute', 'Display', 'off')

%% Plotting CVs
% Combine data into one vector
dataCV = [CV, CVEXP];

% Create group labels
groupLabelsCV = [repmat({'Control'}, 1, length(CV)), repmat({'Experimental'}, 1, length(CVEXP))];

% Plot
figure(2001);
boxplot(dataCV, groupLabelsCV, 'Colors', 'br', 'Widths', 0.5);
set(gca, 'FontSize', 12);
ylabel('Coefficient of Variation');
title('CV Differences Between Groups');
hold on
scatter(ones(1,15), CV, 'ko', 'filled', 'jitter','on', 'jitterAmount',0.05)
scatter(2*ones(1,15), CVEXP, 'ko', 'filled', 'jitter','on', 'jitterAmount',0.05)
hold off

%% CHANGING THING UP

CV2 = [];
CVEXP2 = [];

CV2 = Diff ./ mu
CVEXP2 = DiffEXP ./ muEXP

minValue = -50;
maxValue = 50;

Keep2 = (CV2 >= minValue) & (CV2 <= maxValue);
KeepEXP2 = (CVEXP2 >= minValue) & (CVEXP2 <= 12);

%filtered CVs
CV2 = CV2(Keep2)
CVEXP2 = CVEXP2(KeepEXP2)

% Combine data into one vector
dataCV2 = [CV2, CVEXP2];

% Create group labels
groupLabelsCV2 = [repmat({'Control'}, 1, length(CV2)), repmat({'Experimental'}, 1, length(CVEXP2))];

% Plot
figure(2011);
boxplot(dataCV2, groupLabelsCV2, 'Colors', 'br', 'Widths', 0.5);
set(gca, 'FontSize', 12);
ylabel('Coefficient of Variation');
title('CV Differences Between Groups');
hold on
scatter(ones(1,16), CV2, 'ko', 'filled', 'jitter','on', 'jitterAmount',0.05)
scatter(2*ones(1,13), CVEXP2, 'ko', 'filled', 'jitter','on', 'jitterAmount',0.05)
hold off

%% Just Noticable Differences (JNDs) - the difference between the upper (0.75) and lower (0.25) thresholds
JND = [];
JNDEXP = [];

JND = (betas - betas2) / 2
JNDEXP = (betasEXP - betas2EXP) / 2

%% JND data analysis
[h2005, p2005] = ranksum(JND,JNDEXP)
[p2006, h2006] = ttest(JND)
[p2007, h2007] = ttest(JNDEXP)

groupJND = [ones(1,length(JND)), 2*ones(1,length(JNDEXP))];
dataJND = [JNDEXP, JND];  % e.g., sigma values or bias values
p2008 = vartestn(dataJND', groupJND', 'TestType', 'LeveneAbsolute', 'Display', 'off')

%% Plotting CVs
% Combine data into one vector
dataJND = [JND, JNDEXP];

% Create group labels
groupLabelsJND = [repmat({'Control'}, 1, length(JND)), repmat({'Experimental'}, 1, length(JNDEXP))];

% Plot
figure(2009);
boxplot(dataJND, groupLabelsJND, 'Colors', 'br', 'Widths', 0.5);
set(gca, 'FontSize', 12);
ylabel('Participant Just Noticable Difference (ms)');
title('JND Differences Between Groups');
hold on
scatter(ones(1,19), JND, 'ko', 'filled', 'jitter','on', 'jitterAmount',0.05)
scatter(2*ones(1,19), JNDEXP, 'ko', 'filled', 'jitter','on', 'jitterAmount',0.05)
hold off

%%
% Remove NaNs just in case
x1 = JND(~isnan(JND));
x2 = JNDEXP(~isnan(JNDEXP));

% Sample sizes
n1 = length(x1);
n2 = length(x2);

% Means and SDs
m1 = mean(x1);
m2 = mean(x2);
sd1 = std(x1);
sd2 = std(x2);

% Pooled standard deviation
sd_pooled = sqrt(((n1-1)*sd1^2 + (n2-1)*sd2^2) / (n1+n2-2));

% Cohen's d
cohens_d = (m2 - m1) / sd_pooled;

% Hedges' g (small-sample corrected d)
J = 1 - (3 / (4*(n1+n2) - 9));
hedges_g = J * cohens_d;

% Print results
fprintf('Control mean = %.3f, SD = %.3f, n = %d\n', m1, sd1, n1);
fprintf('Experimental mean = %.3f, SD = %.3f, n = %d\n', m2, sd2, n2);
fprintf('Cohen''s d = %.3f\n', cohens_d);
fprintf('Hedges'' g = %.3f\n', hedges_g);