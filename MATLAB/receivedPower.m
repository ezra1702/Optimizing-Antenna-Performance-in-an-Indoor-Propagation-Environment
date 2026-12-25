function powerDbm = receivedPower(rays, antenna, orientation, config)
%RECEIVEDPOWER Band-averaged received power at each receiver.
%   POWERDBM = RECEIVEDPOWER(RAYS, ANTENNA, ORIENTATION, CONFIG) averages the
%   received power over CONFIG.bandFrequencies, which smooths the multipath
%   fading of a single frequency.

response = channelResponse(rays, antenna, orientation, ...
    config.bandFrequencies, config.frequency);
powerDbm = config.txPowerDbm + 10*log10(mean(abs(response).^2, 2));
end
