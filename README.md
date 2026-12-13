# Audio Classification: Speech, Music and Noise

A MATLAB system that listens to a 4 second audio clip and decides whether it is **Speech**, **Music** or **Noise**. It combines classical signal processing (filtering, zero-crossing rate, RMS and energy, pitch detection, MFCCs) with a small neural network, and it is tested under AWGN, Rayleigh fading and Nakagami-m fading channels.

Semester project for EE-232 Signals and Systems, NUST College of Electrical and Mechanical Engineering (CEME), Department of Computer Engineering, Fall 2026.

**Final result: 88.15 % accuracy and macro-F1 0.887 on 810 unseen test clips.**

The full project report (92 pages, with theory, design, every result and the complete code) is in [`report/Audio_Classification_Project_Report.pdf`](report/Audio_Classification_Project_Report.pdf).

## Results at a glance

| Measure | Value |
|---|---|
| Test accuracy (all 36 features) | **88.15 %** (714 of 810 clips), 95 % interval about +/- 2.2 % |
| Macro-F1 | **0.887** |
| F1 per class | Speech 0.937, Music 0.863, Noise 0.863 |
| Best single feature group | MFCC, 85.93 % |
| Accuracy at 15 dB SNR (AWGN / Rayleigh / Nakagami-m) | 83.67 / 83.67 / 85.33 % |
| Accuracy at 0 dB SNR (AWGN / Rayleigh / Nakagami-m) | 48.67 / 50.67 / 49.67 % |
| Noise clips mistaken for music | reduced from 73 to 29 during development |

## Team

