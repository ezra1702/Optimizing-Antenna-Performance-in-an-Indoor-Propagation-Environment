function variables = linkVariables(taps, txPowerDbm, config)
%LINKVARIABLES Model workspace values of the link for one channel.
%   VARIABLES = LINKVARIABLES(TAPS, TXPOWERDBM, CONFIG) returns a structure
%   with the channel filter, the one-tap equalizer, the transmit amplitude in
%   sqrt(W) and the receiver noise power in W.

link = linkParameters();
spectrum = fftshift(fft(taps(:), link.fftLength));
boltzmann = 1.380649e-23;
temperature = 290; % K

variables.hTaps = taps(:).';
variables.equalizer = repmat(spectrum(link.carrierIndex), 1, link.numSymbols);
% The OFDM modulator output has power numDataCarriers/fftLength^2 for unit
% symbols, so this gain gives the requested average transmit power.
variables.txScale = sqrt(10^((txPowerDbm - 30)/10)) ...
    *link.fftLength/sqrt(link.numDataCarriers);
variables.noiseVariance = boltzmann*temperature*config.sampleRate ...
    *10^(config.noiseFigureDb/10);
end
