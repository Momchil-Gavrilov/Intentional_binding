%% Process the Agency Data
clear
clc
%function [bias] = Agency_Fixed_Psychometric(info_data)
group_data = 'C:\0_School\UC_Davis\Research\Schofield_Lab\Intentional_binding\Raw_data_real\Experimental_Processed\';
% Find the matlab files inside data_dir
subject_files = dir([group_data,'/*.mat']);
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
    passive_index = [];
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
        if strcmp(info.trial_type(i), 'passive_test')
            passive_index = [passive_index, i];
        elseif strcmp(info.trial_type(i), 'active_test')
            active_index = [active_index, i];
        end
    end

    active_index = active_index(11:end);
    passive_index = passive_index(11:end);

    %get perturbation level for each passive test
    for i=1:length(passive_index)
        index = passive_index(i);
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
    betas = [betas, getSlopePC(result,0.75)];
    betas2 = [betas2, getSlopePC(result,0.25)]

    plotOptions.yLabel = 'Proportion of "Move" Responses';
    plotOptions.xLabel = 'Passive Stimulus Delay (ms)';
    figure(1); % !!! Change to l when wanting to print all individually again !!!
    title(['Participant ' ID_num(3:11)]);
    plotPsych(result, plotOptions);
    hold on
end

n_move_avg = mean(n_move_remembered,1);
n_move_avg_vert = n_move_avg';
mat_for_psign_avg = [perturbation_levels, n_move_avg_vert, n_total];
result_avg = psignifit(mat_for_psign_avg, options);
figure(1)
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
stan_dev = std(bias);
fprintf('Standard deviation is %f \n', stan_dev)
figure(l+1);
boxplot(bias)
hold on 
scatter([1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1], bias,'filled');
ylim([-200 200]);
hold off



%% Power analysis
n_needed = sampsizepwr('t',[average_bias stan_dev],[-21.4 24.3],0.90);
fprintf('Number of subjects needed for power of 0.9 is %.0f \n', n_needed)

%plot power analysis
nn = 1:50;
pwr_curve = sampsizepwr('t',[average_bias stan_dev],0,[],nn);

figure;
plot(nn,pwr_curve,'b-',n_needed,0.9,'ro')
title('Power versus Sample Size')
xlabel('Sample Size')
ylabel('Power')

%% Normality Test and determining outliers
bias
% shapiro-wilk
swtest(bias, 0.05)
% outlier determination
bias_outliers = isoutlier(bias,"percentiles", [5 95])

inverted_outliers = ~bias_outliers
bias_experimental = bias.*inverted_outliers

bias_experimental(bias_experimental == 0) = []; 
disp(bias_experimental); 

average_exp_bias = sum(bias_experimental) / 10
std_exp = std(bias_experimental)

%% Significance test and power analysis: using two sample t-test

% copying over the data from control group (manually)
bias_control = [79.4872 -53.6271 -56.1824 -37.8401 30.4797 94.6311 67.7328 -110.1026 -79.5860 -92.3021 3.4225 -10.9063 -139.2496 61.3035 -172.0231 -2.5935 -32.3303];
bias_control_avg = sum(bias_control) / 10
bias_control_std = std(bias_control)

[significance_test, p_value] = ttest2(bias_control, bias_experimental)

% Power Analysis
% Example parameters
delta = 7.6873;          % Expected difference between the means
variance1 = 40.1613;     % Variance of the first group
variance2 = 80.0281;     % Variance of the second group
alpha = 0.05;            % Significance level
power = 0.8;             % Desired power

% Calculate standard deviations from variances
sigma1 = sqrt(variance1);
sigma2 = sqrt(variance2);

Z_alpha = norminv(1 - alpha/2); % Z_{1-alpha/2}
Z_beta = norminv(power);        % Z_{1-beta}

% Calculate the required sample size per group
n = ( (Z_alpha + Z_beta)^2 * (sigma1^2 + sigma2^2) ) / delta^2;

% Display result, rounding up to the next whole number
fprintf('Required sample size per group: %d\n', ceil(n));

% Display the slope (beta) value
fprintf('Slope parameter (beta): %.4f\n', betas);
betas_mean = mean(betas);
fprintf('Slope parameter mean (beta_mean): %.4f\n', betas_mean);

% betasControl = [1490 1616 1404 1799 1470 1571 1385 1839 1475 2045 1839 901 2084 1801 2360 1423 2269 1267 1088]
betasControl = [0.0007 0.0007 0.0008    0.0006    0.0007    0.0007    0.0008    0.0006    0.0008    0.0005    0.0006 0.0012    0.0005    0.0006    0.0004    0.0008    0.0005    0.0008    0.0010]

% Test for significance between the two groups
swtest(betas, 0.05)
swtest(betasControl, 0.05)
[h,p] = ttest(betas(1:18), betasControl(1:18));
fprintf('The p-value for slope differences is: %.10f\n', p)

% Coefficient of Variation
betas_std = std(betas);
CV_beta = (betas_std / betas_mean) * 100;

betasControl_mean = mean(betasControl);
betasControl_std = std(betasControl);
CV_betaControl = (betasControl_std/betasControl_mean) * 100;

% Make a bar graph containing the slope values for each participant
figure(5)
bar(betas, 'FaceColor',[1 0.7 0.7])
hold on
bar(betasControl, 'FaceColor',[0.7 0.7 0.7])
hold on
title('Inverse Slope For Each Participant')
xlabel('Participant')
ylabel('Inverse Slope Value')
y = [];
y = [1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19];
% Plot mean lines for betasControl and betas
plot(y, betasControl_mean, 'LineWidth', 2, 'Color', 'b','Marker', '_', 'MarkerSize', 8); % Mean line for betasControl
plot(y, betas_mean, 'LineWidth', 2, 'Color', 'r','Marker', '_', 'MarkerSize', 8); % Mean line for betas
legend('Experimental','Control','Mean Control')

hold off
% Display the CVs
fprintf('Coefficient of Variation (CV) for the experiemtnal group slopes (beta): %.4f%%\n', CV_beta);
fprintf('Coefficient of Variation (CV) for the control group slopes (betaControl): %.4f%%\n', CV_betaControl);

% Calculate coefficient of Variation for the bias:
exp_bias_CV = (std_exp / average_exp_bias) * -100;
control_bias_CV = (bias_control_std / bias_control_avg) * -100;

% Display the bias CVs
fprintf('Coefficient of Variation (CV) for the experiemtnal group biases: %.4f%%\n', exp_bias_CV);
fprintf('Coefficient of Variation (CV) for the control group biases: %.4f%%\n', control_bias_CV);

% One-tailed t-test


