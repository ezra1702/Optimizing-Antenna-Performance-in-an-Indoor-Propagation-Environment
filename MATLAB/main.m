function results = main(options)
%MAIN Run the whole study: design, optimize, simulate the link and report.
%   MAIN() reproduces every table in docs/results/, every figure in Images/
%   and the model in models/. It takes about half an hour on a laptop.
%
%   MAIN(Quick=true) runs a short version with few optimization trials to
%   check that everything works. It writes to a temporary folder and leaves
%   the committed results untouched.

arguments
    options.Quick (1,1) logical = false
end

setupProject;
config = projectConfig();
rootFolder = fileparts(fileparts(mfilename("fullpath")));
if options.Quick
    outputFolder = tempname;
    trials = 6;
    trainRooms = 10;
    testRooms = 4;
    tuneLimit = 12;
else
    outputFolder = rootFolder;
    trials = 60;
    trainRooms = 150;
    testRooms = 40;
    tuneLimit = 90;
end
resultFolder = fullfile(outputFolder, "docs", "results");
imageFolder = fullfile(outputFolder, "Images");
modelFolder = fullfile(outputFolder, "models");
cellfun(@(f) makeFolder(f), {resultFolder, imageFolder, modelFolder});
previous = rng(1, "twister");
restore = onCleanup(@() rng(previous));

%% 1. Antennas: baseline, tuned elements and dipole with reflector
disp("1/6 Designing antennas")
baselineElement = designCandidate("dipole", config.frequency);
[tunedDipole, dipoleReport] = tuneElement("dipole", config, tuneLimit);
[tunedPatch, patchReport] = tuneElement("patch", config, tuneLimit);
[reflector, reflectorReport] = reflectorAntenna(config);
tuning = struct2table([dipoleReport; patchReport]);
tuning = [table(["dipole"; "patch"], VariableNames="Element") tuning];

names = ["dipole", "patch", "reflector"];
elements = {tunedDipole, tunedPatch, reflector};
antennas = cellfun(@(e) antennaData(e, config), elements);
baselineAntenna = antennaData(baselineElement, config);

%% 2. Placement optimization
disp("2/6 Optimizing position and orientation")
baseline = evaluateDesign(config, baselineAntenna, config.txPosition, [0 0]);
designs = table("baseline dipole", "fixed", config.txPosition, [0 0], ...
    VariableNames=["Antenna", "Mounting", "Position", "Orientation"]);
designs = [designs struct2table(baseline)];
data = {baselineAntenna};
for mounting = ["wall", "ceiling"]
    for k = 1:numel(names)
        fprintf("    %s on the %s\n", names(k), mounting);
        best = optimizePlacement(config, antennas(k), mounting, trials);
        row = table(names(k), mounting, best.position, best.orientation, ...
            VariableNames=["Antenna", "Mounting", "Position", "Orientation"]);
        designs = [designs; row struct2table(best.metrics)]; %#ok<AGROW>
        data{end+1} = antennas(k); %#ok<AGROW>
    end
end
bestWall = pick(designs, "wall");
bestCeiling = pick(designs, "ceiling");
chosen = [1 bestWall bestCeiling];
labels = "baseline";
labels(2) = designs.Antenna(bestWall) + ", wall";
labels(3) = designs.Antenna(bestCeiling) + ", ceiling";

%% 3. Checks on points and materials that the optimizer did not see
disp("3/6 Validating on a finer grid and other materials")
fine = config;
fine.gridSpacing = 0.25;
fine.wallMargin = 0.125;
materials = ["concrete", "plasterboard", "wood", "glass"];
validation = table;
for material = materials
    fine.wallMaterial = material;
    for k = 1:numel(chosen)
        row = chosen(k);
        metrics = evaluateDesign(fine, data{row}, designs.Position(row, :), ...
            designs.Orientation(row, :));
        validation = [validation; table(labels(k), material, ...
            VariableNames=["Design", "Material"]) struct2table(metrics)]; %#ok<AGROW>
    end
end

%% 4. Link simulation in Simulink
disp("4/6 Simulating the link in Simulink")
buildLinkModel();
linkPower = zeros(numel(chosen), 2);
curves = cell(1, numel(chosen));
for k = 1:numel(chosen)
    row = chosen(k);
    [curves{k}, linkPower(k, :)] = linkStudy(config, data{row}, ...
        designs.Position(row, :), designs.Orientation(row, :));
