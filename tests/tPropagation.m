classdef tPropagation < matlab.unittest.TestCase
    %TPROPAGATION Tests for the room model and the ray tracing setup.

    methods (TestClassSetup)
        function addSourceFolder(testCase)
            sourceFolder = fullfile(fileparts(fileparts(mfilename("fullpath"))), "MATLAB");
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(sourceFolder));
        end
    end

    methods (Test)
        function roomHasConfiguredSize(testCase)
            config = projectConfig();
            room = roomModel(config);

            testCase.verifySize(room.ConnectivityList, [12 3]);
            testCase.verifyEqual(max(room.Points, [], 1), config.roomSize);
        end

        function lineOfSightMatchesFriis(testCase)
            % Without reflections the ray tracer must agree with free space.
            config = projectConfig();
            config.numReflections = 0;

            traced = simulateCoverage(config);
            expected = freeSpacePower(config.txPosition, receiverGrid(config), ...
                config.frequency, config.txPowerDbm);

            testCase.verifyEqual(traced, expected, "AbsTol", 0.05);
        end
    end
end
