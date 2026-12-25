function [curves, required] = linkStudy(config, antenna, position, orientation, txPowerDbm)
%LINKSTUDY Simulink bit error rate at weak and typical receiver positions.
%   [CURVES, REQUIRED] = LINKSTUDY(CONFIG, ANTENNA, POSITION, ORIENTATION,
%   TXPOWERDBM) simulates the link at the receiver with the 5th percentile
%   power and the one with the median power. Receivers are ranked by the power
%   inside the simulated link channel, not over the whole band. CURVES has the bit error rate for
%   each transmit power. REQUIRED is the transmit power for a bit error rate
%   of 1e-3 at each of the two positions (NaN if not reached).

arguments
    config (1,1) struct
    antenna (1,1) struct
    position (1,3) double
    orientation (1,2) double
    txPowerDbm (1,:) double = -48:3:0
end

rays = traceRays(config, position);
link = linkParameters();
subcarriers = link.carrierIndex - link.fftLength/2 - 1;
channel = config;
channel.bandFrequencies = config.frequency + subcarriers*config.sampleRate/link.fftLength;
power = receivedPower(rays, antenna, orientation, channel);
[~, order] = sort(power);
points = order([ceil(0.05*numel(order)) ceil(0.5*numel(order))]);

ber = zeros(numel(txPowerDbm), 2);
required = zeros(1, 2);
for k = 1:2
    taps = channelTaps(rays{points(k)}, antenna, orientation, config);
    ber(:, k) = simulateLink(taps, txPowerDbm, config);
    required(k) = crossing(txPowerDbm, ber(:, k).', 1e-3);
end
curves = table(txPowerDbm(:), ber(:, 1), ber(:, 2), ...
    VariableNames=["TxPower_dBm", "BerWeakPoint", "BerMedianPoint"]);
end

function power = crossing(txPowerDbm, ber, limit)
% First transmit power where the bit error rate falls to the limit.
index = find(ber <= limit, 1);
if isempty(index) || index == 1
    power = NaN;
    return
end
logBer = log10(max(ber(index-1:index), 1e-7));
power = interp1(logBer, txPowerDbm(index-1:index), log10(limit));
end
