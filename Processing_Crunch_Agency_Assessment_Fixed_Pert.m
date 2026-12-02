function [dat,info] = Processing_Crunch_Agency_Assessment_Fixed_Pert(data_dir,save_dir)
% crunch the data from raw data generated from Kinarm
%%%%%%%%%%%%%%%%%%%% input %%%%%%%%%%%%%%%%%%%%
%%% data_dir: directory for raw data
%%% save_dir: directory for saving crunched data
%%%%%%%%%%%%%%%%%%%% Output %%%%%%%%%%%%%%%%%%%%
%%% dat: crunched data for each trial (from the very beginning to the end
%%%      of the trial) which contains all events happened during the trial
%%% info: trimmed data for each trial (from reach start target to reach end
%%%       target) and useful information for all trials

info.base_dir = data_dir;
tic,
Count=0;
d=dir([data_dir,'\*.zip']);
list_SubjectID={};
list_time={};
list_name={};

for k=1:length(d)
    if d(k).isdir==0
        Count=Count+1;
        list_SubjectID{Count,1}=d(k).name(1:9);
        list_name{Count,1}=d(k).name;
        list_date{Count,1}=d(k).name(11:20);
        list_time{Count,1}=d(k).name(22:29);
    end
end
UnqieSubjects=unique(list_SubjectID);
C={'S_'};
ModifiedSubjects=strcat(save_dir,'/',C,UnqieSubjects);
break_trials=[];
trial_number = 1;

% Setting the threshold for determining good trials
ub_movement_duration = 1200;
lb_movement_duration = 100;
ub_peak_vel = 0.6;
lb_peak_vel = 0.15;

for k=1:length(list_name)
    % Load zip data
    data = zip_load(fullfile(data_dir, list_name{k}));
