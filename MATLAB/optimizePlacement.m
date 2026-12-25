function best = optimizePlacement(config, antenna, mounting, maxEvaluations)
%OPTIMIZEPLACEMENT Find the antenna position and orientation with BAYESOPT.
%   BEST = OPTIMIZEPLACEMENT(CONFIG, ANTENNA, MOUNTING) minimizes the
%   transmit power needed to reach the target coverage. MOUNTING is:
%     "wall"    - near the wall x = 0, limited azimuth and downtilt
%     "ceiling" - just below the ceiling, anywhere in the central area
%   BEST holds position, orientation and metrics.
%
%   OPTIMIZEPLACEMENT(..., MAXEVALUATIONS) sets the number of trials.

arguments
    config (1,1) struct
    antenna (1,1) struct
    mounting (1,1) string {mustBeMember(mounting, ["wall", "ceiling"])}
    maxEvaluations (1,1) double {mustBeInteger, mustBePositive} = 60
end

len = config.roomSize(1);
wid = config.roomSize(2);
hgt = config.roomSize(3);
if mounting == "wall"
    limits = {[0.15 0.6], [0.5 wid-0.5], [1.5 hgt-0.2], [-60 60], [0 60]};
    start = [config.txPosition 0 0];
else
    limits = {[1 len-1], [1 wid-1], [hgt-0.2 hgt-0.1], [-180 180], [0 90]};
    start = [len/2 wid/2 hgt-0.15 0 45];
end
names = ["x", "y", "z", "azimuth", "downtilt"];
variables = arrayfun(@(k) optimizableVariable(names(k), limits{k}), 1:numel(names));

objective = @(t) evaluateDesign(config, antenna, [t.x t.y t.z], ...
    [t.azimuth t.downtilt]).requiredTxPowerDbm;
results = bayesopt(objective, variables, ...
    MaxObjectiveEvaluations=maxEvaluations, ...
    InitialX=array2table(start, VariableNames=names), ...
    AcquisitionFunctionName="expected-improvement-plus", ...
    IsObjectiveDeterministic=true, ...
    Verbose=0, PlotFcn=[]);

point = bestPoint(results, Criterion="min-observed");
best.position = [point.x point.y point.z];
best.orientation = [point.azimuth point.downtilt];
best.metrics = evaluateDesign(config, antenna, best.position, best.orientation);
end
