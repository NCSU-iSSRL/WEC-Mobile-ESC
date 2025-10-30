clear;close all; clc;
%% Load data file
load('monthLong_large_contour.mat')
%% Plot Desal Rate
R_combine_method = longSimOutLog{2}.Values;
R_lookup_table_only = longSimOutLog{1}.Values;
R_Valve_fully_open = longSimOutLog{3}.Values;
signals = {R_combine_method, R_lookup_table_only,R_Valve_fully_open};
labels = {'R_{combine method}','R_{lookup table only}', 'R_{valve fully open}'};

fig1 = plotMultiTimeseriesAdaptive(signals, ...
    'Legend', labels, ...
    'YLabel', 'Desalinate Rate (L/Hr)', ...
    'Title', 'Desalination Rate Track', ...
    'FontSize', 25, ...
    'LegendLocation', 'eastoutside','YLim',[],'XLim',[]);
%% Plot Valve Position
V_combine_method = longSimOutLog{7}.Values;
V_lookup_table_only = longSimOutLog{6}.Values;
V_Valve_fully_open = longSimOutLog{5}.Values;
signals = {V_combine_method, V_lookup_table_only,V_Valve_fully_open};
labels = {'V_{combine method}','V_{lookup table only}', 'V_{valve fully open}'};

fig2 = plotMultiTimeseriesAdaptive(signals, ...
    'Legend', labels, ...
    'YLabel', 'Valve Opening', ...
    'Title', 'Valve Position Track', ...
    'FontSize', 25, ...
    'LegendLocation', 'eastoutside','YLim',[0,1.1],'XLim',[]);
%% Plot Total Desalinate Water
Total_combine_method = longSimOutLog{9}.Values;
Total_lookup_table_only = longSimOutLog{10}.Values;
Total_Valve_fully_open = longSimOutLog{11}.Values;
signals = {Total_combine_method, Total_lookup_table_only,Total_Valve_fully_open};
labels = {'Total_{combine method}','Total_{lookup table only}', 'Total_{valve fully open}'};

fig3 = plotMultiTimeseriesAdaptive(signals, ...
    'Legend', labels, ...
    'YLabel', 'Desalinate Water (L)', ...
    'Title', 'Total Desalinated Water', ...
    'FontSize', 35, ...
    'LegendLocation', 'eastoutside','YLim',[],'XLim',[]);
%% Plot Valve Correction
Valve_correction = longSimOutLog{12}.Values;
signals = {Valve_correction};

fig3 = plotMultiTimeseriesAdaptive(signals, ...
    'Legend',{},...
    'YLabel', 'Valve Position Correction', ...
    'Title', 'Valve Position Corrction', ...
    'FontSize', 25, ...
    'LegendLocation', 'eastoutside','YLim',[],'XLim',[]);
%% Function Define


function fig = plotMultiTimeseriesAdaptive(ts_cell, varargin)
% plotMultiTimeseriesAdaptive - Plot multiple timeseries on same axes with auto time units
%
% Syntax: 
%   fig = plotMultiTimeseriesAdaptive(ts_cell)
%   fig = plotMultiTimeseriesAdaptive(ts_cell, Name, Value)
%
% Inputs:
%   ts_cell - Cell array of timeseries objects with time in seconds
%
% Name-Value Pairs:
%   'YLabel'      - Y-axis label (default: 'Data')
%   'Title'       - Plot title (default: 'Timeseries Plot')
%   'FontSize'    - Base font size for labels (default: 12)
%   'TitleSize'   - Title font size (default: 14)
%   'LineWidth'   - Line width (default: 1.5)
%   'FigPosition' - Figure position [x, y, width, height] (default: [100, 100, 1200, 600])
%   'Grid'        - Show grid ('on' or 'off', default: 'on')
%   'Legend'      - Legend labels (cell array, default: auto-generated)
%   'LegendLocation' - Legend location (default: 'best')
%   'LineColors'  - Line colors (Nx3 matrix or empty for default)
%   'LineStyles'  - Line styles (cell array, default: all solid)
%   'YLim'        - Y-axis limits [ymin ymax] (default: auto)
%   'XLim'        - X-axis limits in days [xmin xmax] (default: auto)
%
% Output:
%   fig - Figure handle
%
% Example:
%   fig = plotMultiTimeseriesAdaptive({power, flow, temp}, ...
%       'Legend', {'Power', 'Flow', 'Temperature'}, ...
%       'YLabel', 'Normalized Values', ...
%       'YLim', [0 100], ...
%       'Title', 'System Variables');

