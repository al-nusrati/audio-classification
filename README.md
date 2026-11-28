# Audio Classification — Speech / Music / Noise

**Course:** Signals and Systems Lab (46-CE), NUST CEME, Fall 2026
**Deadline:** 15 Dec 2026. Hard copy + soft copy of the report, plus zipped source uploaded to LMS.
**Marks:** Task 50 · Report 20 · Individual Viva 30

The system classifies a 4-second audio clip as **Speech**, **Music** or **Noise**. It uses classical signal-processing features (filtering, ZCR/RMS/energy, pitch, MFCC) and a neural-network classifier. It also measures how well the classifier holds up under Rayleigh and Nakagami-m fading plus AWGN.

---

## Team & ownership

| Role | Owner | Folders | Owns |
|---|---|---|---|
| **A — Signal Processing & Channel** | _name_ | `src/preprocessing/`, `src/channel/` | Loading/normalisation, LPF/HPF/BPF design, ZCR/RMS/energy, Rayleigh & Nakagami-m + AWGN |
| **B — Pitch & Spectral Features** | _name_ | `src/features/` | Autocorrelation + cepstrum pitch, pitch comparison, pitch shifting, MFCC from scratch, **report compilation** |
| **C — ML Lead + Repo Owner** | Jawad Ahmed (@al-nusrati) | `src/ml/`, `scripts/`, `tests/`, `src/*.m` | Dataset & labels, augmentation, MLP, evaluation, ablation, robustness runs, integration, demo, repo, final zip |

Only edit files inside your own folders. If you need a change in someone else's file or in `get_config.m`, raise it in the group first.

---

## Requirements

