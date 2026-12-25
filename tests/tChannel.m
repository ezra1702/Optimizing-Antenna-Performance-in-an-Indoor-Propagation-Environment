classdef tChannel < matlab.unittest.TestCase
    %TCHANNEL Checks of the channel model against toolbox results and theory.

    methods (TestClassSetup)
        function addSourceFolder(testCase)
            root = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, "MATLAB")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(root, "Simulink")));
        end
    end

    properties (TestParameter)
        placement = struct( ...
            dipole=struct(name="dipole", orientation=[0 0]), ...
            turnedPatch=struct(name="patch", orientation=[25 20]))
    end

    methods (Test)
        function matchesSigstrength(testCase, placement)
            % The fast ray sum must agree with the toolbox signal strength.
            config = projectConfig();
            element = designCandidate(placement.name, config.frequency);
            antenna = antennaData(element, config);
            antenna.efficiency(:) = 1;   % sigstrength ignores mismatch

            response = channelResponse(traceRays(config), antenna, ...
                placement.orientation, config.frequency, config.frequency);
            fast = config.txPowerDbm + 20*log10(abs(response));

            model = propagationModel("raytracing", CoordinateSystem="cartesian", ...
                SurfaceMaterial=config.wallMaterial, MaxNumReflections=config.numReflections);
            % AntennaAngle takes elevation, the opposite sign of downtilt.
            tx = txsite("cartesian", AntennaPosition=config.txPosition.', ...
                TransmitterFrequency=config.frequency, ...
                TransmitterPower=10^((config.txPowerDbm - 30)/10), ...
                AntennaAngle=[placement.orientation(1); -placement.orientation(2)]);
            tx.Antenna = element;
            rx = rxsite("cartesian", AntennaPosition=receiverGrid(config).');
            expected = sigstrength(rx, tx, model, Map=roomModel(config));

            testCase.verifyLessThan(prctile(abs(fast - expected(:)), 99), 0.2);
        end

        function tapsFollowChannelResponse(testCase)
            config = projectConfig();
            antenna = antennaData([], config);
            rays = traceRays(config);
            offsets = (-26:26)*config.sampleRate/64;
            for receiver = [1 50 100 192]
                taps = channelTaps(rays{receiver}, antenna, [0 0], config);
                spectrum = fftshift(fft(taps, 64));
                sampled = spectrum(7:59);
                exact = channelResponse(rays(receiver), antenna, [0 0], ...
                    config.frequency + offsets, config.frequency).';

                errorPower = sum(abs(abs(sampled) - abs(exact)).^2)/sum(abs(exact).^2);
                testCase.verifyLessThan(10*log10(errorPower), -25);
            end
        end

        function simulinkMatchesTheory(testCase)
            % With a flat channel the link must follow the 16-QAM formula.
            % Uses the committed model; simulateLink builds it if missing.
            config = projectConfig();
            amplitude = 1e-4;
            taps = [0; 0; 0; 0; amplitude];
            noise = linkVariables(taps, 0, config).noiseVariance;
            link = linkParameters();
            ebNoDb = 10;
            esNo = 10^(ebNoDb/10)*log2(link.modulationOrder);
            txPower = esNo*link.numDataCarriers*noise/(link.fftLength*amplitude^2);

            ber = simulateLink(taps, 10*log10(txPower) + 30, config);

            testCase.verifyEqual(ber, berawgn(ebNoDb, "qam", 16), "RelTol", 0.25);
        end
    end
end
