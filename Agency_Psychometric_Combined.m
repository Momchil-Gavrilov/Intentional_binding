%% Experimental Group - Psychometric Curve
clear; clc; close all;

script_dir = fileparts(matlab.desktop.editor.getActiveFilename);
addpath(genpath(fullfile(script_dir, 'psignifit-master')))
group_dataEXP = fullfile(script_dir, 'Raw_data_real', 'Experimental_Processed\');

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

    % %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Calculate MSE_experimental %%%%%%%%%%%%%%%%%%%%%%%%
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
figPsychExp = figure(1);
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
if nLines >= 1,  set(lines(1),  'Color', 'none'); end % lower asymptote
if nLines >= 2,  set(lines(2),  'Color', 'none'); end % upper asymptote
if nLines >= 3,  set(lines(3),  'Color', 'r', 'LineWidth', 1.75); end % bias line
if nLines >= 4,  set(lines(4),  'Color', 'r', 'LineWidth', 2); end % dashed right section
if nLines >= 5,  set(lines(5),  'Color', 'r', 'LineWidth', 2); end % dashed left section
if nLines >= 6,  set(lines(6),  'Color', 'r', 'LineWidth', 2); end  % fitted curve

% hiding data points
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

% ----- Remaining blocks ----- (all individual participant curves)
nBlocks = floor(nLines / blockSize);

for nnn = 1:(nBlocks-1)
    base = blockSize * nnn;

    set(lines(base+6), 'Color', [0.5 0.5 0.5], 'LineWidth', 0.75); % main curve
    set(lines(base+(1:2)), 'Color', 'none'); % asymptotes
    set(lines(base+(3:5)), 'Color', [0.5 0.5 0.5], 'LineWidth', 0.75); % bias line, dashed ends
    set(lines(base+(7:19)), 'Color', 'none'); % hide data points
end

% ----- Legend -----
if nLines >= 25
    legend([lines(6) lines(25)], 'mean', 'participant');
elseif nLines >= 6
    legend(lines(6), 'mean');
end

title('Experimental Group')

hold off;

%% Control Group - Psychometric Curve

script_dir = fileparts(matlab.desktop.editor.getActiveFilename);
addpath(genpath(fullfile(script_dir, 'psignifit-master')))
group_data = fullfile(script_dir, 'Raw_data_real', 'Control_Processed\');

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
figPsychControl = figure(2);
plotPsych(result_avg);
hold on

% Change the color of the plotted line to red
hFig = gcf; % Get the current figure
hAxes = gca; % Get the current axes

lines = findobj(hAxes, 'Type', 'line'); % Find line objects
% Find line objects in axes
set(lines(1), 'Color', 'none'); % 
set(lines(2), 'Color', 'none'); % 
set(lines(3), 'Color', 'r', 'LineWidth', 1.75); % 
set(lines(4), 'Color', 'r', 'LineWidth', 2); % This changes the color of the bias line
set(lines(5), 'Color', 'r', 'LineWidth', 2); % These are the colors of the edge lines
set(lines(6), 'Color', 'r', 'LineWidth', 2); % This is the line!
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
    set(lines(19*nnn +1), 'Color', 'none'); % 
    set(lines(19*nnn +2), 'Color', 'none'); %
    set(lines(19*nnn +3), 'Color', [0.5 0.5 0.5], 'LineWidth', 0.75); % 
    set(lines(19*nnn +4), 'Color', [0.5 0.5 0.5], 'LineWidth', 0.75); % This changes the color of the bias line
    set(lines(19*nnn +5), 'Color', [0.5 0.5 0.5], 'LineWidth', 0.75); % These are the colors of the edge lines
    set(lines(19*nnn +6), 'Color', [0.5 0.5 0.5], 'LineWidth', 0.75); % This is the line!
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

title('Control Group')

hold off; % Release the hold on the current axes


%% Plotting Psychometric Fits Side-By-Side
figPsychPlots = figure('Name', 'Control vs. Experimental', 'Position', [100 100 1200 450]);

srcFigs = [figPsychControl, figPsychExp]; % left = control, right = experimental
for k = 1:2
    srcAx = get(srcFigs(k), 'CurrentAxes');
    ax = subplot(1, 2, k);
    h = copyobj(srcAx.Children, ax); % copy the curves
    set(ax, 'XLim', srcAx.XLim, 'YLim', srcAx.YLim, 'TickDir', 'out', 'Box', 'off');

    yt = 0:0.1:1; % tick positions (probability)
    yticks(ax, yt);
    % yticklabels(ax, compose('%d', round(yt*100)));
    ax.YAxis.MinorTick = 'on';
    ax.YAxis.MinorTickValues = yt(1:end-1) + diff(yt)/2; % halfway between each major tick

    xt = -600:200:600; % tick positions (tone delay)
    xticks(ax, xt);
    ax.XAxis.MinorTick = 'on';
    ax.XAxis.MinorTickValues = xt(1:end-1) + diff(xt)/2; % halfway between each 200 increment

    xlabel(ax, 'Tone Delay Difference, Second - First Movement (ms)', 'FontSize', 10);
    ylabel(ax, 'Probability of Judging First Tone Delay as Shorter', 'FontSize', 10);
    title(ax, srcAx.Title.String);
    legend(ax, [h(6) h(25)], {'mean', 'participant'}, 'Location', 'southeast');
end


%% Comparing & Plotting the Mean PSEs - From Psychometric Functions

% Combine data into one vector
data = [mu, muEXP];

% Create group labels
groupLabels = [repmat({'Control Group'}, 1, length(mu)), repmat({'Experimental Group'}, 1, length(muEXP))];

% Boxplot
figBias = figure(1000);
boxplot(data, groupLabels, 'Colors', 'br', 'Widths', 0.5, 'Symbol', '');
hold on
scatter(ones(1,19), mu, 'k', 'filled', 'jitter','on', 'jitterAmount',0.05, 'MarkerFaceAlpha', 0.6)
scatter(2*ones(1,19), muEXP, 'k', 'filled', 'jitter','on', 'jitterAmount',0.05, 'MarkerFaceAlpha', 0.6)
yline(0, '--', 'Color', [0.5 0.5 0.5]);
hold off

ylabel('PSE (ms)');
% title('PSE Differences Between Groups');
set(gca, 'FontSize', 12, 'TickDir', 'out', 'Box', 'off');


%% Statistical Tests - PSEs (from boxplot above)

% Bayesian Independent Samples T-Tests - Mean PSE
%   - Done in the attached .R file

% Two-Tailed T-Test - Comparing Mean PSEs to True Zero (0ms)
[h_PSEctrl, p_PSEctrl, ci_PSEctrl, stats_PSEctrl] = ttest(mu, 0)
avg_PSEctrl = mean(mu)

[h_PSEexp, p_PSEexp, ci_PSEexp, stats_PSEexp] = ttest(muEXP, 0)
avg_PSEEXP = mean(muEXP)

% Levene's Test - Variance of PSEs
groupPSE = [ones(1,length(mu)), 2*ones(1,length(muEXP))];
dataPSE = [mu, muEXP];
[pLevenePSE, statsLevenePSE] = vartestn(dataPSE', groupPSE', 'TestType', 'LeveneAbsolute', 'Display', 'off')
sd_control = std(mu)
sd_exp = std(muEXP)


%% Comparing & Plotting the Mean JNDs - From Psychometric Functions

JND = [];
JNDEXP = [];

JND = (betas - betas2) / 2;
JNDEXP = (betasEXP - betas2EXP) / 2;

% ------ Plotting --------
dataJND = [JND, JNDEXP]; % Combine data into one vector
groupLabelsJND = [repmat({'Control Group'}, 1, length(JND)), repmat({'Experimental Group'}, 1, length(JNDEXP))];

figJND = figure(2009);
boxplot(dataJND, groupLabelsJND, 'Colors', 'br', 'Widths', 0.5, 'Symbol', '');
hold on
scatter(ones(1,19), JND, 'ko', 'filled', 'jitter','on', 'jitterAmount',0.05, 'MarkerFaceAlpha', 0.6)
scatter(2*ones(1,19), JNDEXP, 'ko', 'filled', 'jitter','on', 'jitterAmount',0.05, 'MarkerFaceAlpha', 0.6)
hold off

ylabel('JND (ms)');
set(gca, 'FontSize', 12, 'TickDir', 'out', 'Box', 'off');

%% Statistical Tests - JNDs (from boxplot above)
%   - Just Noticeable Difference (JND) - 1/2 the difference between 25% above PSE and 25% below PSE


% Rank-Transformed Bayesian T-Test - Mean PSE
%   - Done in the attached .R file


% ------------ Wilcoxon rank-sum test ---------------
[p_JND, h_JND, stats_JND] = ranksum(JND, JNDEXP)
z  = stats_JND.zval;
r_JND = abs(z) / sqrt(numel(JND) + numel(JNDEXP))
medianJND_ctrl = median(JND)
medianJND_exp = median(JNDEXP)




% --------- Cohen's D ------------
x1 = JND(~isnan(JND)); % Remove NaNs just in case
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

cohens_d = (m2 - m1) / sd_pooled; % Cohen's d

% Hedges' g (small-sample corrected d)
J = 1 - (3 / (4*(n1+n2) - 9));
hedges_g = J * cohens_d;

mean_diff = m1 - m2; 

% Print results
fprintf('Control mean = %.3f, SD = %.3f, n = %d\n', m1, sd1, n1);
fprintf('Experimental mean = %.3f, SD = %.3f, n = %d\n', m2, sd2, n2);
fprintf('Mean difference (ctrl - exp) = %.2f ms\n', mean_diff);
fprintf('Cohen''s d = %.3f\n', cohens_d);
fprintf('Hedges'' g = %.3f\n', hedges_g);





% ------------ Levene's test - JND variance --------------
groupJND = [ones(1,length(JND)), 2*ones(1,length(JNDEXP))];
dataJND = [JND, JNDEXP];  % e.g., sigma values or bias values
[pLeveneJND, statsLeveneJND] = vartestn(dataJND', groupJND', 'TestType', 'LeveneAbsolute', 'Display', 'off')
jnd_sd_control = std(JND)
jnd_sd_exp = std(JNDEXP)