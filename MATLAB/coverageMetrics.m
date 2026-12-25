function metrics = coverageMetrics(powerDbm, config)
%COVERAGEMETRICS Coverage figures of merit from received power values.
%   METRICS = COVERAGEMETRICS(POWERDBM, CONFIG) returns a structure with:
%     meanPowerDbm       - average received power, averaged in milliwatts
%     percentile5Dbm     - 5th percentile of the received power
%     coveragePercent    - share of points at or above the power threshold
%     requiredTxPowerDbm - transmit power that reaches the target coverage
%
%   POWERDBM holds the received power in dBm at each receiver point, computed
%   with the transmit power CONFIG.txPowerDbm.

arguments
    powerDbm (:,1) double {mustBeNonempty, mustBeNonNan}
    config (1,1) struct
end

metrics.meanPowerDbm = 10*log10(mean(10.^(powerDbm/10)));
metrics.percentile5Dbm = prctile(powerDbm, 5);
metrics.coveragePercent = 100*mean(powerDbm >= config.powerThresholdDbm);

% Received power moves dB for dB with transmit power. The weakest point that
% must still be covered sets the power needed.
sortedPower = sort(powerDbm, "descend");
numCovered = ceil(config.targetCoveragePercent/100*numel(sortedPower));
weakestCovered = sortedPower(numCovered);
metrics.requiredTxPowerDbm = config.txPowerDbm + config.powerThresholdDbm - weakestCovered;
end