end
link = table(labels.', linkPower(:, 1), linkPower(:, 2), ...
    VariableNames=["Design", "TxPowerWeakPoint_dBm", "TxPowerMedianPoint_dBm"]);

%% 5. Data-based prediction model
disp("5/6 Training the prediction model")
[pathLossModel, prediction] = trainPredictor(config, trainRooms, testRooms);
save(fullfile(modelFolder, "pathLossModel.mat"), "pathLossModel");

%% 6. Tables and figures
disp("6/6 Writing tables and figures")
writetable(tuning, fullfile(resultFolder, "tuning.csv"));
writetable(reflectorReport, fullfile(resultFolder, "reflector_spacing.csv"));
writetable(designs, fullfile(resultFolder, "designs.csv"));
writetable(validation, fullfile(resultFolder, "validation.csv"));
writetable(link, fullfile(resultFolder, "link.csv"));
writetable(prediction, fullfile(resultFolder, "prediction.csv"));
plotCoverage(config, data, designs, chosen, labels, ...
    fullfile(imageFolder, "coverage_optimized.png"));
plotBer(curves, labels, fullfile(imageFolder, "link_ber.png"));

results = struct(tuning=tuning, reflector=reflectorReport, designs=designs, ...
    validation=validation, link=link, prediction=prediction);
disp(designs)
disp(link)
disp(prediction)
end

function makeFolder(folder)
if ~isfolder(folder)
    mkdir(folder);
end
end

function row = pick(designs, mounting)
% Design with the lowest required transmit power for one mounting.
rows = find(designs.Mounting == mounting);
[~, index] = min(designs.requiredTxPowerDbm(rows));
row = rows(index);
end

function plotCoverage(config, data, designs, chosen, labels, file)
receivers = receiverGrid(config);
xValues = unique(receivers(:, 1));
yValues = unique(receivers(:, 2));
power = zeros(size(receivers, 1), numel(chosen));
for k = 1:numel(chosen)
    row = chosen(k);
    [~, power(:, k)] = evaluateDesign(config, data{row}, ...
        designs.Position(row, :), designs.Orientation(row, :));
end
fig = figure(Theme="light", Position=[100 100 1300 380]);
layout = tiledlayout(fig, 1, numel(chosen), TileSpacing="compact");
limits = [min(power, [], "all") max(power, [], "all")];
for k = 1:numel(chosen)
    ax = nexttile(layout);
    imagesc(ax, xValues, yValues, ...
        reshape(power(:, k), numel(yValues), numel(xValues)), limits);
    hold(ax, "on")
    plot(ax, designs.Position(chosen(k), 1), designs.Position(chosen(k), 2), ...
        "r^", MarkerFaceColor="r");
    axis(ax, "xy", "equal", "tight")
    title(ax, labels(k))
    xlabel(ax, "x (m)")
    ylabel(ax, "y (m)")
end
bar = colorbar;
bar.Label.String = "Band-averaged received power (dBm)";
bar.Layout.Tile = "east";
exportgraphics(fig, file, Resolution=150);
end

function plotBer(curves, labels, file)
fig = figure(Theme="light", Position=[100 100 900 420]);
layout = tiledlayout(fig, 1, 2, TileSpacing="compact");
columns = ["BerWeakPoint", "BerMedianPoint"];
titles = ["Weak point (5th percentile)", "Typical point (median)"];
for c = 1:2
    ax = nexttile(layout);
    for k = 1:numel(curves)
        values = curves{k}.(columns(c));
        values(values == 0) = NaN;
        semilogy(ax, curves{k}.TxPower_dBm, values, "o-", LineWidth=1.3);
        hold(ax, "on")
    end
    yline(ax, 1e-3, ":");
    grid(ax, "on")
    ylim(ax, [1e-5 1])
    title(ax, titles(c))
    xlabel(ax, "Transmit power (dBm)")
    ylabel(ax, "Bit error rate")
end
legend(ax, labels, Location="southwest")
exportgraphics(fig, file, Resolution=150);
end
