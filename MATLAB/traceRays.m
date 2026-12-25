function rays = traceRays(config, txPosition)
%TRACERAYS Ray paths from one transmitter position to the receiver grid.
%   RAYS = TRACERAYS(CONFIG, TXPOSITION) returns a cell array with one set of
%   comm.Ray objects for each point of RECEIVERGRID(CONFIG). TXPOSITION
%   defaults to CONFIG.txPosition. The rays do not depend on the transmit
%   antenna, so one trace serves every antenna and orientation.

arguments
    config (1,1) struct
    txPosition (1,3) double = config.txPosition
end

model = propagationModel("raytracing", ...
    CoordinateSystem="cartesian", ...
    SurfaceMaterial=config.wallMaterial, ...
    MaxNumReflections=config.numReflections);
transmitter = txsite("cartesian", ...
    AntennaPosition=txPosition.', ...
    TransmitterFrequency=config.frequency);
receivers = rxsite("cartesian", AntennaPosition=receiverGrid(config).');
rays = raytrace(transmitter, receivers, model, Map=roomModel(config));
end
