function room = roomModel(config)
%ROOMMODEL Empty rectangular room as a triangulation for ray tracing.
%   ROOM = ROOMMODEL(CONFIG) returns the floor, ceiling and four walls of a
%   room of size CONFIG.roomSize with one corner at the origin.

arguments
    config (1,1) struct
end

len = config.roomSize(1);
wid = config.roomSize(2);
hgt = config.roomSize(3);

points = [0 0 0; len 0 0; len wid 0; 0 wid 0; ...
    0 0 hgt; len 0 hgt; len wid hgt; 0 wid hgt];
faces = [1 2 3; 1 3 4; ...   % floor
    5 7 6; 5 8 7; ...        % ceiling
    1 6 2; 1 5 6; ...        % wall y = 0
    2 7 3; 2 6 7; ...        % wall x = len
    3 8 4; 3 7 8; ...        % wall y = wid
    4 5 1; 4 8 5];           % wall x = 0
room = triangulation(faces, points);
end
