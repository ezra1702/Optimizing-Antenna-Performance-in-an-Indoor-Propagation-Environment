function [lossDb, s11Db] = mismatchLoss(element, frequency)
%MISMATCHLOSS Power lost to impedance mismatch at a 50 ohm port.
%   [LOSSDB, S11DB] = MISMATCHLOSS(ELEMENT, FREQUENCY) returns the loss in dB,
%   as a positive number, and the reflection coefficient S11 in dB of the
%   antenna ELEMENT at each FREQUENCY in Hz.

arguments
    element
    frequency (1,:) double {mustBePositive}
end

s = sparameters(element, frequency);
reflection = abs(s.Parameters(:));
s11Db = 20*log10(reflection);
lossDb = -10*log10(1 - reflection.^2);
end
