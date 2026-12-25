function link = linkParameters()
%LINKPARAMETERS Fixed parameters of the OFDM link in Simulink/indoorLink.slx.
%   LINK = LINKPARAMETERS() returns the frame sizes of the 16-QAM OFDM link.

link.fftLength = 64;
link.guardBands = [6; 5];
link.cyclicPrefix = 16;
link.numDataCarriers = 52;
link.numSymbols = 20;
link.modulationOrder = 16;
link.bitsPerFrame = link.numDataCarriers*link.numSymbols*log2(link.modulationOrder);
% Positions of the data carriers in an fftshifted spectrum.
link.carrierIndex = [7:32 34:59].';
end
