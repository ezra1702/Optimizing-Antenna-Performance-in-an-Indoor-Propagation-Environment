function positions = receiverGrid(config)
%RECEIVERGRID Receiver positions on a horizontal grid inside the room.
%   POSITIONS = RECEIVERGRID(CONFIG) returns an N-by-3 matrix of receiver
%   positions in meters. CONFIG is a structure as returned by PROJECTCONFIG.

xValues = config.wallMargin:config.gridSpacing:(config.roomSize(1) - config.wallMargin);
yValues = config.wallMargin:config.gridSpacing:(config.roomSize(2) - config.wallMargin);
[x, y] = meshgrid(xValues, yValues);
z = repmat(config.rxHeight, numel(x), 1);
positions = [x(:) y(:) z];
end
