# Video Script

Target length 4 minutes. Videos longer than 6 minutes are not judged. Put `#GlobalStudentChallenge2026` in the title and upload to YouTube.

The rules require three things: an introduction to the problem, a demonstration of how Simulink was used, and a demonstration of how generative AI was used.

Numbers come from `docs/results/`. Items in `[brackets]` are still waiting for the final run.

| Time | On screen | Narration |
|---|---|---|
| 0:00-0:35 | A real room with a router; a phone showing weak Wi-Fi in one corner | "A router that works well on paper can leave dead spots indoors. Walls reflect the signal, and the usual fix is more power or a booster. We asked: which antenna, where, and pointing which way, needs the least power to serve 95 % of a room?" |
| 0:35-1:05 | Challenge project 206 page, then the six-step approach from the README | "We design antennas, ray trace the room, optimize the placement, and test the result on a real modulation scheme in Simulink." |
| 1:05-1:50 | `tuning.csv`; the dipole with plate | "We tuned the elements across the Wi-Fi band. The patch went from minus 4 to minus 16 decibels of reflection at its worst frequency. A metal plate behind a dipole raises its forward gain to [gain] dBi." |
| 1:50-2:25 | `coverage_optimized.png`, baseline beside the best designs | "Optimizing position and orientation cuts the transmit power needed for 95 % coverage from about 17 to about 12 dBm. We check this on a finer grid and with other wall materials." |
| 2:25-3:10 | Open `indoorLink.slx`, run it, then `link_ber.png` | "This Simulink model sends 16-QAM OFDM through the ray-traced channel. At the weak point, the optimized design reaches a bit error rate of one in a thousand with [difference] dB less power. With a flat channel the model matches theory." |
| 3:10-3:45 | Screen recording of Claude Code with the MATLAB MCP Server running a test, fixing an error | "We used generative AI to write code, run MATLAB and find errors. We did not take its output on trust: tests compare the model with the Friis equation, with toolbox results and with theory, and we reviewed the work." |
| 3:45-4:10 | Limitations slide, repository link | "Our rooms are empty and we have not measured a real one yet. That is the next step. All code is open in our repository." |

## Before recording

- [ ] Every speaker can explain the part they present
- [ ] The review column of `docs/ai-usage-log.md` is filled in truthfully
- [ ] Numbers on screen match `docs/results/`
- [ ] Simulink and generative AI are both shown working, not only mentioned
