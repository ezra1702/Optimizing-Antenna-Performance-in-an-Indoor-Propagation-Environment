%% Feasibility study: antenna elements and indoor ray tracing
% Designs the candidate elements, checks their matching, traces the empty room
% and writes the figures to Images/ and the tables to docs/results/.

setupProject;
config = projectConfig();
rootFolder = fileparts(fileparts(mfilename("fullpath")));
imageFolder = fullfile(rootFolder, "Images");
resultFolder = fullfile(rootFolder, "docs", "results");
if ~isfolder(resultFolder)
    mkdir(resultFolder);
end

candidates = ["dipole", "patch"];
sweep = linspace(2.2e9, 2.7e9, 51);  % 10 MHz steps resolve the patch resonance

%% Antenna design and matching
elements = cell(1, numel(candidates));
s11Sweep = zeros(numel(sweep), numel(candidates));
s11AtDesign = zeros(numel(candidates), 1);
lossDb = zeros(numel(candidates), 1);
peakGainDbi = zeros(numel(candidates), 1);
for k = 1:numel(candidates)
    elements{k} = designCandidate(candidates(k), config.frequency);
    [~, s11Sweep(:, k)] = mismatchLoss(elements{k}, sweep);
    [lossDb(k), s11AtDesign(k)] = mismatchLoss(elements{k}, config.frequency);
    peakGainDbi(k) = max(pattern(elements{k}, config.frequency, -180:5:180, -90:5:90), [], "all");
end
matching = table(candidates.', s11AtDesign, lossDb, peakGainDbi, ...
    VariableNames=["Element", "S11_dB", "MismatchLoss_dB", "PeakGain_dBi"]);
disp(matching)

%% Coverage of the room
names = ["isotropic", candidates];
power = zeros(size(receiverGrid(config), 1), numel(names));
runTimeSeconds = zeros(numel(names), 1);
for k = 1:numel(names)
    timer = tic;
    if k == 1
        power(:, k) = simulateCoverage(config);
    else
        power(:, k) = simulateCoverage(config, elements{k-1}) - lossDb(k-1);
    end
    runTimeSeconds(k) = toc(timer);
end

results = arrayfun(@(k) coverageMetrics(power(:, k), config), 1:numel(names));
coverage = [table(names.', VariableNames="Antenna"), struct2table(results), ...
    table(runTimeSeconds)];
disp(coverage)

%% Sensitivity to the number of reflections
reflectionCounts = (0:3).';
meanPowerDbm = zeros(size(reflectionCounts));
percentile5Dbm = zeros(size(reflectionCounts));
traceSeconds = zeros(size(reflectionCounts));
for k = 1:numel(reflectionCounts)
    trial = config;
    trial.numReflections = reflectionCounts(k);
    timer = tic;
    result = coverageMetrics(simulateCoverage(trial), trial);
    traceSeconds(k) = toc(timer);
    meanPowerDbm(k) = result.meanPowerDbm;
    percentile5Dbm(k) = result.percentile5Dbm;
end
convergence = table(reflectionCounts, meanPowerDbm, percentile5Dbm, traceSeconds);
disp(convergence)

%% Figures and tables
matchingFigure = figure(Theme="light");
plot(sweep/1e9, s11Sweep, LineWidth=1.5);
xline(config.frequency/1e9, "--");
yline(-10, ":");
grid on
xlabel("Frequency (GHz)")
ylabel("S_{11} (dB)")
title("Matching of the candidate elements")
legend(candidates, Location="southeast")
exportgraphics(matchingFigure, fullfile(imageFolder, "s11_candidates.png"), Resolution=150);

grid3 = receiverGrid(config);
xValues = unique(grid3(:, 1));
yValues = unique(grid3(:, 2));
coverageFigure = figure(Theme="light", Position=[100 100 1300 380]);
layout = tiledlayout(coverageFigure, 1, numel(names), TileSpacing="compact");
colorRange = [min(power, [], "all") max(power, [], "all")];
for k = 1:numel(names)
    ax = nexttile(layout);
    imagesc(ax, xValues, yValues, reshape(power(:, k), numel(yValues), numel(xValues)), colorRange);
    hold(ax, "on")
    plot(ax, config.txPosition(1), config.txPosition(2), "r^", MarkerFaceColor="r");
    axis(ax, "xy", "equal", "tight")
    title(ax, names(k))
    xlabel(ax, "x (m)")
    ylabel(ax, "y (m)")
end
bar = colorbar;
bar.Label.String = "Received power (dBm)";
bar.Layout.Tile = "east";
exportgraphics(coverageFigure, fullfile(imageFolder, "coverage_feasibility.png"), Resolution=150);

writetable(matching, fullfile(resultFolder, "matching.csv"));
writetable(coverage, fullfile(resultFolder, "coverage.csv"));
writetable(convergence, fullfile(resultFolder, "reflection_convergence.csv"));
