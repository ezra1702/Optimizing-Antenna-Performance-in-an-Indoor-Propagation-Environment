function [metrics, powerDbm] = evaluateDesign(config, antenna, position, orientation)
%EVALUATEDESIGN Coverage metrics of an antenna at a position and orientation.
%   [METRICS, POWERDBM] = EVALUATEDESIGN(CONFIG, ANTENNA, POSITION,
%   ORIENTATION) traces the room from POSITION and returns the metrics of
%   COVERAGEMETRICS and the band-averaged power at each receiver.

arguments
    config (1,1) struct
    antenna (1,1) struct
    position (1,3) double
    orientation (1,2) double
end

powerDbm = receivedPower(traceRays(config, position), antenna, orientation, config);
metrics = coverageMetrics(powerDbm, config);
end
