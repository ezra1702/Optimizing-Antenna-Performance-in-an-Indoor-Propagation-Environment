function powerDbm = freeSpacePower(txPosition, rxPositions, frequency, txPowerDbm, gainsDbi)
%FREESPACEPOWER Received power in free space from the Friis equation.
%   POWERDBM = FREESPACEPOWER(TXPOSITION, RXPOSITIONS, FREQUENCY, TXPOWERDBM)
%   returns the received power in dBm at each row of RXPOSITIONS for
%   isotropic antennas. Positions are in meters and FREQUENCY is in Hz.
%
%   POWERDBM = FREESPACEPOWER(..., GAINSDBI) adds the sum of the transmit and
%   receive antenna gains, GAINSDBI, in dBi.
%
%   The result is a reference for checking simulations. It ignores walls,
%   reflections and antenna patterns, and holds only in the far field.

arguments
    txPosition (1,3) double
    rxPositions (:,3) double
    frequency (1,1) double {mustBePositive}
    txPowerDbm (1,1) double
    gainsDbi (1,1) double = 0
end

speedOfLight = 299792458; % m/s
wavelength = speedOfLight/frequency;
distance = vecnorm(rxPositions - txPosition, 2, 2);
pathLossDb = 20*log10(4*pi*distance/wavelength);
powerDbm = txPowerDbm + gainsDbi - pathLossDb;
end
