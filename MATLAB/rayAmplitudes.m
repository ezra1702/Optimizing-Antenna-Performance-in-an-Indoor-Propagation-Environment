function [amplitude, phase, delay] = rayAmplitudes(rays, antenna, orientation)
%RAYAMPLITUDES Amplitude, phase and delay of each ray including antenna gain.
%   [AMPLITUDE, PHASE, DELAY] = RAYAMPLITUDES(RAYS, ANTENNA, ORIENTATION)
%   applies the gain of ANTENNA (see ANTENNADATA) to the comm.Ray array RAYS.
%   ORIENTATION is [azimuth downtilt] in degrees. Positive downtilt turns the
%   antenna x-axis toward the floor. Mismatch is not included.

azimuthAngle = orientation(1);
downtilt = orientation(2);
rotationZ = [cosd(azimuthAngle) -sind(azimuthAngle) 0; ...
    sind(azimuthAngle) cosd(azimuthAngle) 0; 0 0 1];
rotationY = [cosd(downtilt) 0 sind(downtilt); 0 1 0; -sind(downtilt) 0 cosd(downtilt)];
rotation = rotationZ*rotationY;

departure = [rays.AngleOfDeparture];
direction = [cosd(departure(2,:)).*cosd(departure(1,:)); ...
    cosd(departure(2,:)).*sind(departure(1,:)); ...
    sind(departure(2,:))];
local = rotation.'*direction;
localAzimuth = atan2d(local(2,:), local(1,:));
localElevation = asind(max(-1, min(1, local(3,:))));

gainDbi = antenna.gain(localElevation, localAzimuth);
amplitude = 10.^((gainDbi - [rays.PathLoss])/20);
phase = [rays.PhaseShift];
delay = [rays.PropagationDelay];
end
