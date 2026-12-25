function [element, report] = tuneElement(name, config, maxEvaluations)
%TUNEELEMENT Tune antenna dimensions for matching across the whole band.
%   [ELEMENT, REPORT] = TUNEELEMENT(NAME, CONFIG) starts from
%   DESIGNCANDIDATE(NAME) and uses FMINIMAX (Optimization Toolbox) to lower
%   the worst reflection coefficient over CONFIG.bandFrequencies. The dipole
%   variables are length and width; the patch variables are length, substrate
%   height and feed offset. REPORT holds the worst S11 before and after.
%
%   TUNEELEMENT(NAME, CONFIG, MAXEVALUATIONS) limits the function count.

arguments
    name (1,1) string {mustBeMember(name, ["dipole", "patch"])}
    config (1,1) struct
    maxEvaluations (1,1) double {mustBePositive} = 120
end

start = designCandidate(name, config.frequency);
band = linspace(config.bandFrequencies(1), config.bandFrequencies(end), 5);

% Variables are scale factors on the initial dimensions.
if name == "dipole"
    lower = [0.85 0.5];
    upper = [1.10 4];
else
    lower = [0.92 1.0 0.5];
    upper = [1.08 6.0 1.8];
end
initial = ones(size(lower));

options = optimoptions("fminimax", Display="off", ...
    MaxFunctionEvaluations=maxEvaluations, FiniteDifferenceStepSize=0.02, ...
    StepTolerance=1e-3);
scales = fminimax(@(x) reflection(resize(name, start, x), band), initial, ...
    [], [], [], [], lower, upper, [], options);

element = resize(name, start, scales);
report.worstS11BeforeDb = 20*log10(max(reflection(start, band)));
report.worstS11AfterDb = 20*log10(max(reflection(element, band)));
if report.worstS11AfterDb > report.worstS11BeforeDb
    element = start;
    report.worstS11AfterDb = report.worstS11BeforeDb;
end
end

function element = resize(name, start, scales)
element = copy(start);
if name == "dipole"
    element.Length = start.Length*scales(1);
    element.Width = start.Width*scales(2);
else
    element.Length = start.Length*scales(1);
    element.Height = start.Height*scales(2);
    element.FeedOffset = start.FeedOffset*scales(3);
end
end

function magnitude = reflection(element, frequencies)
s = sparameters(element, frequencies);
magnitude = abs(s.Parameters(:));
end
