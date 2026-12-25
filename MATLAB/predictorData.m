function [features, targetDb, friisDbm] = predictorData(config, txPosition)
%PREDICTORDATA Features and ray-traced targets for one room.
%   [FEATURES, TARGETDB, FRIISDBM] = PREDICTORDATA(CONFIG, TXPOSITION) returns
%   one row per receiver. FEATURES is a table of geometry only, FRIISDBM the
%   free-space power and TARGETDB the difference between the band-averaged
%   ray-traced power of an isotropic antenna and FRIISDBM.

isotropic = antennaData([], config);
receivers = receiverGrid(config);
count = size(receivers, 1);
traced = receivedPower(traceRays(config, txPosition), isotropic, [0 0], config);
friisDbm = freeSpacePower(txPosition, receivers, config.frequency, config.txPowerDbm);
targetDb = traced - friisDbm;

offset = receivers - txPosition;
distance = vecnorm(offset, 2, 2);
features = table(distance, log10(distance), abs(offset(:,1)), abs(offset(:,2)), ...
    receivers(:,1)/config.roomSize(1), receivers(:,2)/config.roomSize(2), ...
    repmat(txPosition(2)/config.roomSize(2), count, 1), ...
    repmat(txPosition(3), count, 1), ...
    repmat(config.roomSize(1), count, 1), repmat(config.roomSize(2), count, 1), ...
    repmat(config.roomSize(3), count, 1), ...
    VariableNames=["distance", "logDistance", "alongX", "alongY", "relativeX", ...
    "relativeY", "txRelativeY", "txHeight", "roomLength", "roomWidth", "roomHeight"]);
end
