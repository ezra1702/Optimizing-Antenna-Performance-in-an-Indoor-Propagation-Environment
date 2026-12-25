function response = channelResponse(rays, antenna, orientation, frequencies, carrier)
%CHANNELRESPONSE Complex channel gain at each receiver and frequency.
%   RESPONSE = CHANNELRESPONSE(RAYS, ANTENNA, ORIENTATION, FREQUENCIES,
%   CARRIER) sums the rays of each cell of RAYS (see TRACERAYS), traced at
%   the frequency CARRIER. RESPONSE has one row per receiver and one column
%   per element of FREQUENCIES. |RESPONSE|^2 is received over transmit power.

arguments
    rays cell
    antenna (1,1) struct
    orientation (1,2) double
    frequencies (1,:) double
    carrier (1,1) double
end

efficiency = interp1(antenna.frequencies, antenna.efficiency, frequencies, ...
    "linear", "extrap");
efficiency = max(efficiency, 0);
response = zeros(numel(rays), numel(frequencies));
for k = 1:numel(rays)
    [amplitude, phase, delay] = rayAmplitudes(rays{k}, antenna, orientation);
    rotation = exp(-1i*(phase(:) + 2*pi*delay(:)*(frequencies - carrier)));
    response(k, :) = (amplitude*rotation).*sqrt(efficiency);
end
end
