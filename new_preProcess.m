clc; clear all; close all;
load('valve_lookup_results_bigger.mat');
H = [3,2.5,2,1.5,1,0.5]';
T = [6,8,10,12,14]';
[P_values, D_new] = preprocess_PD(H, T, lookup);


function [P_values, D_new] = preprocess_PD(H_grid, T_grid, allResult)
    % Find common D axis
    all_curves = allResult(:);
    D_min = max(cellfun(@(x) min(x(:,1)), all_curves));
    D_max = min(cellfun(@(x) max(x(:,1)), all_curves));
    D_new = linspace(D_min, D_max, 100)'; 
    
    % Pre-interpolate all curves to common D axis
    [nH, nT] = size(allResult);
    P_values = zeros(length(D_new), nH, nT);
    
    for i = 1:nH
        for j = 1:nT
            current_curve = allResult{i,j};
            % Use column 1 for D and column 3 for P
            P_values(:,i,j) = interp1(current_curve(:,1), current_curve(:,2)*3600, D_new, 'linear', 'extrap');
        end
    end
end
function [P_new1, D_new] = fcn(H_new, T_new, H, T, P_values, D_new)
% Define output size
P_new = zeros(size(D_new), 'double');

% Input validation
if H_new < min(H) || H_new > max(H) || T_new < min(T) || T_new > max(T)
    error('New sea state is outside the bounds of existing data');
end

% Find indices using the new function
indices = findNearestStates(H_new, T_new);
if size(indices,1) ~= 1
    H_idx1 = indices(1,1);
    T_idx1 = indices(1,2);
    if size(indices,1) > 1
        H_idx2 = indices(2,1);
        T_idx2 = indices(2,2);
    else
        H_idx2 = H_idx1;
        T_idx2 = T_idx1;
    end
    
    % Extract corner points
    P11 = P_values(:,H_idx1,T_idx1);
    P12 = P_values(:,H_idx1,T_idx2);
    P21 = P_values(:,H_idx2,T_idx1);
    P22 = P_values(:,H_idx2,T_idx2);
    
    % Rest of your original code for weights and interpolation
    w_H = abs([H_new - H(H_idx1), H_new - H(H_idx1), H_new - H(H_idx2), H_new - H(H_idx2)]);
    w_T = abs([T_new - T(T_idx1), T_new - T(T_idx2), T_new - T(T_idx1), T_new - T(T_idx2)]);
    weights = 1 ./ (w_H + w_T);
    weights = weights / sum(weights);
    
    for i = 1:length(D_new)
        P_points = [P11(i); P12(i); P21(i); P22(i)];
        %P_new(i) = sum(weights .* P_points');
        P_new1(i) = interp2(T, H, squeeze(P_values(i,:,:)), T_new, H_new, 'makima');
    end
else
    P_new1 = P_values(:,indices(1),indices(2));
end

end

function indices = findNearestStates(newHeight, newPeriod)
   heights = 3:-0.5:0.5;
   periods = [6 8 10 12 14];
   
   exactHeightMatch = find(heights == newHeight);
   exactPeriodMatch = find(periods == newPeriod);
   
   if ~isempty(exactHeightMatch) && ~isempty(exactPeriodMatch)
       indices = [exactHeightMatch exactPeriodMatch];
   else
       if ~isempty(exactHeightMatch)
           heightIndices = exactHeightMatch;
       else
           [~, heightIdx] = sort(abs(heights - newHeight));
           heightIndices = heightIdx(1:2);
       end
       
       if ~isempty(exactPeriodMatch)
           periodIndices = exactPeriodMatch;
       else
           [~, periodIdx] = sort(abs(periods - newPeriod));
           periodIndices = periodIdx(1:2);
       end
       
       [r, c] = meshgrid(heightIndices, periodIndices);
       indices = [r(:) c(:)];
   end
end
save('interpolation_data_desal.mat', 'P_values', 'D_new', 'H', 'T');