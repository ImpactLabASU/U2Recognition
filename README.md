# U2Recognition — Unknown Unknown (U2) Detection in Multivariate Time Series

> **ImpactLab, Arizona State University**  
> Code and datasets for benchmarking and detecting Unknown Unknowns (U2) in multivariate time series.  
> Extended from the MTAD repository: [OpsPAI/MTAD](https://github.com/OpsPAI/MTAD)

---

## Overview

This repository addresses a problem that is fundamentally harder than standard anomaly detection: detecting **Unknown Unknowns (U2)** — novel anomaly scenarios that have never appeared during training.

Standard multivariate time series anomaly detection (MTAD) assumes the anomaly class is implicitly or explicitly known at training time. In contrast, U2 detection requires a system to flag a genuinely novel event it has never been configured to find.

### The distinction between U1 and U2

| | Known Unknown (U1) | Unknown Unknown (U2) |
|---|---|---|
| Seen during training? | Yes (or its distribution is) | Never |
| Marginal distribution shift? | Yes | Not necessarily |
| Detectable by feature-based methods? | Often | Rarely |
| What changes? | Sensor values | Dependency structure between sensors |

U2 events cause **non-stationary changes in the dependency structure** among variables, often without altering marginal distributions. This means any method that looks only at individual sensor values — including classical SPC, thresholding, or univariate deep learning — will systematically miss U2 events.

---

## Repository Structure

```
U2Recognition/
├── AnomalyF8/                          # F8 aircraft anomaly experiments
├── SMD_Anomaly/                        # Server Machine Dataset anomaly experiments
│   └── Datasets/
│       └── UAVSimG/
│           └── testDataG.mat           # UAV simulation dataset
├── benchmark/                          # Benchmark runner scripts
│   └── data/                           # Benchmark datasets
│       ├── F8Slow
│       ├── F8Stuck
│       ├── UAVEMA
│       └── UAVSimG
├── benchmark_exp_details/              # Detailed experiment outputs
│   └── SMD/
│       └── anomaly_transformer/
│           └── anomaly_transformer_SMD/
├── common/                             # Shared utilities
├── data/                               # Additional data files
├── doc/                                # Documentation and paper figures
├── networks/                           # Neural network model definitions
├── requirements/                       # Python dependencies
└── README.md
```

**Languages:** Python (62.4%) · MATLAB (37.6%)

---

## Datasets

Six new datasets are introduced in this work. Four are available in this repository (GitHub's 100 MB limit prevents uploading the remaining two):

| Dataset | Available | Description |
|---|---|---|
| **F8Slow** | ✅ | F8 aircraft simulation — slow fault progression |
| **F8Stuck** | ✅ | F8 aircraft simulation — actuator stuck fault |
| **UAVEMA** | ✅ | UAV exponential moving average sensor data |
| **UAVSimG** | ✅ | UAV simulation, oscillatory signal (274,006 × 3) |
| **AIDPhantom** | ❌ Too large | Automated Insulin Delivery — phantom meal anomaly |
| **AIDCartridge** | ❌ Too large | Automated Insulin Delivery — cartridge fault |

> AIDPhantom and AIDCartridge will be hosted at an institutional link upon paper acceptance.

### UAVSimG (`testDataG.mat`)

A 274,006 × 3 multivariate time series from a simulated UAV platform. The signal is oscillatory with a characteristic period of approximately 76 samples. U2 events appear as a shift in the **amplitude envelope** of the oscillation — not as isolated point spikes — making them invisible to point-anomaly detectors.

---

## Methods

### SPIE-AD (proposed method)

The primary contribution of this repository is **SPIE-AD**, a U2 detection method based on recovering the underlying process model and monitoring for structural deviations.

SPIE-AD uses **SINDy-MPC** (Sparse Identification of Nonlinear Dynamics with Model Predictive Control) to recover the governing dynamic model from training data, then monitors residuals between the recovered model's predictions and observed sensor behaviour at test time.

**Requirements:**
- MATLAB 2022b or later
- [SINDY-MPC](https://github.com/eurika-kaiser/SINDY-MPC) repository cloned into your local MATLAB workspace folder

**To run F8 examples:**
```matlab
% Add all folders with subfolders to MATLAB path first
F8AnomalySINDYTrain.m
```

**To run UAV examples:**
```matlab
UAVAnomalySINDYTrain.m
```

### Benchmark baselines

This repository evaluates existing MTAD methods on U2 datasets to demonstrate their limitations. Baselines are taken from [MTAD](https://github.com/OpsPAI/MTAD) by Jinyang Liu et al.:

> Jinyang Liu, Wenwei Gu, Zhuangbin Chen, Yichen Li, Yuxin Su, Michael R. Lyu.  
> [MTAD: Tools and Benchmarks for Multivariate Time Series Anomaly Detection](https://arxiv.org/pdf/2401.06175.pdf)

**To run a benchmark method on a U2 dataset:**

1. Select a benchmark script, e.g. `benchmark/LODA_benchmark.py`
2. Change line 23 to the desired dataset, e.g.:
   ```python
   "loda_F8Stuck"
   ```
3. Follow the run instructions in the [OpsPAI/MTAD README](https://github.com/OpsPAI/MTAD)

---

## Installation

```bash
git clone https://github.com/ImpactLabASU/U2Recognition.git
cd U2Recognition
pip install -r requirements/requirements.txt
```

For MATLAB-based SPIE-AD:
```bash
git clone https://github.com/eurika-kaiser/SINDY-MPC.git
```
Then add SINDY-MPC to your MATLAB path (Home → Set Path → Add with Subfolders).

---

## Evaluation Standards

**This repository enforces strict evaluation standards. Methods that violate these standards are considered invalid, regardless of their reported performance.**

### ❌ Point Adjustment (PA) is not permitted

Point Adjustment is a post-processing rule that uses the **ground truth test labels** to retroactively mark an entire annotated anomaly region as correctly detected, if the algorithm happened to flag any single point within it. This is not evaluation — it is answer-copying.

PA is not permitted in evaluations using this repository for the following reasons:

- It uses test labels to assign credit, which is a form of test data leakage at the evaluation stage.
- It artificially inflates recall. A near-random detector that flags 1% of points will score close to 100% region detection on long anomaly windows purely by chance.
- It rewards algorithms that spray false positives, since any flag inside a window counts as a full detection.
- It requires knowing where ground truth anomaly boundaries are at evaluation time — information that is unavailable in real deployment.
- It has been shown to dramatically inflate reported F1 scores for deep learning MTAD methods, creating the illusion of progress that does not transfer to real systems.

Note: **region-level detection is a legitimate metric** when derived from the algorithm's own output — for example, merging consecutive flagged points into detected regions and comparing those regions against ground truth. What is prohibited is using the ground truth window boundaries to give retroactive credit for detections that would not otherwise qualify.

If your method needs Point Adjustment to achieve acceptable performance, **your method is not solving the problem**.

### ❌ Test data leakage is not permitted

Any algorithm parameter — threshold, window size, sigma multiplier, or any other hyperparameter — that is configured using test data or test labels is invalid. This includes:

- Choosing a detection threshold by observing where anomalies occur in the test signal
- Tuning parameters to maximise F1 on the test set and then reporting that F1 as a result
- Using global statistics (mean, standard deviation) computed over a test set that contains anomalies to set decision boundaries

**If any part of your algorithm configuration depends on test data, your method is wrong and your results are meaningless.** This is the most basic principle of machine learning evaluation: you cannot use the test set to configure your algorithm and then report performance on that same test set. Doing so is equivalent to looking up the answers before reporting your score.

A concrete example of this failure: applying `movmean(signal, 500) > (mean(signal) + std(signal))` with a 1-sigma threshold chosen after inspecting the test signal achieves apparent 100% region detection via Point Adjustment, while flagging only 2.62% of actual anomaly points — and the threshold has no principled justification derivable from training data alone. This is not a result. It is circular reasoning.

### ✅ Valid evaluation protocol

1. All hyperparameters must be fixed using **training data only**, before the test set is touched.
2. Both point-level and region-level metrics are acceptable, provided they are derived purely from the algorithm's own output — **Point Adjustment (PA) is strictly forbidden**. No knowledge of ground truth anomaly boundaries may be used to assign detection credit.
3. For U2 detection specifically: the U2 anomaly class must be **entirely absent from training data**. If your training set contains examples of the anomaly you are detecting, you are solving U1, not U2.
4. False positive rate on normal operating regions must be reported alongside detection metrics.
5. Results must be reproducible from a fixed random seed and fixed hyperparameters with no test-time tuning.

---

## Citation

If you use this code or datasets, please cite:

```bibtex
@inproceedings{
banerjee2026detection,
title={Detection of unknown unknowns in autonomous systems},
author={Ayan Banerjee and Sandeep Gupta},
booktitle={The Fourteenth International Conference on Learning Representations},
year={2026},
url={https://openreview.net/forum?id=GrsofC2FqF}
}
```

---

## Acknowledgements

Benchmark code is based on [MTAD](https://github.com/OpsPAI/MTAD) by Jinyang Liu et al. SINDY-MPC model recovery uses the implementation by [Eurika Kaiser et al.](https://github.com/eurika-kaiser/SINDY-MPC).
