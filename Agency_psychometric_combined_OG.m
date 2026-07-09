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
    figure(111); % !!! Change to l when wanting to print all individually again !!!
    title(['Participant ' ID_numEXP(3:11)]);
    plotPsych(resultEXP, plotOptions);
    hold on
end

n_move_avgEXP = mean(n_move_rememberedEXP,1);
n_move_avg_vertEXP = n_move_avgEXP';
mat_for_psign_avgEXP = [perturbation_levelsEXP, n_move_avg_vertEXP, n_totalEXP];
result_avgEXP = psignifit(mat_for_psign_avgEXP, options);
figure(111)
plotPsych(result_avgEXP);
hold on

% Change the color of the plotted line to red
hFig = gcf; % Get the current figure
hAxes = gca; % Get the current axes

% Find line objects in axes
lines = findobj(hAxes, 'Type', 'line'); % Find line objects
% plotOptions.yLabel = 'Proportion of Votes for Shorter Active Motion Delay';
% plotOptions.xLabel = 'Passive Motion Sound Delay (ms)';
set(lines(1), 'Color', 'r'); % 
set(lines(2), 'Color', 'r'); % 
set(lines(3), 'Color', 'r'); % 
set(lines(4), 'Color', 'r'); % This changes the color of the bias line
set(lines(5), 'Color', 'r'); % These are the colors of the edge lines
set(lines(6), 'Color', 'r'); % This is the line!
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

for nn = 1:19
    
    set(lines(19*nn +1), 'Color', 'black'); % 
    set(lines(19*nn +2), 'Color', 'black'); %
    set(lines(19*nn +3), 'Color', 'black'); % 
    set(lines(19*nn +4), 'Color', 'black'); % This changes the color of the bias line
    set(lines(19*nn +5), 'Color', 'black'); % These are the colors of the edge lines
    set(lines(19*nn +6), 'Color', 'black'); % This is the line!
    set(lines(19*nn +7), 'Color', 'none'); % 
    set(lines(19*nn +8), 'Color', 'none'); % 
    set(lines(19*nn +9), 'Color', 'none'); % 
    set(lines(19*nn +10), 'Color', 'none'); % 
    set(lines(19*nn +11), 'Color', 'none'); % 
    set(lines(19*nn +12), 'Color', 'none'); % 
    set(lines(19*nn +13), 'Color', 'none'); % 
    set(lines(19*nn +14), 'Color', 'none'); % 
    set(lines(19*nn +15), 'Color', 'none'); % 
    set(lines(19*nn +16), 'Color', 'none'); %
    set(lines(19*nn +17), 'Color', 'none'); % 
    set(lines(19*nn +18), 'Color', 'none'); %
    set(lines(19*nn +19), 'Color', 'none'); % This is where it restarts
    
end
legend([lines(6) lines(6+19)],'mean','participant')

hold off; % Release the hold on the current axes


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

    % Extract the bias - threshold
    bias = [bias, getThreshold(result,0.5)];
    % %Extract the beta parameter (slope)
    % betas = [betas, result.Fit(2)];  % The second parameter is typically the slope in psignifit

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
    figure(22);
    title(['Participant ' ID_num(3:11)]);
    plotPsych(result, plotOptions);
    hold on
end

n_move_avg = mean(n_move_remembered,1);
n_move_avg_vert = n_move_avg';
mat_for_psign_avg = [perturbation_levels, n_move_avg_vert, n_total];
result_avg = psignifit(mat_for_psign_avg, options);
figure(22)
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
set(lines(6), 'Color', 'r'); % This is the line!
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

[h, p] = ttest(bias)
[h2, p2] = ttest(biasEXP)

%% Using all psychometric curve values (biases (mu), slopes (sigma), lapse rate (lambda), and guess rate (gamma))

% muEXP
% sigmaEXP
% gammaEXP
% lambdaEXP
% 
% mu
% sigma
% gamma
% lambda

%% Testing for difference

% swtest(gamma)
% swtest(gammaEXP)
% swtest(lambda)
% swtest(lambdaEXP)
% swtest(sigma)
% swtest(sigmaEXP)
% swtest(mu)
% swtest(muEXP)
% 
% [p, h] = signrank(gamma,gammaEXP)
% [p, h] = signrank(lambda,lambdaEXP)
% [p, h] = signrank(sigma,sigmaEXP)
% [p, h] = signrank(mu,muEXP)

%% looking at the average curves

% AVGmuEXP = result_avgEXP.Fit(1)
% AVGsigmaEXP = result_avgEXP.Fit(2)
% AVGgammaEXP = result_avgEXP.Fit(3)
% AVGlambdaEXP = result_avgEXP.Fit(4)
% 
% AVGmu = result_avg.Fit(1)
% AVGsigma = result_avg.Fit(2)
% AVGgamma = result_avg.Fit(3)
% AVGlambda = result_avg.Fit(4)

