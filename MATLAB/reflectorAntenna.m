function [antenna, report] = reflectorAntenna(config, spacingInWavelengths)
%REFLECTORANTENNA Dipole in front of a metal plate, using installedAntenna.
%   [ANTENNA, REPORT] = REFLECTORANTENNA(CONFIG) places a half-wave dipole in
%   front of a 0.3 m square metal plate at several spacings and keeps the
%   spacing with the highest realized gain: forward gain minus the mismatch
%   loss at the worst S11 over the band. ANTENNA is an installedAntenna object
%   that radiates toward +x. REPORT is a table of all spacings.
%
%   REFLECTORANTENNA(CONFIG, SPACINGS) sets the spacings in wavelengths.

arguments
    config (1,1) struct
    spacingInWavelengths (1,:) double {mustBePositive} = 0.22:0.02:0.34
end

wavelength = 299792458/config.frequency;
side = 0.3; % m
points = [0 -side/2 -side/2; 0 side/2 -side/2; 0 side/2 side/2; 0 -side/2 side/2];
% installedAntenna reads the file again later, so it must stay on disk.
rootFolder = fileparts(fileparts(mfilename("fullpath")));
plateFile = char(fullfile(rootFolder, "data", "sample", "reflector_plate.stl"));
if ~isfile(plateFile)
    stlwrite(triangulation([1 2 3; 1 3 4], points), plateFile);
end
plate = platform(FileName=plateFile, Units="m");
plate.UseFileAsMesh = false;
dipoleElement = design(dipole, config.frequency);
band = linspace(config.bandFrequencies(1), config.bandFrequencies(end), 5);

count = numel(spacingInWavelengths);
antennas = cell(1, count);
worstS11Db = zeros(count, 1);
forwardGainDbi = zeros(count, 1);
for k = 1:count
    antennas{k} = installedAntenna(Platform=plate, Element=dipoleElement, ...
        ElementPosition=[spacingInWavelengths(k)*wavelength 0 0]);
    s = sparameters(antennas{k}, band);
    worstS11Db(k) = 20*log10(max(abs(s.Parameters(:))));
    forwardGainDbi(k) = pattern(antennas{k}, config.frequency, 0, 0);
end
realizedGainDbi = forwardGainDbi + 10*log10(1 - 10.^(worstS11Db/10));
report = table(spacingInWavelengths(:), worstS11Db, forwardGainDbi, realizedGainDbi, ...
    VariableNames=["Spacing_wavelengths", "WorstS11_dB", "ForwardGain_dBi", ...
    "RealizedGain_dBi"]);

[~, chosen] = max(realizedGainDbi);
antenna = antennas{chosen};
end
