
clc

% =========================================================================
% Generic Mid-Sized District V2G Simulation Model
% Synthetic Grid Benchmark for Duck Curve Mitigation Analysis
% =========================================================================
clear; clc;

% --- 1. Scalable Grid Parameters ---
peak_demand_MW  = 100;  % Base peak evening demand (MW)
solar_peak_MW   = 45;   % Installed solar capacity peak (MW)

% --- 2. EV Fleet & V2G Parameters ---
num_evs          = 5000;  % Number of EVs in the district
charger_power_kW = 11;    % 11 kW Level-2 Bidirectional Charger
participation    = 0.60;  % 60% plug-in participation during peaks

% Dynamic calculation of maximum available V2G power (MW)
max_v2g_MW = (num_evs * charger_power_kW / 1000) * participation; % 33 MW

% --- 3. Time Vector (24 Hours) ---
t = 0:0.1:24; 

% --- 4. Normalized Load Profiles ---
% Base Load Profile (MW)
base_load = (0.6 * peak_demand_MW) + ...
            (0.1 * peak_demand_MW * sin(pi*(t-8)/12)) + ...
            (0.3 * peak_demand_MW * exp(-((t-19)/2.5).^2));

% Solar Generation Profile (MW)
solar_gen = solar_peak_MW * exp(-((t-13)/3).^2);
solar_gen(solar_gen < 1) = 0; % No output at night

% Net Load without V2G (The Duck Curve)
net_load_no_v2g = base_load - solar_gen;

% --- 5. V2G Dispatch Logic ---
% Midday Charging Strategy (Absorbing excess solar)
ev_charge = (max_v2g_MW * 0.55) * exp(-((t-13)/2.5).^2); 

% Evening Discharging Strategy (Peak Shaving)
ev_discharge = (max_v2g_MW * 0.75) * exp(-((t-19)/1.5).^2); 

% Net Load WITH V2G Active
net_load_v2g = net_load_no_v2g + ev_charge - ev_discharge;

% =========================================================================
% High-Resolution Dark Theme Visualization
% =========================================================================
figure('Name', 'V2G Generic Grid Benchmark', 'Color', 'k', 'Position', [100 100 950 520]);
hold on; set(gca, 'Color', 'k', 'XColor', 'w', 'YColor', 'w', 'GridColor', [0.25 0.25 0.25]);

% Plot Traces
plot(t, base_load, '--w', 'LineWidth', 1.5);
hSolar = area(t, solar_gen, 'FaceColor', [1 0.8 0.2], 'EdgeColor', 'none'); alpha(hSolar, 0.35);
plot(t, net_load_no_v2g, 'r', 'LineWidth', 1.5);
plot(t, ev_charge, ':g', 'LineWidth', 1.5);
plot(t, net_load_v2g, 'c', 'LineWidth', 1.5);

% Labels & Formatting
title({'Vehicle-to-Grid (V2G) Impact on Mid-Sized Urban Grid Benchmark'});
xlabel('Time of Day (Hours)', 'Color', 'w', 'FontSize', 10);
ylabel('Power (MW)', 'Color', 'w', 'FontSize', 10);

legend({'Base Grid Demand', 'Solar Generation', 'Duck Curve (No V2G)', ...
        'EV Charge (Midday)', 'Mitigated Net Load'}, ...
        'TextColor', 'w', 'Color', [0.12 0.12 0.12], 'Location', 'northwest');

xlim([0 24]); ylim([0 peak_demand_MW+30]); grid on; xticks(0:2:24);

% Annotations
[max_no_v2g, idx1] = max(net_load_no_v2g);
[max_v2g, idx2]    = max(net_load_v2g);
text(t(idx1)-2.5, max_no_v2g+5, ['Peak w/o V2G: ' num2str(round(max_no_v2g,1)) ' MW'], 'Color', 'r', 'FontWeight', 'bold');
text(t(idx2)-0.8, max_v2g-9, ['Peak w/ V2G: ' num2str(round(max_v2g,1)) ' MW'], 'Color', 'c', 'FontWeight', 'bold');