function ber = simulateLink(taps, txPowerDbm, config)
%SIMULATELINK Bit error rate of the Simulink link for one channel.
%   BER = SIMULATELINK(TAPS, TXPOWERDBM, CONFIG) runs Simulink/indoorLink.slx
%   with the channel TAPS (see CHANNELTAPS) once for each element of
%   TXPOWERDBM and returns the bit error rates.

arguments
    taps (:,1) double
    txPowerDbm (1,:) double
    config (1,1) struct
end

model = "indoorLink";
rootFolder = fileparts(fileparts(mfilename("fullpath")));
if ~isfile(fullfile(rootFolder, "Simulink", model + ".slx"))
    buildLinkModel();
end
load_system(model);

inputs = repmat(Simulink.SimulationInput(model), 1, numel(txPowerDbm));
for k = 1:numel(txPowerDbm)
    variables = linkVariables(taps, txPowerDbm(k), config);
    names = string(fieldnames(variables));
    for n = 1:numel(names)
        inputs(k) = inputs(k).setVariable(names(n), variables.(names(n)), ...
            Workspace=model);
    end
end
outputs = sim(inputs, ShowProgress="off");

ber = zeros(size(txPowerDbm));
for k = 1:numel(txPowerDbm)
    assert(isempty(outputs(k).ErrorMessage), "indoorLink:simulation", ...
        "%s", outputs(k).ErrorMessage);
    result = outputs(k).berResult;
    ber(k) = result(end, 1);
end
end
