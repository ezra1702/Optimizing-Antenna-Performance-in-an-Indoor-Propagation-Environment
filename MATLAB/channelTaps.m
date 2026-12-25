function taps = channelTaps(rays, antenna, orientation, config)
%CHANNELTAPS Sampled impulse response of one receiver position.
%   TAPS = CHANNELTAPS(RAYS, ANTENNA, ORIENTATION, CONFIG) converts the rays
%   of one receiver into a complex FIR filter at CONFIG.sampleRate. The first
%   ray arrives at sample 5. |TAPS|^2 is received over transmit power.

arguments
    rays
    antenna (1,1) struct
    orientation (1,2) double
    config (1,1) struct
end

offset = 4;       % samples before the first ray
numTaps = 12;     % shorter than the cyclic prefix
halfWidth = 4;    % samples, half length of the windowed sinc

[amplitude, phase, delay] = rayAmplitudes(rays, antenna, orientation);
efficiency = interp1(antenna.frequencies, antenna.efficiency, config.frequency);
delaySamples = offset + (delay - min(delay))*config.sampleRate;

time = (0:numTaps-1).' - delaySamples;   % taps-by-rays
window = (0.54 + 0.46*cos(pi*time/(halfWidth+1))).*(abs(time) <= halfWidth+1);
pulse = ones(size(time));
nonzero = time ~= 0;
pulse(nonzero) = sin(pi*time(nonzero))./(pi*time(nonzero));
taps = sqrt(efficiency)*((pulse.*window)*(amplitude(:).*exp(-1i*phase(:))));
end
