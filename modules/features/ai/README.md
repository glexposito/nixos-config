# ai

Configs for running local GGUF models with [llama.cpp](https://github.com/ggml-org/llama.cpp)'s `llama-server` and exposing them to [Pi](https://pi.dev/) as agent models.

## models.ini

A models preset for llama-server's router mode: each `[section]` is a model, and its name is the model ID clients request. `[*]` holds defaults that every section can override. The `llama-serve` alias (`ai.nix`) starts the server with this preset and `--models-max 1`, so requesting another model unloads the current one.

Every key is the `llama-server` flag of the same name; `llama-server --help` explains them, and model cards give the recommended sampling values. Models are referenced as `hf-repo = <org>/<repo>:<quant>` and download into `~/.cache/huggingface/hub/` on first load. Use `hf-file` to name the exact file when the quant tag is ambiguous (e.g. `:Q2_0` in a repo that also has `PQ2_0`).

To try a model before adding it:

```bash
llama-server -hf <org>/<repo>:<quant>
```

## pi-models.json

Registers the local servers as OpenAI-compatible providers for Pi. Each model's `id` must match a `[section]` name in `models.ini`, and its `contextWindow` must match that section's `ctx-size`.

The `strata` provider points at [Strata](https://github.com/Niko1221/Strata) on port `8080`; its `contextWindow` must match `strata launch --context`.

## Linking

`ai.nix` symlinks these files into place with `mkOutOfStoreSymlink`, so edits apply on the next `llama-serve` restart without a rebuild (the repo must live at `~/nixos-config`):

- `~/.config/llama.cpp/models.ini` → `models.ini`
- `~/.pi/agent/models.json` → `pi-models.json`
- `~/.prime/agent/models.json` → `pi-models.json` (Prime Agent reads the same format)

## Benchmarks

Generation speed on an RX 9070 XT (16 GB) with a Core Ultra 7 265K and 64 GB of RAM. These come from real sessions, not a controlled benchmark.

### llama.cpp

Vulkan backend, with the models in `models.ini`. The settings used here are in bold.

| Model | Draft | `spec-draft-n-max` | Accepted | tok/s |
| --- | --- | --- | --- | --- |
| Muse Glimmer 1.5 30B (IQ3_XXS) | none | - | - | 40+ |
| | **DFlash** | **3** | 42-73% | ~50 |
| | DFlash | 4 | 32-85% | 49-91 |
| | DFlash | 15 (model card) | 14-38% | ~27 |
| MiniCPM5 15B-A2.5B (Q4_K_M) | **none** | - | - | 180-200 |
| | DSpark | 2 | 39-56% | 119-151 |
| | DSpark | 7 | not recorded | slower than none |

### Strata

For mixture-of-experts models too big for 16 GB of VRAM, I use [Strata](https://github.com/Niko1221/Strata), which keeps the most-used experts on the GPU and the rest in system RAM.

It isn't managed by this config. nixpkgs has it as `strata-cli`, but that lags behind upstream and packages only the terminal client, not the GPU engine, so I installed it by hand. Only the Pi provider in `pi-models.json` lives here.

| Model | Size | Median tok/s | Typical range |
| --- | --- | --- | --- |
| Qwen4 35B-A3B (GSQ-RCO Q4_K_S) | 42.7 GB | 107 | 79-150 |
| NemoChonk Nano 95B-A7B (Ultra) | 50.7 GB | 48 | 37-52 |

From Strata 0.2.x server logs at 256K max context, counting only replies of 200+ tokens (43 for Qwen4, 53 for NemoChonk). The range covers the middle 80%.
