function modelFile = buildLinkModel()
%BUILDLINKMODEL Create Simulink/indoorLink.slx, a 16-QAM OFDM link.
%   MODELFILE = BUILDLINKMODEL() builds the model from library blocks and
%   saves it. The channel is a FIR filter whose taps come from ray tracing
%   (see CHANNELTAPS and LINKVARIABLES).

config = projectConfig();
link = linkParameters();
model = "indoorLink";
rootFolder = fileparts(fileparts(mfilename("fullpath")));
modelFile = fullfile(rootFolder, "Simulink", model + ".slx");

if bdIsLoaded(model)
    close_system(model, 0);
end
libraries = ["commrandsrc3", "commdigbbndam3", "commofdm", "commchan3", "commsink2"];
arrayfun(@load_system, libraries);
% Rebuilding over an existing file is intended.
previous = warning("off", "Simulink:Engine:MdlFileShadowing");
restoreWarning = onCleanup(@() warning(previous));
new_system(model);

frameTime = link.numSymbols*(link.fftLength + link.cyclicPrefix)/config.sampleRate;

add("commrandsrc3/Bernoulli Binary Generator", "Bits", [30 100 100 140], ...
    "ProbabilityOfZero", "0.5", "SampleTime", num2str(frameTime/link.bitsPerFrame, 17), ...
    "SamplesPerFrame", num2str(link.bitsPerFrame));
add("commdigbbndam3/Rectangular QAM Modulator Baseband", "QAM Modulator", [140 95 220 145], ...
    "M", "16", "InType", "Bit", "PowType", "Average power", "AvgPow", "1");
add("simulink/Math Operations/Reshape", "To grid", [260 100 290 140], ...
    "OutputDimensionality", "Customize", "OutputDimensions", "[52 20]");
add("commofdm/OFDM Modulator", "OFDM Modulator", [330 95 420 145], ...
    "FFTLength", "64", "NumGuardBandCarriers", "[6; 5]", "InsertDCNull", "on", ...
    "CyclicPrefixLength", "16", "NumSymbols", "20");
add("simulink/Math Operations/Gain", "Tx amplitude", [460 100 500 140], "Gain", "txScale");
add("simulink/Discrete/Discrete FIR Filter", "Indoor channel", [540 95 640 145], ...
    "Coefficients", "hTaps", "InputProcessing", "Columns as channels (frame based)");
add("commchan3/AWGN Channel", "Receiver noise", [680 95 750 145], ...
    "NoiseMethod", "Variance", "VarianceSource", "Parameter", "Variance", "noiseVariance");
add("simulink/Math Operations/Gain", "Rx scaling", [790 100 830 140], "Gain", "1/txScale");
add("commofdm/OFDM Demodulator", "OFDM Demodulator", [870 95 960 145], ...
    "FFTLength", "64", "NumGuardBandCarriers", "[6; 5]", "RemoveDCCarrier", "on", ...
    "CyclicPrefixLength", "16", "NumSymbols", "20");
add("simulink/Math Operations/Product", "Equalizer", [1000 100 1040 180], "Inputs", "*/");
add("simulink/Sources/Constant", "Channel estimate", [870 170 960 210], ...
    "Value", "equalizer", "SampleTime", num2str(frameTime, 17), "VectorParams1D", "off");
add("simulink/Math Operations/Reshape", "To column", [1080 120 1110 160], ...
    "OutputDimensionality", "Customize", "OutputDimensions", "[1040 1]");
add("commdigbbndam3/Rectangular QAM Demodulator Baseband", "QAM Demodulator", ...
    [1150 115 1230 165], "M", "16", "OutType", "Bit", "PowType", "Average power", "AvgPow", "1");
add("commsink2/Error Rate Calculation", "Error Rate", [1280 90 1360 150], ...
    "PMode", "Port");
add("simulink/Sinks/To Workspace", "BER result", [1400 105 1470 135], ...
    "VariableName", "berResult", "SaveFormat", "Array");

chain = ["Bits", "QAM Modulator", "To grid", "OFDM Modulator", "Tx amplitude", ...
    "Indoor channel", "Receiver noise", "Rx scaling", "OFDM Demodulator", "Equalizer"];
for k = 1:numel(chain)-1
    add_line(model, chain(k) + "/1", chain(k+1) + "/1", autorouting="on");
end
add_line(model, "Channel estimate/1", "Equalizer/2", autorouting="on");
add_line(model, "Equalizer/1", "To column/1", autorouting="on");
add_line(model, "To column/1", "QAM Demodulator/1", autorouting="on");
add_line(model, "Bits/1", "Error Rate/1", autorouting="on");
add_line(model, "QAM Demodulator/1", "Error Rate/2", autorouting="on");
add_line(model, "Error Rate/1", "BER result/1", autorouting="on");

% Defaults let the model run on its own with an ideal channel.
workspace = get_param(model, "ModelWorkspace");
defaults = linkVariables([0; 0; 0; 0; 1e-3], 0, config);
names = string(fieldnames(defaults));
for k = 1:numel(names)
    assignin(workspace, names(k), defaults.(names(k)));
end
set_param(model, Solver="FixedStepDiscrete", StopTime=num2str(49*frameTime, 17));
save_system(model, modelFile);
close_system(model);

    function add(source, name, position, varargin)
        block = model + "/" + name;
        add_block(source, block, "Position", position, varargin{:});
        % Interpreted execution needs no C compiler.
        parameters = get_param(block, "DialogParameters");
        if isstruct(parameters) && isfield(parameters, "SimulateUsing")
            set_param(block, "SimulateUsing", "Interpreted execution");
        end
    end
end
