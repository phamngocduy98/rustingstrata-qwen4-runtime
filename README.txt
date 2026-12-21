RustingStrata 1.5.0 Portable Bundle (RTX 4050 6 GB + 32 GB RAM + NVMe)
========================================================================

What's included
---------------
- rustingstrata.exe               RustingStrata v1.5.0 Windows x64 binary
- cuda\nvrtc64_120_0.dll          Official NVIDIA CUDA 12.9 NVRTC runtime
- cuda\nvrtc-builtins64_129.dll   Official NVIDIA CUDA 12.9 NVRTC builtins
- run-qwen4-4050.bat              Pre-configured launcher (daily / 100k / 200k / 262k / vulkan)

No full CUDA Toolkit installation is needed on the target laptop — only a normal
NVIDIA Windows driver (CUDA 12.x capable, i.e. any recent RTX 4050 driver).

Setup on your RTX 4050 laptop
-----------------------------
1. Copy this folder to your NVMe SSD (e.g. C:\AI\rustingstrata-qwen4-4050\).
2. Create a "models" subfolder inside it and copy BOTH GGUF shards into it:
     models\Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf
     models\Qwen4-35B-A3B-UD-IQ4_XS-00002-of-00002.gguf
   (Keeping both shards on the NVMe SSD is important: shard 2 is the ~11 GB n-gram
   table streamed directly from NVMe.)
3. Run:
     run-qwen4-4050.bat 200k       (default: 200K context, q4 KV)
     run-qwen4-4050.bat daily      (32K context, q8 KV — best quality/speed for short chats)
     run-qwen4-4050.bat 100k       (100K context, q4 KV)
     run-qwen4-4050.bat 262k       (full 262K context, q4 KV)
     run-qwen4-4050.bat vulkan     (fallback if CUDA/NVRTC ever fails)

   Then open http://127.0.0.1:8080 in your browser (built-in chat UI) or connect
   any OpenAI-compatible client to http://127.0.0.1:8080/v1.

Tuning tips for a 6 GB laptop GPU
---------------------------------
- First launch compiles CUDA kernels for your GPU (sm_89) via NVRTC and caches them
  (expect ~2-3 minutes on the very first run; subsequent starts are fast).
- If your laptop display is driven directly by the RTX 4050 (MUX switch / dGPU-only)
  and speed suddenly drops in half (Windows WDDM VRAM spill), increase VRAM margin:
    set QWEN4_VRAM_MARGIN=768
    run-qwen4-4050.bat 200k
- Set QWEN4_THREADS to your CPU's physical/P-core count (usually 6 or 8).
- --cache-ram 0 is already set so conversation snapshots don't fight MoE experts
  for your 32 GB RAM.