| Role | Member | Folders | Responsibilities |
|---|---|---|---|
| A: Signal Processing and Channel | Musab Farooq | `src/preprocessing/`, `src/channel/` | Audio loading and pre-processing, LPF/HPF/BPF design (Butterworth and FIR), ZCR/RMS/energy, AWGN, Rayleigh and Nakagami-m channels |
| B: Pitch and Spectral Features | Rujman Majeed | `src/features/` | Autocorrelation and cepstrum pitch detection and their comparison, pitch features, WSOLA pitch shifting, mel filterbank and MFCC |
| C: Machine Learning and Repository | Jawad Ahmed ([@al-nusrati](https://github.com/al-nusrati)) | `src/ml/`, `scripts/`, `tests/`, `src/*.m` | Dataset and labels, augmentation, feature assembly, MLP classifier, evaluation, ablation, robustness tests, error analysis, integration, contract tests, demo, repository |

## How it works

![Block diagram of the system](report/figures/pipeline.png)

Every clip goes through the same chain of functions:

1. **Load and standardise** (`load_audio_clip.m`, `prep_audio.m`): read a 4 s window, convert to mono, resample to 16 kHz, pad or trim to exactly 64000 samples and normalise the peak to 0.99.
2. **Filter** (`apply_prefilter.m`, `design_filters.m`, `apply_filter.m`): 4th-order Butterworth high-pass at 80 Hz, applied forwards and backwards with `filtfilt` so there is no phase distortion. It removes DC offset, hum and rumble below the lowest voice pitch.
3. **Frame**: 25 ms frames (400 samples) every 10 ms (160 samples), which gives 398 frames per clip. All features use the same frames through `frame_signal.m`.
4. **Extract features** (`extract_features.m`): 36 numbers per clip from three complementary views of the signal (table below).
5. **Classify** (`train_model.m`, `predict_model.m`): the features are standardised with training-set statistics and passed to an MLP with hidden layers of 64 and 32 ReLU units and a softmax output.
6. **Evaluate** (`evaluate_model.m`, `run_robustness.m`, `analyze_errors.m`): confusion matrix, precision, recall, F1, per-feature-group ablation, accuracy against SNR for three channels, and a breakdown of which noises are mistaken for music.

### The 36 features

| Columns | Group | Features | What they capture |
|---|---|---|---|
| 1 to 26 | MFCC (`mfcc_extract.m`) | mean and standard deviation of 13 MFCCs over the 398 frames | spectral envelope, the "colour" of the sound as the ear hears it |
| 27 to 32 | Time domain (`time_features.m`) | mean and standard deviation of ZCR, RMS and short-time energy | noisiness, loudness and the on-off rhythm of speech |
| 33 to 36 | Pitch (`pitch_autocorr.m`, `pitch_features.m`) | f0 mean, f0 standard deviation, voiced ratio, f0 range | whether the sound has a steady, musical pitch |

MFCCs are computed with our own implementation: Hamming window, 512-point FFT, 26-filter mel filterbank (`mel_filterbank.m`), logarithm and a DCT-II written as a loop. Pitch uses autocorrelation over lags 32 to 320 (500 to 50 Hz), with a frame counted as voiced when the peak is at least 30 % of r[0].

### Classifier

| Setting | Value |
|---|---|
| Model | `fitcnet` multilayer perceptron |
| Hidden layers | 64 and 32 units, ReLU |
| Output | softmax over Speech, Music, Noise |
| Regularisation | L2, lambda = 1e-4 |
| Stopping | at most 1000 iterations, early stopping after 10 iterations without validation improvement |
| Parameters | 4547 |
| Input scaling | z-score using training-set mean and standard deviation only |

## Dataset

| Source | Content | How it is used |
|---|---|---|
| [UrbanSound8K](https://urbansounddataset.weebly.com/urbansound8k.html) | 8732 clips of at most 4 s, 10 urban classes, 10 folds | `street_music` is Music; `children_playing` is left out; the other 8 classes are Noise. Folds 1 to 8 train, fold 9 validation, fold 10 test |
| [MUSAN](https://www.openslr.org/17/) | 426 speech, 660 music and 930 noise files | Up to five 4 s windows per file. Split 80/10/10 per file, so windows of one recording never appear in two sets |

UrbanSound8K has no speech class, so MUSAN supplies speech and music. `children_playing` is excluded because it is mostly children's voices: labelling it as Noise taught the model that voices are noise and caused 21 of the first 73 noise-to-music errors.

Each class is capped at 2000 clips for training and 300 for validation and test. The final sets:

| Split | Speech | Music | Noise |
|---|---|---|---|
| Train | 1694 | 2000 | 2000 |
| Validation | 225 | 300 | 300 |
| Test | 210 | 300 | 300 |

Every training clip also gets four augmented copies (`augment.m`): pitch shifted by -2 and +2 semitones, AWGN at 20 dB, and a random circular time shift of up to 0.5 s. Validation and test clips are never augmented.

## Results

### Overall

![Confusion matrix](report/figures/confusion_final.png)

| Class | Precision | Recall | F1 | Test clips |
|---|---|---|---|---|
| Speech | 0.955 | 0.919 | 0.937 | 210 |
| Music | 0.879 | 0.847 | 0.863 | 300 |
| Noise | 0.837 | 0.890 | 0.863 | 300 |
| **Overall (macro)** | **0.890** | **0.885** | **0.887** | **810** |

Speech is the easiest class. Most remaining errors are between music and noise: 41 music clips were called noise and 29 noise clips were called music, 70 of the 96 errors.

### Contribution of each feature group

![Accuracy by feature group](report/figures/ablation.png)

| Features | Count | Accuracy | Macro-F1 |
|---|---|---|---|
| MFCC | 26 | 85.93 % | 0.867 |
| Time domain | 6 | 73.70 % | 0.739 |
| Pitch | 4 | 72.22 % | 0.713 |
| **All** | **36** | **88.15 %** | **0.887** |

Each group alone is far above random guessing (33.3 %). Pitch adds what MFCCs miss, namely whether a sound has a steady pitch. The time features are informative on their own but add little once MFCC and pitch are present, because energy is already in the first MFCC.

### Development steps

![Accuracy and noise-to-music errors per step](report/figures/progress.png)

| Step | Change | Accuracy | Macro-F1 | Noise called Music |
|---|---|---|---|---|
| 1 | Built-in MFCC only, all UrbanSound8K classes | 83.21 % | 0.844 | 73 |
| 2 | `children_playing` excluded | 84.81 % | 0.859 | 60 |
| 3 | Own MFCC and pitch features | 88.15 % | 0.888 | 26 |
| 4 | Butterworth high-pass and time features (final) | 88.15 % | 0.887 | 29 |

Steps 3 and 4 both classified 714 of 810 clips correctly, by coincidence, with different per-class results.

### Which noises look like music

Output of `scripts/analyze_errors.m` after each step:

| Noise source | Step 1 | Step 2 | Step 3 | Final |
|---|---|---|---|---|
| children_playing | 21 | excluded | excluded | excluded |
| siren | 6 | 11 | 5 | 7 |
| dog_bark | 10 | 10 | 2 | 3 |
| air_conditioner | 4 | 6 | 2 | 0 |
| car_horn | 0 | 2 | 1 | 3 |
| drilling | 2 | 3 | 2 | 2 |
| engine_idling | 2 | 1 | 0 | 1 |
| jackhammer | 3 | 1 | 0 | 0 |
| MUSAN noise | 25 | 26 | 14 | 13 |
| **Total** | **73** | **60** | **26** | **29** |

Pitch features fixed most dog barks and much of the MUSAN noise. What remains is mostly sirens and beeps, the most music-like noises.

### Robustness to noise and fading

![Accuracy against SNR](report/figures/robustness_final.png)

Accuracy (%) on 300 test clips per point:

| Channel | 0 dB | 5 dB | 10 dB | 15 dB | 20 dB | 30 dB |
|---|---|---|---|---|---|---|
| AWGN | 48.67 | 57.33 | 74.33 | 83.67 | 86.00 | 85.33 |
| Rayleigh + AWGN | 50.67 | 54.33 | 72.33 | 83.67 | 85.00 | 84.67 |
| Nakagami-m (m = 2) + AWGN | 49.67 | 58.67 | 73.67 | 85.33 | 85.67 | 85.67 |

Accuracy holds within 4.5 points of the clean result down to 15 dB and falls to about 50 % at 0 dB. The three channels give the same curve within the +/- 4 % uncertainty of 300 clips. The fading gain changes every 50 ms and is normalised to unit power, so it mostly changes loudness over time, and the features are averages over 398 frames. **SNR, not fading, decides the accuracy.**

![AWGN robustness after each development step](report/figures/robustness_progress.png)

### Pitch detection: autocorrelation against cepstrum

Tested with `src/features/checks/check_pitch_methods.m` on sines and synthetic vowels at 100, 150, 220 and 440 Hz, clean and at 20, 10 and 0 dB SNR:

- **Autocorrelation** found the pitch of every signal, within 5.2 Hz for 100 to 220 Hz at every SNR down to 0 dB. The remaining error is integer-lag quantisation (440 Hz is reported as 16000/36 = 444.4 Hz).
- **Cepstrum** cannot detect a pure tone, because one harmonic gives no ripple in the log spectrum. It also fails on a 100 Hz vowel, because a 25 ms Hamming window (160 Hz main lobe) does not resolve harmonics 100 Hz apart. It loses most voiced frames at 0 dB.

Autocorrelation is therefore used by the classifier (`cfg.pitchMethod = 'autocorr'`).

![Pitch tracks of a noisy 150 Hz vowel](report/figures/pitch_tracks.png)

### Other checks

| Check | Result |
|---|---|
| `check_pitch_shift.m`: 220 Hz tone shifted by -2 and +2 semitones | 196.0 Hz and 247.0 Hz (expected 196.0 and 246.9), length unchanged at 64000 samples |
| `check_dtfs_fft.m`: loop DTFS (Lab 11) against `fft` | maximum difference 1.1e-11, floating-point round-off |
| Own MFCC against Audio Toolbox `mfcc`, MFCC-only classifier | 85.06 % against 85.43 %, equal within the measurement uncertainty |
| Butterworth filters | exactly -3 dB at every cutoff; the 80 Hz high-pass gives about -33 dB at 50 Hz after `filtfilt` |
| `tests/test_contracts.m` | 26 of 26 checks passed |

## Repository structure

```
audio-classification/
  data/raw/                 UrbanSound8K and MUSAN (not committed)
  data/processed/           saved feature matrices (not committed)
  src/get_config.m          every shared setting
  src/frame_signal.m        shared framing (400-sample frames, 160-sample hop)
  src/preprocessing/        prep_audio, load_audio_clip, design_filters, apply_filter, time_features
  src/channel/              add_channel_noise
  src/features/             pitch_autocorr, pitch_cepstrum, pitch_features, pitch_shift,
                            mel_filterbank, mfcc_extract
  src/features/checks/      pitch comparison, DTFS against FFT, MFCC and pitch-shift checks
  src/ml/                   make_file_list, build_dataset, extract_features, augment,
                            apply_prefilter, corrupt_clip, train_model, predict_model,
                            evaluate_model, run_robustness
  scripts/                  run_all, demo, analyze_errors, setup_paths, test_*.m (pre-processing tests)
  tests/test_contracts.m    size checks for every function
  results/figures/          figures produced by the code
  results/tables/           metrics_*.csv, ablation.csv, robustness.csv
  report/                   project report (PDF) and its figures
```

## Requirements

- MATLAB R2021a or newer
- Signal Processing Toolbox: `butter`, `fir1`, `filtfilt`, `freqz`, `resample`, `spectrogram`
- Statistics and Machine Learning Toolbox: `fitcnet`, `randg`
- Audio Toolbox: optional, only needed by `src/features/checks/check_mfcc.m` to compare with the built-in `mfcc`

## Getting started

### 1. Get the data

The `data/` folder is not committed.

1. **UrbanSound8K** (about 6 GB): download from Kaggle (`chrisfilo/urbansound8k`) and extract into `data/raw/UrbanSound8K/`. The code finds `UrbanSound8K.csv` and the `fold1` to `fold10` folders anywhere inside that folder.
2. **MUSAN** (about 11 GB): download `musan.tar.gz` from https://www.openslr.org/17/ and extract it into `data/raw/` so that `data/raw/musan/speech`, `music` and `noise` exist. On Windows:
   ```
   cd data\raw
   tar -xzf musan.tar.gz
   ```

### 2. Run

In the MATLAB Command Window:

```matlab
cd scripts
setup_paths                       % adds src/, scripts/ and tests/ to the path (once per session)
test_contracts                    % must end with 26 passed, 0 failed
run_all                           % file list, features, training, evaluation, ablation, robustness
analyze_errors                    % which noise classes are mistaken for music
```

The first `run_all` extracts features for every clip and takes about 1 hour 50 minutes (0.148 s per clip, most of it in the autocorrelation loop). Features are saved in `data/processed/features_<split>.mat`, so later runs that only change the classifier take seconds. After changing any feature function, delete these files or set `cfg.forceRebuild = true` once.

### 3. Demo

```matlab
demo                              % pick an audio file and classify it
demo('clip.wav')                  % classify a specific file
demo('clip.wav', 'rayleigh', 5)   % classify it after Rayleigh fading at 5 dB SNR
```

The demo plays the clip and shows its waveform, spectrogram, MFCCs and the probability of each class. It needs `results/models/model_all.mat`, which `run_all` creates.

### 4. Check scripts

After `setup_paths` the check scripts in `src/features/checks/` are on the path:

```matlab
check_pitch_methods               % autocorrelation against cepstrum
check_pitch_shift                 % pitch shift accuracy
check_dtfs_fft                    % loop DTFS against fft
check_mfcc                        % own MFCC against built-in (needs Audio Toolbox)
```

The scripts `scripts/test_preprocessing.m`, `test_filter_design.m`, `test_filter_application.m`, `test_time_features.m` and `test_channel_noise.m` produce the pre-processing, filter and channel figures in `results/figures/`. They read a local speech or music file from `data/raw/`; change the file name at the top of each script to one of your own clips.

## Configuration

All shared settings are in `src/get_config.m`. The most important ones:

| Setting | Value | Meaning |
|---|---|---|
| `cfg.Fs` | 16000 | sampling rate (Hz) |
| `cfg.duration` | 4 | clip length (s) |
| `cfg.winLen`, `cfg.hopLen` | 400, 160 | frame length and hop (samples) |
| `cfg.preFilter`, `cfg.filterMethod` | `'hpf'`, `'Butterworth'` | filter applied before feature extraction |
| `cfg.pitchMethod` | `'autocorr'` | `'autocorr'` or `'cepstrum'` |
| `cfg.excludeUSClasses` | `{'children_playing'}` | UrbanSound8K classes left out |
| `cfg.musanSegPerFile` | 5 | 4 s windows taken from each MUSAN file |
| `cfg.maxTrain`, `cfg.maxVal`, `cfg.maxTest` | 2000, 300, 300 | clips per class in each split |
| `cfg.augSemitones`, `cfg.augSNR` | [-2 2], 20 | pitch shifts and AWGN level for augmentation |
| `cfg.mlpLayers`, `cfg.mlpLambda` | [64 32], 1e-4 | network size and regularisation |
| `cfg.snrList`, `cfg.nakagamiM` | [0 5 10 15 20 30], 2 | robustness test SNRs and Nakagami m |
| `cfg.forceRebuild` | false | true ignores saved feature files |

## Interface contracts

The inputs and outputs of every function were agreed before coding, so the three roles could work in parallel. `tests/test_contracts.m` checks all of them on a synthetic test tone, and code was merged only when every check passed.

Frame settings: 25 ms window (400 samples), 10 ms hop (160 samples), Fs = 16 kHz, giving 398 frames per 4 s clip.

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

## Code style

All code follows the style of our EE-232 lab reports, so every member can read every file:

- Scripts start with `clear; clc; close all;` and are divided into `%%` sections.
- Each function file holds one function, named after the file, with a one-line comment under the header saying what it does.
- Sums are written as `for` loops, as in `DTFS.m`, `DTFT.m` and the manual convolution of Lab 5. Audio follows Lab 7: `audioread`, mono with `mean(x, 2)`, time vector `t = (0:N-1)/Fs`.
- Output uses `disp` and `fprintf`. Plots use `figure`, `subplot`, `plot`, `grid on`, `xlabel`, `ylabel` and `title`.
- Labels are numbers: 1 = Speech, 2 = Music, 3 = Noise.

## Limitations and future work

- All results come from one train/validation/test split and one random seed. 10-fold cross-validation, as in the UrbanSound8K protocol, would give a more reliable estimate.
- The classifier was trained with 20 dB AWGN augmentation only. Training with random SNRs between 5 and 20 dB, and with fading, should raise accuracy at low SNR.
- Computing the autocorrelation through the FFT, r = IDFT{|DFT{x}|^2} (Wiener-Khinchin), gives the same values and would remove most of the run time.
- Spectral flatness, spectral centroid or delta-MFCC features, or a small CNN on the 13 x 398 MFCC matrices, should help with the tonal noises (sirens, beeps) still confused with music.
- MUSAN speech is mostly clean read speech; conversational speech in noisy places was not tested.

## References

1. J. Salamon, C. Jacoby and J. P. Bello, "A dataset and taxonomy for urban sound research," Proc. ACM Multimedia, 2014.
2. D. Snyder, G. Chen and D. Povey, "MUSAN: A music, speech, and noise corpus," arXiv:1510.08484, 2015.
3. L. R. Rabiner, "On the use of autocorrelation analysis for pitch detection," IEEE Trans. ASSP, 1977.
4. A. M. Noll, "Cepstrum pitch determination," J. Acoust. Soc. Am., 1967.
5. S. B. Davis and P. Mermelstein, "Comparison of parametric representations for monosyllabic word recognition in continuously spoken sentences," IEEE Trans. ASSP, 1980.
6. W. Verhelst and M. Roelands, "An overlap-add technique based on waveform similarity (WSOLA) for high quality time-scale modification of speech," Proc. ICASSP, 1993.

The complete list of references is in the project report.