- MATLAB R2021a or newer
- Signal Processing Toolbox
- Audio Toolbox (only for the built-in `mfcc` placeholder; not needed once Role B's own MFCC lands)
- Statistics and Machine Learning Toolbox (`fitcnet`)

## Data setup (not committed — `data/` is gitignored)

1. **UrbanSound8K** (required): download from Kaggle (`chrisfilo/urbansound8k`) and extract it into
   `data/raw/UrbanSound8K/`. Any layout works as long as `UrbanSound8K.csv` and `fold1 … fold10` are somewhere inside that folder.
2. **MUSAN** (optional, only if the instructor approves): download from https://www.openslr.org/17/ (about 11 GB) and extract it into
   `data/raw/musan/` so that `speech/`, `music/` and `noise/` sit directly inside it.

**Why MUSAN?** UrbanSound8K has no real speech class, and `street_music` is its only music class. MUSAN supplies proper speech and music.
Label mapping with MUSAN (default, `cfg.useChildrenAsSpeech = false`): `street_music → Music`, and all other UrbanSound8K classes, including `children_playing`, → `Noise`. MUSAN's `speech/`, `music/` and `noise/` map to their own classes.
MUSAN recordings are minutes long, so up to `cfg.musanSegPerFile` (5) evenly spaced 4 s windows are taken per file. All windows of one file stay in the same split, which prevents leakage.
Without MUSAN, set `cfg.useChildrenAsSpeech = true` so that `children_playing → Speech`.

## Quick start

```matlab
cd scripts
setup_paths          % adds src/, scripts/, tests/ to the path
test_contracts       % every module returns the agreed shapes?
run_all              % file list -> features -> train -> evaluate -> ablation -> robustness
demo                 % pick a clip, see prediction (needs run_all first)
demo('clip.wav', 'rayleigh', 5)   % same, but corrupted at 5 dB SNR
```

Features are cached in `data/processed/features_<split>.mat`. After a teammate merges a real implementation, set `cfg.forceRebuild = true` once, or delete the cache files.

---

## Pipeline

```
Raw audio file
 → prep_audio.m        (A)  mono, 16 kHz, 4 s, normalised          → x (64000 x 1)
 → apply_filter.m      (A)  pre-filter cfg.preFilter (HPF)          → xf
 ├→ mfcc_extract.m     (B)  13 x 398 MFCC matrix → mean + std       → 26 values
 ├→ time_features.m    (A)  ZCR / RMS / energy mean + std          → 6 values
 └→ pitch_autocorr.m   (B)  f0 track → pitch_features.m (B)         → 4 values
 → extract_features.m  (C)  concatenate                             → 1 x 36 feature vector
 → build_dataset.m     (C)  all files (+ augment.m on train)        → X, y  (cached .mat)
 → train_model.m       (C)  standardise + MLP [64 32] (fitcnet)     → model
 → evaluate_model.m    (C)  confusion matrix, P/R/F1                → results/
 → run_robustness.m    (C)  add_channel_noise.m (A) at SNR sweep    → accuracy-vs-SNR plot
 → demo.m              (C)  single-clip live prediction             → viva demo
```

## Interface contracts (do not change without telling the team)

Frame settings: **25 ms window (400 samples), 10 ms hop (160), fs = 16 kHz → 398 frames per 4 s clip.**
Shared values live in `src/get_config.m`. Shared framing lives in `src/frame_signal.m`.

| Function | Owner | Signature | Returns |
|---|---|---|---|
| `prep_audio` | A | `[x, fs] = prep_audio(path)` | 64000 x 1, fs = 16000, peak ≤ 1 |
| `design_filters` | A | `F = design_filters(fs)` | struct `.lpf .hpf .bpf`, each `.b .a` |
| `apply_filter` | A | `y = apply_filter(x, fs, type)` | same size as x |
| `time_features` | A | `tf = time_features(x, fs)` | 1 x 6 `[zcr_mu zcr_sd rms_mu rms_sd en_mu en_sd]` |
| `add_channel_noise` | A | `y = add_channel_noise(x, model, param, snr)` | same size as x; model `awgn`/`rayleigh`/`nakagami` |
| `pitch_autocorr` | B | `f0 = pitch_autocorr(x, fs)` | 398 x 1, Hz, NaN = unvoiced |
| `pitch_cepstrum` | B | `f0 = pitch_cepstrum(x, fs)` | 398 x 1, Hz, NaN = unvoiced |
| `pitch_features` | B | `pf = pitch_features(f0)` | 1 x 4 `[mean std voiced_ratio range]` |
| `pitch_shift` | B | `y = pitch_shift(x, fs, semitones)` | same size as x |
| `mfcc_extract` | B | `M = mfcc_extract(x, fs)` | 13 x 398 |
| `extract_features` | C | `f = extract_features(x, fs, cfg)` | 1 x 36 |
| `build_dataset` | C | `[X, y] = build_dataset(files, labels, doAug)` | N x 36, N x 1 categorical |

**Feature vector layout (36):** `1–26` MFCC mean/std · `27–32` time features · `33–36` pitch features.

## Implementation status

| File | Status |
|---|---|
| `prep_audio`, `apply_filter` | ✅ working baseline (A to review and justify) |
| `design_filters` | ⬜ stub — identity filters |
| `time_features` | ⬜ stub — zeros |
| `add_channel_noise` | 🟨 AWGN works; Rayleigh/Nakagami fading still stubbed |
| `pitch_autocorr`, `pitch_cepstrum`, `pitch_features`, `pitch_shift` | ⬜ stubs |
| `mfcc_extract` | 🟨 placeholder using built-in `mfcc` — must be replaced by a from-scratch version |
| everything in `src/ml/`, `scripts/`, `tests/` | ✅ implemented |

The whole pipeline already runs end to end on the stubs. Stubbed feature groups are zeros, so they are skipped automatically in the ablation.

---

## Git workflow

- `main` is protected. Nobody pushes to it directly.
- One branch per role: `feat/preprocessing` (A), `feat/features` (B), `feat/ml` (C).
- Before opening a PR: `setup_paths; test_contracts` must print **0 failed**.
- Role C reviews and merges. Keep PRs small, one function or feature per PR.
- Commit messages: `A: butterworth HPF + freqz plot`, `B: cepstrum pitch`, `C: ablation table`.

```bash
git checkout -b feat/preprocessing
# ...work...
git add src/preprocessing
git commit -m "A: implement time_features (ZCR/RMS/energy)"
git push -u origin feat/preprocessing     # then open a PR on GitHub
```

Never commit audio files, `.mat` files or anything in `data/`. The `.gitignore` already blocks them.

## Timeline

| Dates | A | B | C |
|---|---|---|---|
| Nov 29–30 | Read up on filters/fading | Read up on pitch/MFCC | Repo, stubs, dataset confirmation, download |
| Dec 1–5 | Prep, filters, time features | Both pitch methods, MFCC | Label mapping, augmentation, baseline MLP |
| Dec 6–9 | Fading models, corrupted sets | Pitch comparison, MFCC validation | Real features in, train, evaluate, ablation |
| Dec 10–11 | Robustness figures | Start compiling report | Robustness run, demo |
| Dec 12–13 | Write sections | Merge report | Write sections, final zip |
| Dec 14 | **Cross-viva:** each person explains the other two roles | | |
| Dec 15 | **Submit** | | |

## Outputs

- `results/figures/` — confusion matrices, robustness plot, plus each role's report plots
- `results/tables/` — `metrics_*.csv`, `ablation.csv`, `robustness.csv`
- `report/` — report source and the final PDF
