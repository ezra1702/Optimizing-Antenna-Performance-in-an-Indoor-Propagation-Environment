function config = projectConfig()
%PROJECTCONFIG Provisional parameters of the indoor scenario.
%   CONFIG = PROJECTCONFIG() returns a structure with the parameters used by
%   the project scripts. The values are starting points for the feasibility
%   study and are not yet fixed by the team.

config.frequency = 2.45e9;           % Hz
config.roomSize = [8 6 3];           % [length width height] in m
config.bandFrequencies = linspace(2.412e9, 2.472e9, 7); % Hz, Wi-Fi channels
config.sampleRate = 20e6;            % Hz, link bandwidth
config.noiseFigureDb = 7;            % dB, receiver noise figure
config.txPosition = [0.5 3 2.5];     % m, near the middle of one short wall
config.rxHeight = 1.0;               % m
config.wallMaterial = "concrete";    % walls, floor and ceiling
config.numReflections = 2;           % reflections traced per ray
config.gridSpacing = 0.5;            % m
config.wallMargin = 0.25;            % m, distance from grid to walls
config.txPowerDbm = 20;              % dBm
config.powerThresholdDbm = -40;      % dBm, to be tuned after the first runs
config.targetCoveragePercent = 95;   % percent of receiver points
end
