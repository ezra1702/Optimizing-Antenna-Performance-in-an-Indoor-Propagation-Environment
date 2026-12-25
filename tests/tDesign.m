classdef tDesign < matlab.unittest.TestCase
    %TDESIGN Tests of antenna tuning, the reflector and placement search.

    methods (TestClassSetup)
        function addSourceFolder(testCase)
            root = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, "MATLAB")));
        end
    end

    methods (Test)
        function tuningNeverWorsensMatching(testCase)
            [element, report] = tuneElement("dipole", projectConfig(), 10);

            testCase.verifyClass(element, "dipole");
            testCase.verifyLessThanOrEqual(report.worstS11AfterDb, report.worstS11BeforeDb);
        end

        function reflectorRaisesForwardGain(testCase)
            config = projectConfig();
            [element, report] = reflectorAntenna(config, 0.26);
            antenna = antennaData(element, config);
            testCase.verifyGreaterThan(antenna.gain(0, 0), 5);

            % A lone half-wave dipole has about 2.1 dBi.
            testCase.verifyGreaterThan(report.ForwardGain_dBi, 5);
        end

        function searchStaysInsideLimits(testCase)
            config = projectConfig();
            antenna = antennaData([], config);
            start = evaluateDesign(config, antenna, config.txPosition, [0 0]);

            best = optimizePlacement(config, antenna, "wall", 8);

            testCase.verifyGreaterThanOrEqual(best.position, [0.15 0.5 1.5]);
            testCase.verifyLessThanOrEqual(best.position, [0.6 5.5 2.8]);
            testCase.verifyLessThanOrEqual(best.metrics.requiredTxPowerDbm, ...
                start.requiredTxPowerDbm + 1e-9);
        end
    end
end