% Parse input arguments
p = inputParser;
addRequired(p, 'ts_cell', @iscell);
addParameter(p, 'YLabel', 'Data', @ischar);
addParameter(p, 'Title', 'Timeseries Plot', @ischar);
addParameter(p, 'FontSize', 12, @isnumeric);
addParameter(p, 'TitleSize', 14, @isnumeric);
addParameter(p, 'LineWidth', 1.5, @isnumeric);
addParameter(p, 'FigPosition', [100, 100, 1200, 600], @isnumeric);
addParameter(p, 'Grid', 'on', @ischar);
addParameter(p, 'Legend', {}, @iscell);
addParameter(p, 'LegendLocation', 'best', @ischar);
addParameter(p, 'LineColors', [], @isnumeric);
addParameter(p, 'LineStyles', {}, @iscell);
addParameter(p, 'YLim', [], @isnumeric);  % Added YLim
addParameter(p, 'XLim', [], @isnumeric);  % Added XLim
% In the plotMultiTimeseriesAdaptive function, change the legend section to:



parse(p, ts_cell, varargin{:});

% Extract parameters
ylabel_text = p.Results.YLabel;
title_text = p.Results.Title;
font_size = p.Results.FontSize;
title_size = p.Results.TitleSize;
line_width = p.Results.LineWidth;
fig_pos = p.Results.FigPosition;
grid_opt = p.Results.Grid;
legend_labels = p.Results.Legend;
legend_loc = p.Results.LegendLocation;
line_colors = p.Results.LineColors;
line_styles = p.Results.LineStyles;
y_limits = p.Results.YLim;  % Added
x_limits = p.Results.XLim;  % Added

% Number of signals
n_signals = length(ts_cell);

% Generate default legend if not provided
if isempty(legend_labels)
    legend_labels = arrayfun(@(i) sprintf('Signal %d', i), 1:n_signals, 'UniformOutput', false);
end

% Generate default colors if not provided
if isempty(line_colors)
    line_colors = lines(n_signals);
end

% Generate default line styles if not provided
if isempty(line_styles)
    line_styles = repmat({'-'}, 1, n_signals);
end

% Create figure
fig = figure('Position', fig_pos);
hold on;

% Plot all signals
plot_handles = gobjects(n_signals, 1);
for i = 1:n_signals
    time_days = ts_cell{i}.Time / 86400;
    plot_handles(i) = plot(time_days, ts_cell{i}.Data, ...
        'LineWidth', line_width, ...
        'Color', line_colors(i, :), ...
        'LineStyle', line_styles{i}, ...
        'DisplayName', legend_labels{i});
end

hold off;

% Set labels and title
xlabel('Time (days)', 'FontSize', font_size);
ylabel(ylabel_text, 'FontSize', font_size);
title(title_text, 'FontSize', title_size, 'FontWeight', 'bold');
fontsize(font_size,'points')
grid(grid_opt);

% Set axis limits if provided
if ~isempty(y_limits)
    ylim(y_limits);
end

if ~isempty(x_limits)
    xlim(x_limits);
end

% Add legend
legend(plot_handles, legend_labels, 'Location', legend_loc, 'FontSize', font_size, 'Interpreter', 'tex');

% Add zoom callback to change units
h_zoom = zoom(fig);
set(h_zoom, 'ActionPostCallback', @(obj, evd) updateAxisLabel(evd.Axes, font_size));

% Enable interactive tools
zoom on;
pan on;

end

function updateAxisLabel(ax, font_size)
    xlims = xlim(ax);
    range_days = diff(xlims);
    range_seconds = range_days * 86400;
    
    xticks_days = get(ax, 'XTick');
    
    if range_seconds > 7*86400  % More than 7 days
        xlabel(ax, 'Time (days)', 'FontSize', font_size);
        labels = arrayfun(@(d) sprintf('%.2f', d), xticks_days, 'UniformOutput', false);
        
    elseif range_seconds > 2*86400  % 2-7 days
        xlabel(ax, 'Time (day:hour)', 'FontSize', font_size);
        labels = arrayfun(@(d) sprintf('%dd %dh', floor(d), round(mod(d*24, 24))), ...
                         xticks_days, 'UniformOutput', false);
        
    elseif range_seconds > 3600  % 1 hour to 2 days
        xlabel(ax, 'Time (hour:minute)', 'FontSize', font_size);
        total_hours = xticks_days * 24;
        labels = arrayfun(@(h) sprintf('%dh %dm', floor(h), round(mod(h*60, 60))), ...
                         total_hours, 'UniformOutput', false);
        
    elseif range_seconds > 60  % 1 minute to 1 hour
        xlabel(ax, 'Time (minute:second)', 'FontSize', font_size);
        total_minutes = xticks_days * 1440;
        labels = arrayfun(@(m) sprintf('%dm %ds', floor(m), round(mod(m*60, 60))), ...
                         total_minutes, 'UniformOutput', false);
        
    else  % Less than 1 minute
        xlabel(ax, 'Time (seconds)', 'FontSize', font_size);
        total_seconds = xticks_days * 86400;
        labels = arrayfun(@(s) sprintf('%.2f', s), total_seconds, 'UniformOutput', false);
    end
    
    set(ax, 'XTickLabel', labels);
end