# 📡 Optimizing Antenna Performance in an Indoor Propagation Environment

### Indoor Antenna Design and Placement Using MATLAB & Simulink

<div align="center">

![Competition](https://img.shields.io/badge/Competition-MathWorks%20Global%20Student%20Challenge%202026-blue)
![Category](https://img.shields.io/badge/Category-Wireless-8A2BE2)
![MATLAB](https://img.shields.io/badge/MATLAB-R2026b-orange?logo=mathworks)
![Simulink](https://img.shields.io/badge/Simulink-OFDM%20link-blue?logo=mathworks)

</div>

---

## 📌 Problem

Walls, floors and ceilings reflect radio waves, so an indoor antenna does not behave as it does in free space. Some places get a strong signal and others fade. The usual remedy is more transmit power or a signal booster, which costs energy.

This project is based on [Challenge Project Hub project 206](https://github.com/mathworks/MATLAB-Simulink-Challenge-Project-Hub/tree/main/projects/Optimizing%20Antenna%20Performance%20in%20an%20Indoor%20Propagation%20Environment). The question it answers is:

> Which antenna, mounted where and pointing which way, needs the least transmit power to serve 95 % of a room?

## 🧠 Solution Approach

1. **Design.** A dipole and an air-substrate patch are designed at 2.45 GHz and tuned for matching across the Wi-Fi band. A third candidate, a dipole in front of a metal plate, is modeled with `installedAntenna`.
2. **Propagation.** The room is ray traced once per transmitter position. Antenna gain, orientation and mismatch are then applied to the rays, which makes each design trial fast.
3. **Optimization.** `bayesopt` searches position and orientation for wall and ceiling mounting.
4. **Validation.** The best designs are re-evaluated on a finer receiver grid and with other wall materials.
5. **Link simulation.** A 16-QAM OFDM link in Simulink uses the ray-traced channel and reports the bit error rate.
6. **Prediction.** A tree ensemble learns received power in rectangular rooms it has not seen.

## 🛠️ How MATLAB and Simulink Are Used

| Product | Use |
|---|---|
| Antenna Toolbox | Element design, matching, patterns, `installedAntenna`, ray tracing |
| Optimization Toolbox | `fminimax` tuning of antenna dimensions |
| Statistics and Machine Learning Toolbox | `bayesopt` placement search and the prediction model |
| Simulink | The link model `Simulink/indoorLink.slx` |
| Communications Toolbox | QAM, OFDM, noise and error rate blocks |
| DSP System Toolbox, Signal Processing Toolbox | Required by Communications Toolbox |

## 🚀 Setup and Run

Developed with MATLAB R2026b. No C compiler is needed.

1. Clone the repository and open its folder in MATLAB.
2. Run the check of installed products:

```matlab
addpath("MATLAB"); setupProject
```

3. Run a short version of the whole study (about 10 minutes):

```matlab
main(Quick=true)
```

4. Reproduce all results (longer):

```matlab
main
```

5. Run the tests:

```matlab
runtests("tests")
```

## 📊 Key Results

The room is 8 x 6 x 3 m with concrete surfaces. The measure is the transmit power needed so that 95 % of receiver positions get at least -40 dBm. Lower is better. The baseline is a vertical half-wave dipole without tuning, at x = 0.5 m, y = 3 m, z = 2.5 m.

**The tuned patch mounted on a wall needs 4.3 to 5.0 dB less transmit power than the baseline**, which is roughly one third of the power. It is mounted at x = 0.17 m, y = 4.69 m, z = 1.65 m, turned 29 degrees.

These values are from a receiver grid twice as fine as the one the optimizer used:

| Wall material | Baseline (dBm) | Patch on wall (dBm) | Saving (dB) |
|---|---|---|---|
| Concrete | 16.7 | 11.7 | 5.0 |
| Plasterboard | 17.4 | 12.8 | 4.6 |
| Wood | 17.6 | 13.2 | 4.3 |
| Glass | 16.5 | 11.6 | 4.9 |

On the optimizer's own grid the saving looks larger (6.4 dB), so we quote the finer grid.

**Antenna tuning** (worst S11 over 2.412-2.472 GHz): the patch improves from -4.4 to -15.7 dB. The dipole was already matched (-14.4 to -14.5 dB).

**Prediction model**, tested on 40 rooms that were not used for training. The error is against ray tracing, not against measurements:

| Method | RMSE (dB) |
|---|---|
| Free-space equation | 3.39 |
| Free-space equation plus mean correction | 3.12 |
| Tree ensemble | 2.68 |

The model is better than free space, but only moderately.

**Link and reflector results:** TODO, added after the final run.

These are preliminary values. The coverage tables and figures are added with the final run.

## ✅ How the Model Is Checked

| Check | Test |
|---|---|
| Ray tracing without reflections matches the Friis equation | `tests/tPropagation.m` |
| The fast ray sum matches `sigstrength`, also for a rotated antenna | `tests/tChannel.m` |
| The sampled channel filter follows the ray-traced frequency response | `tests/tChannel.m` |
| With a flat channel, the Simulink bit error rate matches 16-QAM theory | `tests/tChannel.m` |

## ⚠️ Limitations

- Rooms are empty rectangles with one material. Furniture and people are not modeled.
- The room is ray traced. Full-wave analysis is used for the antenna and the nearby plate only.
- Receivers are isotropic.
- No measurements in a real room have been made.
- The saving is in transmit power. It does not show how much electrical energy a real router would save.

## 🤖 Generative AI Usage

Claude Code (Claude Sonnet 5.6) with the MATLAB MCP Server was used to:

- read the competition rules and the project brief, and draft the timeline;
- write the MATLAB functions, the Simulink build script and the tests;
- run the simulations, find errors and correct them;
- draft the documentation.

Each significant use is listed in [docs/ai-usage-log.md](docs/ai-usage-log.md) with the name of the team member who reviewed it. An entry marked `pending` has not been reviewed yet.

## 📂 Repository Structure

```text
├── MATLAB/        Source code; main.m runs the whole study
├── Simulink/      Link model
├── Images/        Figures
├── models/        Trained prediction model
├── data/sample/   Small input files
├── tests/         MATLAB unit tests
├── docs/          Result tables, feasibility study, timeline, AI log
├── README.md
└── LICENSE
```

## 👥 Developers

- Jhons Janner Samuel S.
- Ezra
- Muhamad Al Fatih

## 🏆 Competition

Developed for the **MathWorks Global Student Challenge 2026**.

[Official Competition](https://www.mathworks.com/academia/students/competitions/student-challenge/global-student-challenge.html) · [Challenge Project Hub](https://github.com/mathworks/MATLAB-Simulink-Challenge-Project-Hub)

---

<div align="center">

**Exploring Better Wireless Connectivity Through Engineering.**

</div>
