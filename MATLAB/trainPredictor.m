function [model, report] = trainPredictor(config, trainRooms, testRooms)
%TRAINPREDICTOR Data-based power prediction for rectangular rooms.
%   [MODEL, REPORT] = TRAINPREDICTOR(CONFIG, TRAINROOMS, TESTROOMS) traces
%   random rectangular rooms and fits a boosted tree ensemble (Statistics and
%   Machine Learning Toolbox) to the difference from free space. REPORT holds
%   the error on rooms that were not used for training, for free space alone,
%   for free space plus the mean correction, and for the model.

arguments
    config (1,1) struct
    trainRooms (1,1) double {mustBeInteger, mustBePositive} = 150
    testRooms (1,1) double {mustBeInteger, mustBePositive} = 40
end

previous = rng(1, "twister");
restore = onCleanup(@() rng(previous));

config.gridSpacing = 0.75;
[trainFeatures, trainTarget] = sampleRooms(config, trainRooms);
[testFeatures, testTarget] = sampleRooms(config, testRooms);

model = compact(fitrensemble(trainFeatures, trainTarget, Method="LSBoost", ...
    NumLearningCycles=300, LearnRate=0.05, ...
    Learners=templateTree(MaxNumSplits=40, MinLeafSize=10)));

rmse = @(errorDb) sqrt(mean(errorDb.^2));
report = table(rmse(testTarget), rmse(testTarget - mean(trainTarget)), ...
    rmse(testTarget - predict(model, testFeatures)), ...
    height(trainFeatures), height(testFeatures), ...
    VariableNames=["FriisRmse_dB", "MeanCorrectionRmse_dB", "ModelRmse_dB", ...
    "TrainingPoints", "TestPoints"]);
end

function [features, target] = sampleRooms(config, count)
features = cell(count, 1);
target = cell(count, 1);
for k = 1:count
    room = config;
    room.roomSize = [5 + 5*rand, 4 + 4*rand, 2.7 + 0.8*rand];
    txPosition = [0.5, 0.5 + (room.roomSize(2) - 1)*rand, ...
        1.5 + (room.roomSize(3) - 1.7)*rand];
    [features{k}, target{k}] = predictorData(room, txPosition);
end
features = vertcat(features{:});
target = vertcat(target{:});
end
