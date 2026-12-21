# RustingStrata 1.5.0 Portable Runtime (Qwen4-35B-A3B · RTX 4050 6 GB)

Self-contained Windows x64 runtime bundle for running **Qwen4-35B-A3B** (2-shard GGUF, e.g. `UD-IQ4_XS`) with **RustingStrata v1.5.0** and **CUDA 12.9 NVRTC** — no full CUDA Toolkit installation required.

## What's included
- `rustingstrata.exe` — RustingStrata v1.5.0 Windows x64 binary
- `cuda/nvrtc64_120_0.dll` & `cuda/nvrtc-builtins64_129.dll` — Official NVIDIA CUDA 12.9.86 NVRTC runtime DLLs (extracted from `nvidia-cuda-nvrtc-cu12==12.9.86`, SHA-256 verified)
- `run-qwen4-4050.bat` — Ready-to-run launcher with RTX 4050 6 GB + 32 GB RAM profiles (`daily`, `100k`, `200k`, `262k`, `vulkan`)
- `THIRD_PARTY_NOTICES.txt` & `cuda/License.txt`

## Quick Start (RTX 4050 Laptop · 6 GB VRAM · 32 GB RAM · NVMe SSD)
1. Clone this repo or download the `.zip` from **Releases** onto your **NVMe SSD**.
2. Copy **both** Qwen4 GGUF shards into the `models\` folder (keep them on NVMe — shard 2 is the ~11 GB n-gram table streamed on demand):
   ```text
   models\Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf
   models\Qwen4-35B-A3B-UD-IQ4_XS-00002-of-00002.gguf
   ```
3. Launch a profile:
   ```bat
   run-qwen4-4050.bat 200k       :: Default: 200K context, q4 KV (~4.4 GB VRAM)
   run-qwen4-4050.bat daily      :: 32K context, q8 KV (best quality/speed for short chats)
   run-qwen4-4050.bat 100k       :: 100K context, q4 KV
   run-qwen4-4050.bat 262k       :: Full 262K context, q4 KV
   run-qwen4-4050.bat vulkan     :: Vulkan fallback (no CUDA/NVRTC needed)
   ```
4. Open `http://127.0.0.1:8080` for the built-in web UI, or point any OpenAI-compatible client at `http://127.0.0.1:8080/v1`.

## Notes & Tuning
- **First launch takes ~2–3 minutes:** NVRTC compiles CUDA kernels once for your GPU (`sm_89` on RTX 4050) and caches them; subsequent starts are fast.
- **Display on RTX 4050 (MUX / dGPU-only mode):** If Windows uses VRAM and speed drops suddenly, bump the margin:
  ```bat
  set QWEN4_VRAM_MARGIN=768
  run-qwen4-4050.bat 200k
  ```
- **CPU threads:** Override `QWEN4_THREADS` to match your physical/P-core count (default `6`).
- **RAM protection:** `--cache-ram 0` is enabled by default so prompt snapshots don't compete with MoE experts for your 32 GB RAM.

## Verification
Verified in an isolated environment (`PATH` containing only `.\cuda` + Windows system directories, `STRATA_NVRTC=.\cuda\nvrtc64_120_0.dll`) against `Qwen4-35B-A3B-UD-IQ4_XS` at `204,800` context (`q4` KV, ~4.4 GB VRAM total).
