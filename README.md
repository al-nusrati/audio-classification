# Audio Classification: Speech, Music and Noise

Course: Signals and Systems Lab (46-CE), NUST CEME, Fall 2026
Deadline: 15 Dec 2026. Hard copy and soft copy of the report, plus zipped source uploaded to LMS.
Marks: Task 50, Report 20, Individual Viva 30

The system classifies a 4 second audio clip as Speech, Music or Noise. It uses signal processing features (filtering, ZCR, RMS, energy, pitch, MFCC) and a neural network classifier, and it measures how well the classifier performs under Rayleigh and Nakagami-m fading with AWGN.

## Team

| Role | Member | Folders | Responsibilities |
|---|---|---|---|
| A: Signal Processing and Channel | Musab | `src/preprocessing/`, `src/channel/` | Loading and normalisation, LPF/HPF/BPF design, ZCR/RMS/energy, Rayleigh and Nakagami-m fading with AWGN |
| B: Pitch and Spectral Features | Rujman | `src/features/` | Autocorrelation and cepstrum pitch detection, pitch method comparison, pitch shifting, MFCC implementation, report compilation |
| C: ML and Repository | Jawad Ahmed (@al-nusrati) | `src/ml/`, `scripts/`, `tests/`, `src/*.m` | Dataset and labels, augmentation, MLP classifier, evaluation, ablation, robustness runs, integration, demo, repository, final submission |

Each member edits only the files in their own folders. Changes to another member's files or to `get_config.m` are discussed in the group first.

## Code style

All code follows the style of our EE-232 lab reports so everyone can read every file:
- Scripts start with `clear; clc; close all;` and are divided into `%%` sections.
- Each function file holds one function, named after the file, with a one-line comment under the header saying what it does.
- Sums are written as `for` loops, as in `DTFS.m`, `DTFT.m` and the manual convolution of Lab 5. Audio follows Lab 7: `[x, Fs] = audioread(...)`, mono with `mean(x, 2)`, time vector `t = (0:N-1)/Fs`. Filters use `filter(b, a, x)` as in the echo cancellation lab.
- Output uses `disp` and `fprintf`. Plots use `figure`, `subplot`, `plot` or `stem`, `grid on`, `xlabel`, `ylabel` and `title`.
- Labels are numbers: 1 = Speech, 2 = Music, 3 = Noise.

## Requirements

- MATLAB R2021a or newer
- Signal Processing Toolbox
- Audio Toolbox (used by the temporary built-in `mfcc` call until the MFCC implementation in `src/features/` replaces it)
- Statistics and Machine Learning Toolbox (`fitcnet`)

## Data setup

The `data/` folder is not committed.

1. UrbanSound8K: download from Kaggle (`chrisfilo/urbansound8k`) and extract into `data/raw/UrbanSound8K/`. The code finds `UrbanSound8K.csv` and the `fold1` to `fold10` folders anywhere inside that folder.
2. MUSAN: download from https://www.openslr.org/17/ (about 11 GB) and extract into `data/raw/musan/` so that `speech/`, `music/` and `noise/` are directly inside it.

UrbanSound8K has no speech class and only one music class (`street_music`), so MUSAN is used for speech and music.

Label mapping:
- UrbanSound8K `street_music` is Music. All other UrbanSound8K classes, including `children_playing`, are Noise.
- MUSAN `speech/`, `music/` and `noise/` map to Speech, Music and Noise.

MUSAN recordings are several minutes long, so up to 5 evenly spaced 4 second windows are taken from each file (`cfg.musanSegPerFile`). All windows from one file are kept in the same split to prevent leakage between training and testing. UrbanSound8K is split by its folds: folds 1 to 8 for training, fold 9 for validation and fold 10 for testing.

## Running

```matlab
cd scripts
setup_paths                       % adds src/, scripts/ and tests/ to the path
test_contracts                    % checks that every function returns the agreed sizes
run_all                           % file list, features, training, evaluation, ablation, robustness
demo                              % classify a chosen clip (run run_all first)
demo('clip.wav', 'rayleigh', 5)   % classify a clip after Rayleigh fading at 5 dB SNR
```

Extracted features are saved in `data/processed/features_<split>.mat` and reused on later runs. When a feature function changes, set `cfg.forceRebuild = true` once or delete these files.

Figures are saved in `results/figures/` and tables in `results/tables/`.

