# Project Timeline

**Competition:** MathWorks Global Student Challenge 2026, Challenge Project Hub project 206
**Registration and submission deadline:** Friday, 5 March 2027
**Our internal submission target:** Monday, 1 March 2027 (four days of buffer)

This is a working plan. Update it when the scope or dates change.

## Overview

| Phase | Dates | Goal | Exit criterion |
|---|---|---|---|
| 0. Setup | 26 Dec - 3 Jan | Team, tools and repository are ready | Every member can run MATLAB and push a branch |
| 1. Research and feasibility | 4 Jan - 17 Jan | Prove the approach works on a small case | **17 Jan: scope frozen** |
| 2. Baseline | 18 Jan - 31 Jan | Antenna, indoor scene and coverage map run end to end | One script produces a baseline coverage map and metrics |
| 3. Optimization and Simulink | 1 Feb - 14 Feb | Optimized antenna and a working link-level model | Optimized result compared against the baseline |
| 4. Advanced work and validation | 15 Feb - 21 Feb | Novel contribution and checked results | **21 Feb: feature freeze** |
| 5. Documentation and video | 22 Feb - 28 Feb | Submission package is complete | Clean-clone run passes and video is uploaded |
| 6. Submit and buffer | 1 Mar - 5 Mar | Submitted | Submission confirmed |

## Phase 0: Setup (26 Dec - 3 Jan)

- [ ] Confirm every member is an enrolled student and at least 18 years old
- [ ] Choose the team representative (one per entry, receives any prize)
- [ ] Read the [official rules](https://www.mathworks.com/academia/students/competitions/student-challenge/global-student-challenge.html) and register using the form on that page
- [x] Install Antenna Toolbox, Communications Toolbox and DSP System Toolbox (required by Communications Toolbox); RF Toolbox is optional
- [x] Add `LICENSE` (MIT), `.gitignore`, and the folders `data/sample/`, `tests/`
- [x] Keep `MATLAB/` for source code, `Simulink/` for models and `Images/` for figures
- [x] Start the generative AI log (`docs/ai-usage-log.md`): date, tool, task, what was kept, who checked it
- [ ] Assign an owner to each workstream below

## Phase 1: Research and feasibility (4 Jan - 17 Jan)

- [ ] Read the three papers suggested in the project brief and note methods and gaps
- [ ] Choose the frequency band (suggested start: 2.4 GHz)
- [ ] Define the room: size, wall materials, furniture, transmitter area, receiver points
- [ ] Define success metrics (see below)
- [x] Design one antenna element with `design` and check its pattern and matching
- [x] Run a small indoor ray tracing test and record the run time
- [ ] Test `installedAntenna` with a few nearby objects and record memory use and run time
- [ ] Decide which parts use full-wave analysis and which use ray tracing

## Phase 2: Baseline (18 Jan - 31 Jan)

- [ ] Parameterized indoor scene and receiver grid
- [ ] Baseline antenna placed and oriented in the scene
- [ ] Coverage map and metrics for the baseline
- [ ] Main script that runs the whole baseline without code edits
- [ ] Simulink skeleton: transmitter, channel, receiver

## Phase 3: Optimization and Simulink (1 Feb - 14 Feb)

- [ ] Optimize antenna dimensions, orientation and position with Optimization Toolbox
- [ ] Compare at least two antenna types or a small array
- [ ] Feed the channel data from the indoor scene into the Simulink model
- [ ] Measure link performance (BER or EVM) for baseline and optimized antennas

## Phase 4: Advanced work and validation (15 Feb - 21 Feb)

- [ ] Data-based prediction model for other room shapes (Statistics and Machine Learning Toolbox)
- [ ] Sanity checks against free-space path loss and published measurements
- [ ] Sensitivity to wall material, receiver position and frequency
- [ ] Tests in `tests/`

## Phase 5: Documentation and video (22 Feb - 28 Feb)

- [ ] README in English: problem, approach, use of MATLAB, Simulink and generative AI, repository structure, key results, setup and run steps, dependencies
- [ ] Run everything from a fresh clone
- [ ] Video of 3-5 minutes: problem, Simulink demonstration, generative AI demonstration
- [ ] Upload to YouTube with `#GlobalStudentChallenge2026` in the title
- [ ] Make sure the submission repository is public

## Phase 6: Submit (1 Mar - 5 Mar)

- [ ] Submit the repository link and video link with the competition form
- [ ] Do not change the submitted work until judging ends

## Success metrics (to confirm in Phase 1)

| Metric | Why it matters |
|---|---|
| Average received power over the receiver grid | Overall signal strength |
| 5th percentile received power | Worst locations |
| Percentage of area above a chosen power threshold | Coverage |
| Transmit power needed for the target coverage | Supports the project goal of lower booster energy use |
| BER or EVM from Simulink | Effect on the communication link |

## Workstreams and owners

| Workstream | Owner |
|---|---|
| Antenna design and optimization | TBD |
| Indoor scene and propagation | TBD |
| Simulink link model | TBD |
| Validation, documentation and video | TBD |

Team: Jhons Janner Samuel S., Ezra, Muhamad Al Fatih.

## Risks

| Risk | Response |
|---|---|
| Full-wave analysis of a whole room is too large to compute | Use full-wave for the antenna and nearby objects, ray tracing for the room; decide in Phase 1 |
| Simulink looks added on and not part of the solution | Make the link result one of the optimization metrics; start the skeleton in Phase 2 |
| Exams or holidays reduce available time | Note unavailable weeks in Phase 0 and move advanced work first |
| No real measurements to validate against | Compare with theory and published data, and state the limitation |

## AI assistance

This plan was drafted with Claude Code and still needs review by the team.
