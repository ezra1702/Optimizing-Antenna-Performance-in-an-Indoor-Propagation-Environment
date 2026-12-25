function element = designCandidate(name, frequency)
%DESIGNCANDIDATE Candidate antenna element, designed and oriented for the room.
%   ELEMENT = DESIGNCANDIDATE(NAME, FREQUENCY) designs the element NAME for
%   FREQUENCY in Hz with the Antenna Toolbox design function. NAME is:
%     "dipole" - vertical half-wave dipole, similar to a router antenna
%     "patch"  - air-substrate patch turned to radiate along +x, for mounting
%                near the wall at x = 0

arguments
    name (1,1) string {mustBeMember(name, ["dipole", "patch"])}
    frequency (1,1) double {mustBePositive}
end

switch name
    case "dipole"
        element = design(dipole, frequency);
    case "patch"
        element = design(patchMicrostrip, frequency);
        element.TiltAxis = [0 1 0];
        element.Tilt = 90;
end
end