%     cd(info.base_dir)
%     data=zip_load([d(k).name]);
    % Add hand velocity, acceleration and commanded forces to the data structure
    data = KINARM_add_torques(KINARM_add_hand_kinematics(data));
    % Filter the data
    filtered_data = filter_double_pass(data, 'enhanced', 'fc', 10);
    filtered_kinematics = filtered_data.c3d;
    % Data to be saved (Which can be changed to include more data fields if we need)
    Save_list = {'Right_HandX','Right_HandY','Right_HandXVel','Right_HandYVel','Right_HandXAcc','Right_HandYAcc'...
        ,'Right_FS_ForceX','Right_FS_ForceY','Right_FS_ForceZ','Right_Hand_ForceCMD_X','Right_Hand_ForceCMD_Y'...
        ,'Left_HandX','Left_HandY','Left_HandXVel','Left_HandYVel','Left_HandXAcc','Left_HandYAcc'...
        ,'Left_FS_ForceX','Left_FS_ForceY','Left_FS_ForceZ','Left_Hand_ForceCMD_X','Left_Hand_ForceCMD_Y'...
        ,'EVENTS','LOAD_TABLE','TARGET_TABLE','TRIAL','TP_TABLE','choice','decision_time','Z','movement_duration'};
    fieldnames_all = fieldnames(filtered_kinematics);
    rm_field = fieldnames_all(~ismember(fieldnames_all, Save_list));
    kinematics = rmfield(filtered_kinematics,rm_field);

    for trial_idx = 1:size(kinematics,2)
        Current_Kinematics=kinematics(trial_idx);
        break_status=Current_Kinematics.TP_TABLE.IS_BREAK(Current_Kinematics.TRIAL.TP);
        if (break_status)==0
            task_reset = strfind(Current_Kinematics.EVENTS.LABELS,'TASK_RESET');
            is_task_reset = task_reset(find(cellfun(@any,task_reset)));
            if ~isempty(is_task_reset)
                continue;
            end
            % start target position
            xpos_start_target = Current_Kinematics.TARGET_TABLE.X(Current_Kinematics.TP_TABLE.START_TARGET(Current_Kinematics.TRIAL.TP));
            ypos_start_target = Current_Kinematics.TARGET_TABLE.Y(Current_Kinematics.TP_TABLE.START_TARGET(Current_Kinematics.TRIAL.TP));
            % end target position
            xpos_end_target = Current_Kinematics.TARGET_TABLE.X(Current_Kinematics.TP_TABLE.END_TARGET(Current_Kinematics.TRIAL.TP));
            ypos_end_target = Current_Kinematics.TARGET_TABLE.Y(Current_Kinematics.TP_TABLE.END_TARGET(Current_Kinematics.TRIAL.TP));
            Event_Times=Current_Kinematics.EVENTS.TIMES;
            % index when the end target is shown
            trial_start=strfind(Current_Kinematics.EVENTS.LABELS,'E_SHOW_END_TARGET');
            trial_start_NDX=floor(Event_Times(find(cellfun(@any,trial_start)))*1000);
            Start_Idx=trial_start_NDX(end);
            % index when the trial is ended
            Finish=strfind(Current_Kinematics.EVENTS.LABELS,'E_REACH_TARGET');
            Finish_Idx=floor(Event_Times(find(cellfun(@any,Finish)))*1000);
            % All trials should be trimmed from Start_Idx to Finish_Idx for
            % analysis
            if ~isempty(Start_Idx) && ~isempty(Finish_Idx)

                block_num = Current_Kinematics.TP_TABLE.BLOCK_NUM(Current_Kinematics.TRIAL.TP);
                is_active = Current_Kinematics.TP_TABLE.IS_ACTIVE(Current_Kinematics.TRIAL.TP);
                movement_duration = Current_Kinematics.movement_duration(Finish_Idx);
                decision_time = Current_Kinematics.decision_time(end);
                choice = Current_Kinematics.choice(end);
                Z = Current_Kinematics.TP_TABLE.PERTURBATION(Current_Kinematics.TRIAL.TP);

                % Determine the trial type
                if block_num == 1 && is_active == 1
                    info.trial_type{trial_number,1} = 'active_practice';
                elseif block_num == 1 && is_active == 0
                    info.trial_type{trial_number,1} = 'passive_practice';
                elseif block_num > 1 && is_active == 1
                    info.trial_type{trial_number,1} = 'active_test';
                elseif block_num > 1 && is_active == 0
                    info.trial_type{trial_number,1} = 'passive_test';
                end
                % Trim data from movement onset to offset and save useful
                % variables
                Right_HandX = Current_Kinematics.Right_HandX(Start_Idx:Finish_Idx);
                Right_HandY = Current_Kinematics.Right_HandY(Start_Idx:Finish_Idx);
                Right_HandYVel=Current_Kinematics.Right_HandYVel(Start_Idx:Finish_Idx);
                Right_HandXVel=Current_Kinematics.Right_HandXVel(Start_Idx:Finish_Idx);
                Right_HandVel = sqrt(Right_HandXVel.^2+Right_HandYVel.^2);

                if (movement_duration <= ub_movement_duration && movement_duration >= lb_movement_duration)
                    is_good_movement_duration = 1;
                else
                    is_good_movement_duration = 0;
                end

                % Save the trimmed data and useful info into 'info'
                info.start_target_pos(trial_number,:) = [xpos_start_target ypos_start_target];
                info.end_target_pos(trial_number,:) = [xpos_end_target ypos_end_target];
                info.is_active(trial_number,1) = is_active;
                info.block_num(trial_number,1) = block_num;
                info.movement_duration(trial_number,1) = movement_duration;
                info.decision_time(trial_number,1) = decision_time;
                info.choice(trial_number,1) = choice;
                info.Z(trial_number,1) = Z;
                info.is_good_movement_duration(trial_number,1) = is_good_movement_duration;
                info.Right_HandX{trial_number,1} = Right_HandX;
                info.Right_HandY{trial_number,1} = Right_HandY;
                info.Right_HandYVel{trial_number,1} = Right_HandYVel;
                info.Right_HandXVel{trial_number,1} = Right_HandXVel;
                info.Right_HandVel{trial_number,1} = Right_HandVel;
                % Save the raw data into 'dat'
                % 'dat' contains everything recorded for the trials
                % always refer to 'dat' if trimmed 'info' does not seem
                % right.
                dat{trial_number,1} = Current_Kinematics;
            end
            %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        else
            break_trials=[break_trials; trial_number];
            info.break_trials=break_trials;
        end
        trial_number = trial_number + 1;
    end
end
save(ModifiedSubjects{1},'dat','info');
end

