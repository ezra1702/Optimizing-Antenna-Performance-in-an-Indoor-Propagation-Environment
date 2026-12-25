classdef tProjectBasics < matlab.unittest.TestCase
    %TPROJECTBASICS Tests for the configuration, grid, reference and metrics.

    methods (TestClassSetup)
        function addSourceFolder(testCase)
            sourceFolder = fullfile(fileparts(fileparts(mfilename("fullpath"))), "MATLAB");
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(sourceFolder));
        end
    end

    methods (Test)
        function gridStaysInsideRoom(testCase)
            config = projectConfig();
            positions = receiverGrid(config);

            testCase.verifySize(positions, [16*12 3]);
            testCase.verifyGreaterThan(min(positions, [], 1), [0 0 0]);
            testCase.verifyLessThan(max(positions, [], 1), config.roomSize);
        end

        function freeSpaceMatchesKnownLoss(testCase)
            % Free-space path loss at 2.45 GHz and 1 m is about 40.23 dB.
            power = freeSpacePower([0 0 0], [1 0 0], 2.45e9, 0);

            testCase.verifyEqual(power, -40.23, "AbsTol", 0.01);
        end

        function doublingDistanceLosesSixDecibels(testCase)
            power = freeSpacePower([0 0 0], [1 0 0; 2 0 0], 2.45e9, 20);

            testCase.verifyEqual(power(1) - power(2), 20*log10(2), "AbsTol", 1e-10);
        end

        function metricsOfKnownValues(testCase)
            config = projectConfig();
            config.powerThresholdDbm = -50;
            config.targetCoveragePercent = 75;
            metrics = coverageMetrics([-40; -45; -55; -60], config);

            testCase.verifyEqual(metrics.coveragePercent, 50);
            % Covering 3 of 4 points needs -55 dBm raised to -50 dBm.
            testCase.verifyEqual(metrics.requiredTxPowerDbm, config.txPowerDbm + 5);
        end

        function uniformPowerKeepsItsMean(testCase)
            metrics = coverageMetrics([-50; -50; -50], projectConfig());

            testCase.verifyEqual(metrics.meanPowerDbm, -50, "AbsTol", 1e-10);
        end
    end
end
