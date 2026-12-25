# Feasibility Study

Run `MATLAB/runFeasibility.m` to reproduce the numbers and figures below.

## Setup

- 2.45 GHz, 20 dBm transmit power
- Empty 8 m x 6 m x 3 m room, concrete on all surfaces
- Transmitter at (0.5, 3, 2.5) m, 192 isotropic receivers at 1 m height
- Ray tracing with up to 2 reflections

## Antenna elements

| Element | S11 at 2.45 GHz | Mismatch loss | Peak gain |
|---|---|---|---|
| Half-wave dipole, vertical | -15.2 dB | 0.13 dB | 2.10 dBi |
| Air-substrate patch, facing into the room | -22.3 dB | 0.03 dB | 10.08 dBi |

![S11 of the candidates](../Images/s11_candidates.png)

The patch is matched better at 2.45 GHz but its bandwidth below -10 dB is only
a few tens of MHz. It does not cover the whole 2.4 GHz Wi-Fi band. The dipole
does.

## Coverage

| Antenna | Mean power | 5th percentile | Points at or above -40 dBm | Transmit power for 95 % |
|---|---|---|---|---|
| Isotropic (reference) | -28.4 dBm | -44.6 dBm | 90.6 % | 24.6 dBm |
| Dipole | -29.2 dBm | -43.2 dBm | 92.7 % | 23.3 dBm |
| Patch | -26.0 dBm | -42.7 dBm | 91.7 % | 22.8 dBm |

![Coverage maps](../Images/coverage_feasibility.png)

The patch raises the mean power by about 3 dB over the dipole, but leaves weak
spots beside the transmitter and covers slightly fewer points. Neither element
reaches 95 % coverage at 20 dBm. This is the gap the optimization should close.

## Checks

- With no reflections, ray tracing matches the Friis equation
  (`tests/tPropagation.m`).
- Going from 2 to 3 reflections changes the mean power by 0.1 dB and the 5th
  percentile by about 1 dB. Two reflections are used for now.

## Run time

Tracing the 192 points takes a few seconds with the isotropic or dipole antenna
and about 50 s with the patch. This is fast enough for optimizing position and
orientation. Optimizing the patch dimensions will need fewer points or a stored
antenna pattern.

## Limitations

- The room is empty and uses one material.
- Results are at a single frequency, so multipath fading makes individual points
  sensitive to position. Averaging over the band should be added.
- Receivers are isotropic.
- The room is modeled by ray tracing, not full-wave. The `installedAntenna`
  step of the project brief is not tested yet.
- The room, material and power threshold are provisional.
