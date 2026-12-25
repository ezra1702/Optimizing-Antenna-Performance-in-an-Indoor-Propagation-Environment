function powerDbm = simulateCoverage(config, element)
%SIMULATECOVERAGE Ray-traced received power on the receiver grid.
%   POWERDBM = SIMULATECOVERAGE(CONFIG) returns the received power in dBm at
%   each point of RECEIVERGRID(CONFIG) for an isotropic transmit antenna.
%
%   POWERDBM = SIMULATECOVERAGE(CONFIG, ELEMENT) uses the Antenna Toolbox
%   antenna ELEMENT. The loss from impedance mismatch is not included; see
%   MISMATCHLOSS. The receivers are isotropic.

arguments
    config (1,1) struct
    element = []
end

model = propagationModel("raytracing", ...
    CoordinateSystem="cartesian", ...
    SurfaceMaterial=config.wallMaterial, ...
    MaxNumReflections=config.numReflections);

transmitter = txsite("cartesian", ...
    AntennaPosition=config.txPosition.', ...
    TransmitterFrequency=config.frequency, ...
    TransmitterPower=10^((config.txPowerDbm - 30)/10));
if ~isempty(element)
    transmitter.Antenna = element;
end

receivers = rxsite("cartesian", AntennaPosition=receiverGrid(config).');
powerDbm = sigstrength(receivers, transmitter, model, Map=roomModel(config));
powerDbm = powerDbm(:);
end
