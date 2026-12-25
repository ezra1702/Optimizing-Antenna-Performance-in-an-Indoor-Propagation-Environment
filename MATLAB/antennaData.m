function antenna = antennaData(element, config)
%ANTENNADATA Gain pattern and matching efficiency of a transmit antenna.
%   ANTENNA = ANTENNADATA(ELEMENT, CONFIG) evaluates the Antenna Toolbox
%   object ELEMENT once: its gain pattern at CONFIG.frequency and its
%   mismatch efficiency over CONFIG.bandFrequencies. Use an empty ELEMENT for
%   an isotropic antenna.

arguments
    element
    config (1,1) struct
end

azimuth = -180:2:180;
elevation = -90:2:90;
frequencies = unique([config.bandFrequencies config.frequency]);
if isempty(element)
    gainDbi = zeros(numel(elevation), numel(azimuth));
    efficiency = ones(size(frequencies));
else
    gainDbi = pattern(element, config.frequency, azimuth, elevation);
    [~, s11Db] = mismatchLoss(element, frequencies);
    efficiency = 1 - 10.^(s11Db(:).'/10);
end
antenna.gain = griddedInterpolant({elevation, azimuth}, gainDbi);
antenna.frequencies = frequencies;
antenna.efficiency = efficiency;
end