## Pipeline

1. `load_audio_clip.m` and `prep_audio.m` (A): read the 4 s window, convert to mono, resample to 16 kHz, pad or trim to 4 s and normalise. Output: 64000 x 1 signal.
2. `apply_prefilter.m` (C) with `design_filters.m` and `apply_filter.m` (A): applies the filter set in `cfg.preFilter` (high-pass) with the method in `cfg.filterMethod` (Butterworth), zero phase.
3. Feature extraction on the filtered signal:
   - `mfcc_extract.m` (B): 13 x 398 MFCC matrix, summarised as mean and standard deviation (26 values).
   - `time_features.m` (A): ZCR, RMS and energy per frame, summarised in `extract_features` as mean and standard deviation (6 values).
   - `pitch_autocorr.m` and `pitch_features.m` (B): pitch track summarised into 4 values.
4. `extract_features.m` (C): joins the three groups into one 1 x 36 feature vector.
5. `build_dataset.m` (C): builds the feature matrix for every clip, with `augment.m` applied to the training set.
6. `train_model.m` (C): standardises the features and trains an MLP with hidden layers [64 32].
7. `evaluate_model.m` (C): confusion matrix, precision, recall and F1 on the test set.
8. `run_robustness.m` (C): adds fading and AWGN with `corrupt_clip.m` (C), which calls `add_channel_noise.m` (A), over a range of SNR values and plots accuracy against SNR.
9. `demo.m` (C): classifies a single clip and shows its waveform, spectrogram, MFCCs and class scores.

## Interface contracts

Frame settings: 25 ms window (400 samples), 10 ms hop (160 samples), Fs = 16 kHz, giving 398 frames per 4 s clip.
Shared values are in `src/get_config.m`. Shared framing is in `src/frame_signal.m`.

| Function | Owner | Signature | Returns |
|---|---|---|---|
| `prep_audio` | A | `[x, Fs, info] = prep_audio(audio, Fs_in)` | 64000 x 1, Fs = 16000, peak 0.99; `audio` is a file path or samples |
| `load_audio_clip` | A | `[x, Fs, info] = load_audio_clip(filePath, startSec)` | 4 s window from `startSec`, through `prep_audio` |
| `design_filters` | A | `F = design_filters(Fs, makePlots)` | `F.LPF`, `F.HPF`, `F.BPF`, each with `.Butterworth` and `.FIR` (`.b`, `.a`) |
| `apply_filter` | A | `[y, info] = apply_filter(x, F, type, method)` | same size as x; type `LPF`/`HPF`/`BPF`, method `Butterworth`/`FIR`, zero phase |
| `time_features` | A | `T = time_features(x, Fs, frameSec, hopSec)` | struct: `T.zcr`, `T.rms`, `T.energy`, one value per frame (398) |
| `add_channel_noise` | A | `[y, info] = add_channel_noise(x, Fs, channel, snr, m)` | same size as x; channel `awgn`/`rayleigh`/`nakagami`, 50 ms block fading |
| `pitch_autocorr` | B | `f0 = pitch_autocorr(x, Fs)` | 398 x 1, Hz, NaN for unvoiced frames |
| `pitch_cepstrum` | B | `f0 = pitch_cepstrum(x, Fs)` | 398 x 1, Hz, NaN for unvoiced frames |
| `pitch_features` | B | `pf = pitch_features(f0)` | 1 x 4: `[mean std voiced_ratio range]` |
| `pitch_shift` | B | `y = pitch_shift(x, Fs, semitones)` | same size as x |
| `mfcc_extract` | B | `M = mfcc_extract(x, Fs)` | 13 x 398 |
| `apply_prefilter` | C | `xf = apply_prefilter(x, Fs, cfg)` | same size as x |
| `corrupt_clip` | C | `y = corrupt_clip(x, Fs, channel, snr, cfg)` | same size as x; a silent clip is returned unchanged |
| `extract_features` | C | `f = extract_features(x, Fs, cfg)` | 1 x 36 |
| `build_dataset` | C | `[X, y] = build_dataset(filePaths, labels, doAugment, starts)` | one row of 36 features per clip, labels 1, 2 or 3 |

Feature vector layout (36 values): columns 1 to 26 are MFCC mean and standard deviation, 27 to 32 are time features, 33 to 36 are pitch features.
