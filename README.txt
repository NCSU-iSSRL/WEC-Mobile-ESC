README — Month-long Simulation with Palau Wave Profile

Overview
This repository runs a month-long simulation driven by a Palau wave profile.
Run the main script and it will load the wave profile from Palau_data_desal.mat and simulate
the system across the full time series (each row = one 30-minute measurement).

Quick Start
1) Open MATLAB and set the repo as your working folder.
2) Ensure Palau_data_desal.mat is on the MATLAB path (e.g., in a data/ folder).
3) Run: run('run_longSimu.m');

Requirements
- MATLAB (recent version recommended).
- No special toolboxes required unless your local modifications add dependencies.


Input Wave Profile Format
run_longSimu.m expects a MAT file named Palau_data_desal.mat that contains a matrix variable
named waveHT with N rows and at least 3 columns:
- Column 1: Wave height (meters)
- Column 3: Wave period (seconds)
- Each row represents a 30-minute wave measurement
(Column 2, if present, is ignored by the simulation.)

Minimal Example to Build waveHT
% Columns: [H, (unused), T]
waveHT = [
    1.2  0  6.0;
    1.0  0  8.0;
    1.8  0  7.0;
    2.1  0  9.0
];
save('Palau_data_desal.mat','waveHT');


Using a New Wave Profile
1) Construct waveHT with the format above (H in column 1, T in column 3, 30-min rows).
2) Overwrite the data file:
   save('Palau_data_desal.mat','waveHT');
3) Re-run the simulation:
   run('run_longSimu.m');

(Alternatively, edit run_longSimu.m to point to a different MAT file that contains waveHT.)

After the simulation, use "plot_monthlong_simu.m" to plot the result.

