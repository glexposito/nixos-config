# ai

Configs for running local GGUF models with [llama.cpp](https://github.com/ggerganov/llama.cpp)'s `llama-server` and exposing them to [Pi](https://pi.dev/) as agent models.

## models.ini

A models preset for llama-server's router mode: each `[section]` is a model, and its name is the model ID clients request. `[*]` holds defaults that every section can override. The `llama-serve` alias (`modules/home/shell.nix`) starts the server with this preset and `--models-max 1`, so requesting another model unloads the current one.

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
